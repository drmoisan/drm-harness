/**
 * Consume one-use root grants written by the native PreToolUse adapters.
 *
 * When a hook payload carries no agent identity, the caller is the root of its
 * session. For `prepare_discovery_agent`, `run_discovery_doctor` and every
 * controlled discovery tool called by the root, the native gate writes one
 * short-lived `root-grant` record under `<workspace authority>/root-grants/`,
 * bound to the tool, the derived operation and the digest of the raw tool
 * input. The server selects the record by tool, operation and digest, latches
 * it exactly once and takes host, session and parent from it; nothing in the
 * tool input supplies those values. Zero matches, replays, expired grants and
 * ambiguous matches are refused with distinct codes.
 */

import type { AuthorityLocation } from "./discovery-authority-paths";
import { DiscoveryAuthorityError } from "./discovery-authority-record";
import type { AuthorizationStoreIO } from "./discovery-authorization";
import {
  canonicalJson,
  computeInputDigest,
  CONTROLLED_TOOLS,
  type ControlledTool,
  CORRELATION_ID,
  type DiscoveryAuthorizationCode,
  type DiscoveryAuthorizationError,
  HOSTS,
  IDENTIFIER,
  isReference,
  isText,
  isTimestamp,
  refuse,
  SHA256,
  TOOL_OPERATIONS,
} from "./discovery-authorization-record";

export const ROOT_GRANT_SCHEMA = "urn:drm-copilot:discovery:2.0.0:root-grant";
export const ROOT_GRANTS_PARTITION = "root-grants";
export const ROOT_GRANT_CONSUMED_SUFFIX = ".consumed";
/** Root-only tools a root grant may name beside the controlled tools. */
const ROOT_GRANT_FIXED_OPERATIONS: Readonly<Record<string, string>> = {
  prepare_discovery_agent: "prepare-agent",
  run_discovery_doctor: "doctor",
};
export const ROOT_GRANT_RECORD_KEYS: ReadonlyArray<string> = [
  "$schema",
  "artifact_kind",
  "expires_at",
  "grant_ref",
  "handler_sha256",
  "host",
  "id",
  "input_sha256",
  "issued_at",
  "operation",
  "parent_agent_id",
  "schema_version",
  "session_id",
  "state",
  "tool",
  "tool_use_id",
];

/** One `root-grant` record as written by the native adapter. */
export interface RootGrantRecord {
  readonly $schema: typeof ROOT_GRANT_SCHEMA;
  readonly schema_version: "2.0.0";
  readonly artifact_kind: "root-grant";
  readonly id: string;
  readonly grant_ref: string;
  readonly host: string;
  readonly session_id: string;
  readonly parent_agent_id: string;
  readonly tool: string;
  readonly operation: string;
  readonly input_sha256: string;
  readonly tool_use_id: string | null;
  readonly handler_sha256: string;
  readonly issued_at: string;
  readonly expires_at: string;
  readonly state: "issued" | "consumed" | "revoked";
}

/** The trusted values a consumed root grant supplies to the server. */
export interface ConsumedRootGrant {
  readonly rootGrantRef: string;
  readonly host: string;
  readonly sessionId: string;
  readonly parentAgentId: string;
  readonly path: string;
  readonly record: RootGrantRecord;
  /** Neighbouring files the scan could not read or decode, in listing order. */
  readonly skipped: readonly RootGrantSkip[];
  /** Expired grants this call removed, and the removals that failed. */
  readonly pruned: RootGrantPruneResult;
}

/** One `root-grants/` file that failed to read or decode, and why. */
export interface RootGrantSkip {
  readonly name: string;
  readonly reason: string;
}

/** One expired grant or latch file the store could not remove. */
export interface RootGrantPruneFailure {
  readonly name: string;
  readonly detail: string;
}

export interface RootGrantPruneResult {
  /** File names of the removed grants; their latches are not listed. */
  readonly names: readonly string[];
  readonly failures: readonly RootGrantPruneFailure[];
}

/** A decoded grant bound to the scanned call, with the latch state it had. */
export interface SelectedRootGrant {
  readonly path: string;
  readonly record: RootGrantRecord;
  readonly latched: boolean;
}

export interface RootGrantScan {
  readonly selected: readonly SelectedRootGrant[];
  /** First file bound to the call that failed strict decode, if any. */
  readonly selectedInvalid: RootGrantSkip | null;
  readonly skipped: readonly RootGrantSkip[];
  /** File names of decodable grants whose window has ended. */
  readonly expired: readonly string[];
}

export interface ScanRootGrantsOptions {
  readonly location: AuthorityLocation;
  readonly io: AuthorizationStoreIO;
  readonly tool: string;
  readonly operation: string;
  /** Digest of the call, as `computeInputDigest` returns it. */
  readonly digest: string;
  readonly now: Date;
}

export interface ConsumeRootGrantOptions {
  readonly location: AuthorityLocation;
  readonly io: AuthorizationStoreIO;
  readonly tool: string;
  readonly operation: string;
  /** The raw tool input exactly as the host hook digested it. */
  readonly inputs: unknown;
  readonly now: Date;
}

/** `<workspace authority>/root-grants`. */
export function rootGrantsDirectory(location: AuthorityLocation): string {
  return `${location.directory}/${ROOT_GRANTS_PARTITION}`;
}

/** Build a refusal whose message starts with its code, so an MCP summary names it. */
function refuseNamed(
  code: DiscoveryAuthorizationCode,
  message: string,
): DiscoveryAuthorizationError {
  return refuse(code, `${code}: ${message}`);
}

function recordInvalid(detail: string): DiscoveryAuthorizationError {
  return refuseNamed(
    "AUTHORIZATION_RECORD_INVALID",
    `Root grant record is malformed: ${detail}`,
  );
}

/** True when `operation` is one the root grant schema admits for `tool`. */
function isGrantableOperation(tool: string, operation: string): boolean {
  const fixed = ROOT_GRANT_FIXED_OPERATIONS[tool];
  if (fixed !== undefined) {
    return operation === fixed;
  }
  // The sentinel tool is observed, never granted, so it is excluded here.
  return (
    CONTROLLED_TOOLS.includes(tool) &&
    tool !== "discovery_capability_sentinel" &&
    TOOL_OPERATIONS[tool as ControlledTool].includes(operation)
  );
}

/** Parse grant text to its JSON object, or return why it is not one. */
function parseGrantObject(text: string): Record<string, unknown> | string {
  let parsed: unknown;
  try {
    parsed = JSON.parse(text);
  } catch {
    return "not JSON";
  }
  if (parsed === null || typeof parsed !== "object" || Array.isArray(parsed)) {
    return "not an object";
  }
  return parsed as Record<string, unknown>;
}

/**
 * Parse one root grant strictly; a malformed record is an error. The caller
 * decides whether a malformed neighbour is skipped.
 */
export function decodeRootGrant(text: string): RootGrantRecord {
  const value = parseGrantObject(text);
  const record = typeof value === "string" ? value : decodeGrantObject(value);
  if (typeof record === "string") {
    throw recordInvalid(record);
  }
  return record;
}

/** Decode one grant object strictly, or return the detail that rejects it. */
function decodeGrantObject(
  value: Record<string, unknown>,
): RootGrantRecord | string {
  if (
    Object.keys(value).sort().join(",") !== ROOT_GRANT_RECORD_KEYS.join(",")
  ) {
    return "key set";
  }
  const tool = value["tool"] as string;
  const operation = value["operation"] as string;
  const state = value["state"] as string;
  const toolUseId = value["tool_use_id"];
  // Every scalar mirrors the root-grant schema; identity fields are host-shaped.
  if (
    value["$schema"] !== ROOT_GRANT_SCHEMA ||
    value["schema_version"] !== "2.0.0" ||
    value["artifact_kind"] !== "root-grant" ||
    !isText(value["id"], IDENTIFIER) ||
    !isReference(value["grant_ref"]) ||
    !HOSTS.includes(value["host"] as string) ||
    !isText(value["session_id"], CORRELATION_ID) ||
    !isText(value["parent_agent_id"], CORRELATION_ID) ||
    typeof tool !== "string" ||
    typeof operation !== "string" ||
    !isGrantableOperation(tool, operation) ||
    !isText(value["input_sha256"], SHA256, 64) ||
    !(toolUseId === null || isText(toolUseId, CORRELATION_ID)) ||
    !isText(value["handler_sha256"], SHA256, 64) ||
    !isTimestamp(value["issued_at"]) ||
    !isTimestamp(value["expires_at"]) ||
    !["issued", "consumed", "revoked"].includes(state)
  ) {
    return "envelope fields";
  }
  return {
    $schema: ROOT_GRANT_SCHEMA,
    schema_version: "2.0.0",
    artifact_kind: "root-grant",
    id: value["id"] as string,
    grant_ref: value["grant_ref"] as string,
    host: value["host"] as string,
    session_id: value["session_id"] as string,
    parent_agent_id: value["parent_agent_id"] as string,
    tool,
    operation,
    input_sha256: value["input_sha256"] as string,
    tool_use_id: toolUseId as string | null,
    handler_sha256: value["handler_sha256"] as string,
    issued_at: value["issued_at"] as string,
    expires_at: value["expires_at"] as string,
    state: state as "issued" | "consumed" | "revoked",
  };
}

/** Read one grant file; null is an absent entry, undefined an unreadable one. */
function readGrantText(
  io: AuthorizationStoreIO,
  path: string,
): string | null | undefined {
  try {
    return io.readText(path);
  } catch (error) {
    // Only a failed read makes the file a skipped neighbour; the rest propagates.
    if (
      error instanceof DiscoveryAuthorityError &&
      error.code === "AUTHORITY_IO"
    ) {
      return undefined;
    }
    throw error;
  }
}

/**
 * Classify every `.json` entry of `root-grants/` for one call, reading only.
 *
 * A file is selected when its `tool`, `operation` and `input_sha256` are each
 * strictly equal to the call's value. A file that cannot be read or decoded and
 * is not selected is skipped with a reason; a selected one that fails strict
 * decode is reported as `selectedInvalid`. The latch of each selected grant is
 * read here, so later pruning cannot change how the call is decided.
 */
export function scanRootGrants(options: ScanRootGrantsOptions): RootGrantScan {
  const { location, io, tool, operation, digest, now } = options;
  const directory = rootGrantsDirectory(location);
  const selected: SelectedRootGrant[] = [];
  const skipped: RootGrantSkip[] = [];
  const expired: string[] = [];
  let selectedInvalid: RootGrantSkip | null = null;
  for (const name of io.listEntries(directory)) {
    if (!name.endsWith(".json")) {
      continue;
    }
    const path = `${directory}/${name}`;
    const text = readGrantText(io, path);
    if (text === null) {
      continue;
    }
    const value = text === undefined ? "unreadable" : parseGrantObject(text);
    if (typeof value === "string") {
      skipped.push({ name, reason: value });
      continue;
    }
    const isSelected =
      value["tool"] === tool &&
      value["operation"] === operation &&
      value["input_sha256"] === digest;
    const record = decodeGrantObject(value);
    if (typeof record === "string") {
      if (isSelected) {
        selectedInvalid ??= { name, reason: record };
      } else {
        skipped.push({ name, reason: record });
      }
      continue;
    }
    if (Date.parse(record.expires_at) <= now.getTime()) {
      expired.push(name);
    }
    if (isSelected) {
      const latch = io.readText(`${path}${ROOT_GRANT_CONSUMED_SUFFIX}`);
      selected.push({ path, record, latched: latch !== null });
    }
  }
  return { selected, selectedInvalid, skipped, expired };
}

/**
 * Remove each expired grant and then its latch, best effort.
 *
 * A store failure is returned in `failures` and never changes the outcome of
 * the call: a grant that cannot be removed keeps its latch, and a latch that
 * cannot be removed is a harmless orphan. Any other error propagates.
 *
 * The single-use guarantee of `consumeRootGrant` depends on this order: a latch
 * is removed only after the removal of its grant returned.
 */
export function pruneExpiredRootGrants(
  io: AuthorizationStoreIO,
  directory: string,
  expiredNames: readonly string[],
): RootGrantPruneResult {
  const names: string[] = [];
  const failures: RootGrantPruneFailure[] = [];
  const removed = (name: string): boolean => {
    try {
      io.remove(`${directory}/${name}`);
      return true;
    } catch (error) {
      if (error instanceof DiscoveryAuthorityError) {
        failures.push({ name, detail: error.message });
        return false;
      }
      throw error;
    }
  };
  for (const name of expiredNames) {
    // The latch goes last, so an interrupted prune never reopens a used grant.
    if (removed(name)) {
      names.push(name);
      removed(`${name}${ROOT_GRANT_CONSUMED_SUFFIX}`);
    }
  }
  return { names, failures };
}

/** The refusal suffix naming every skipped file; empty when none was skipped. */
function skippedSuffix(skipped: readonly RootGrantSkip[]): string {
  if (skipped.length === 0) {
    return "";
  }
  const files = skipped.map(({ name, reason }) => `${name} (${reason})`);
  return `; skipped ${String(files.length)} undecodable root grant file(s): ${files.join(", ")}`;
}

/**
 * Admit one root call by consuming its unique root grant.
 *
 * The files of `root-grants/` whose tool, operation and input digest equal the
 * request are selected. Each selected grant is decoded strictly (malformed:
 * `AUTHORIZATION_RECORD_INVALID`); a neighbour that cannot be read or decoded
 * is skipped, listed in `skipped` and named in the message of a refusal. The
 * decoded selected grants are the candidates
 * (none: `DISCOVERY_HOST_BINDING_REQUIRED`); those still issued and unlatched
 * when scanned are live (none: `AUTHORIZATION_CONSUMED`); those inside their
 * validity window are current (none: `AUTHORIZATION_EXPIRED`; several:
 * `AUTHORIZATION_AMBIGUOUS`). The one current record is latched exclusively,
 * its file is read again to confirm that no prune removed it (absent:
 * `AUTHORIZATION_EXPIRED`), and its host, session and parent are returned. A
 * failed confirmation read propagates and keeps the latch.
 *
 * Every call that completes the scan, admitted or refused, may
 * prune expired grants together with their latches. Grants that are current or
 * not yet valid are never removed, so a replay still finds its latch. A
 * refusal by the confirmation writes a latch and removes it; every other
 * refusal writes none.
 *
 * @throws DiscoveryAuthorizationError on every refusal.
 */
export function consumeRootGrant(
  options: ConsumeRootGrantOptions,
): ConsumedRootGrant {
  const { location, io, tool, operation, inputs, now } = options;
  if (!isGrantableOperation(tool, operation)) {
    throw refuseNamed(
      "AUTHORIZATION_REQUEST_INVALID",
      `${tool} ${operation} is not a root-grantable discovery call.`,
    );
  }
  const digest = computeInputDigest(tool, operation, inputs);
  const scan = scanRootGrants({ location, io, tool, operation, digest, now });
  const pruned = pruneExpiredRootGrants(
    io,
    rootGrantsDirectory(location),
    scan.expired,
  );
  const suffix = skippedSuffix(scan.skipped);
  if (scan.selectedInvalid !== null) {
    const { name, reason } = scan.selectedInvalid;
    throw recordInvalid(`${reason} (${name})${suffix}`);
  }
  if (scan.selected.length === 0) {
    throw refuseNamed(
      "DISCOVERY_HOST_BINDING_REQUIRED",
      `No root grant was issued for this ${tool} call; the native host gate must observe the root call first.${suffix}`,
    );
  }
  const live = scan.selected.filter(
    ({ record, latched }) => record.state === "issued" && !latched,
  );
  if (live.length === 0) {
    throw refuseNamed(
      "AUTHORIZATION_CONSUMED",
      `The root grant for this ${tool} call was already consumed or revoked.${suffix}`,
    );
  }
  const instant = now.getTime();
  const current = live.filter(
    ({ record }) =>
      Date.parse(record.issued_at) <= instant &&
      instant < Date.parse(record.expires_at),
  );
  if (current.length === 0) {
    throw refuseNamed(
      "AUTHORIZATION_EXPIRED",
      `The root grant is outside its validity window.${suffix}`,
    );
  }
  if (current.length > 1) {
    throw refuseNamed(
      "AUTHORIZATION_AMBIGUOUS",
      `${String(current.length)} issued root grants match this ${tool} call.${suffix}`,
    );
  }
  const { path, record } = current[0]!;
  try {
    io.createExclusive(
      `${path}${ROOT_GRANT_CONSUMED_SUFFIX}`,
      canonicalJson({
        consumed_at: now.toISOString(),
        grant_ref: record.grant_ref,
      }),
    );
  } catch (error) {
    // Losing the latch race means another consumer admitted this root call.
    if (
      error instanceof DiscoveryAuthorityError &&
      error.code === "AUTHORITY_LOCKED"
    ) {
      throw refuseNamed(
        "AUTHORIZATION_CONSUMED",
        `Root grant ${record.grant_ref} was consumed concurrently.${suffix}`,
      );
    }
    throw error;
  }
  // A prune removes the grant before its latch. So when the latch of an earlier
  // consumer was pruned and this create succeeded, the grant is already gone,
  // and this later read finds it absent. No clock is involved.
  if (io.readText(path) === null) {
    try {
      io.remove(`${path}${ROOT_GRANT_CONSUMED_SUFFIX}`);
    } catch (error) {
      // An orphan latch is harmless; the call is refused either way.
      if (!(error instanceof DiscoveryAuthorityError)) {
        throw error;
      }
    }
    throw refuseNamed(
      "AUTHORIZATION_EXPIRED",
      `Root grant ${record.grant_ref} was removed while this call was being admitted.${suffix}`,
    );
  }
  return {
    rootGrantRef: record.grant_ref,
    host: record.host,
    sessionId: record.session_id,
    parentAgentId: record.parent_agent_id,
    path,
    record,
    skipped: scan.skipped,
    pruned,
  };
}
