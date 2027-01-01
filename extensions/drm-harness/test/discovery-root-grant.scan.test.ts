/**
 * Prove the tolerant root grant scan: a call is decided by its own grants only,
 * undecodable neighbours are skipped and reported, and expired grants are
 * pruned without changing the outcome. Every store is the in-memory
 * `MemoryStoreIO`; no file, process, network or clock is touched.
 */

import { DiscoveryAuthorityError } from "../src/discovery-authority";
import {
  computeInputDigest,
  DiscoveryAuthorizationError,
} from "../src/discovery-authorization";
import {
  type ConsumedRootGrant,
  consumeRootGrant,
  pruneExpiredRootGrants,
  rootGrantsDirectory,
  scanRootGrants,
} from "../src/discovery-root-grant";
import {
  issueRootGrant,
  ROOT_GRANT_REF,
  rootGrantPath,
} from "./discovery-grant-test-support";
import { LOCATION, seeded } from "./discovery-invocation-test-support";
import type { MemoryStoreIO } from "./discovery-store-test-helpers";

interface RootCall {
  readonly tool: string;
  readonly operation: string;
  readonly inputs: Readonly<Record<string, unknown>>;
}

const NOW = new Date("2026-10-22T12:00:00Z");
const DIRECTORY = rootGrantsDirectory(LOCATION);
const PREPARE: RootCall = {
  tool: "prepare_discovery_agent",
  operation: "prepare-agent",
  inputs: {
    workspace_root: LOCATION.workspace,
    skill_id: "inventory-legacy-system",
  },
};
const REPORT: RootCall = {
  tool: "run_discovery_report",
  operation: "coverage-report",
  inputs: { workspace_root: LOCATION.workspace, report_type: "coverage" },
};
const EXPIRED = {
  issued_at: "2026-10-22T11:00:00Z",
  expires_at: "2026-10-22T11:05:00Z",
};
const NOT_YET_VALID = {
  issued_at: "2026-10-22T12:01:00Z",
  expires_at: "2026-10-22T12:06:00Z",
};
const GRANT_NAME = `${ROOT_GRANT_REF}.json`;

/** Absolute store path of one `root-grants/` entry. */
const at = (name: string): string => `${DIRECTORY}/${name}`;
/** Grant reference whose last four digits are `index`; 1 is `ROOT_GRANT_REF`. */
const refOf = (index: number): string =>
  `grant-0123456789abcdef${String(index).padStart(4, "0")}`;
const ioFailure = (): DiscoveryAuthorityError =>
  new DiscoveryAuthorityError("AUTHORITY_IO", "Protected store access failed");

/** Issue grant `index` for `call` and return its file name. */
function issue(
  io: MemoryStoreIO,
  index: number,
  call: RootCall = PREPARE,
  record: Record<string, unknown> = {},
): string {
  return `${issueRootGrant(io, { ...call, ref: refOf(index), record })}.json`;
}

/** Issue grant `index`, latch it, and return its file name. */
function issueLatched(
  io: MemoryStoreIO,
  index: number,
  call: RootCall = PREPARE,
  record: Record<string, unknown> = {},
): string {
  const name = issue(io, index, call, record);
  io.files.set(at(`${name}.consumed`), "{}\n");
  return name;
}

/** Overwrite fields of a stored grant, including with values its type forbids. */
function alter(
  io: MemoryStoreIO,
  name: string,
  changes: Record<string, unknown>,
): void {
  const stored = JSON.parse(io.files.get(at(name))!) as Record<string, unknown>;
  io.files.set(at(name), JSON.stringify({ ...stored, ...changes }));
}

/** A store holding the one current grant of the prepare call. */
function granted(): MemoryStoreIO {
  const io = seeded();
  issue(io, 1);
  return io;
}

function consume(
  io: MemoryStoreIO,
  call: RootCall = PREPARE,
  now: Date = NOW,
): ConsumedRootGrant {
  return consumeRootGrant({ location: LOCATION, io, ...call, now });
}

/** The error `action` throws; fails when it returns. */
function thrownBy(action: () => unknown): unknown {
  try {
    action();
  } catch (error) {
    return error;
  }
  throw new Error("The action did not throw.");
}

/** The authorization refusal of one call; any other outcome fails the test. */
function refusal(
  io: MemoryStoreIO,
  call: RootCall = PREPARE,
  now: Date = NOW,
): DiscoveryAuthorizationError {
  const error = thrownBy(() => consume(io, call, now));
  if (error instanceof DiscoveryAuthorizationError) {
    return error;
  }
  throw error;
}

function latches(io: MemoryStoreIO): string[] {
  return [...io.files.keys()].filter((key) => key.endsWith(".consumed"));
}

function removals(io: MemoryStoreIO): string[] {
  return io.operations.filter((entry) => entry.startsWith("remove "));
}

describe("consumeRootGrant tolerant scan", () => {
  it("admits its own grant beside an undecodable neighbour and latches it", () => {
    const io = granted();
    io.files.set(at("junk.json"), "{");
    const before = io.files.get(rootGrantPath());

    const consumed = consume(io);

    expect(consumed.rootGrantRef).toBe(ROOT_GRANT_REF);
    expect(io.files.has(`${rootGrantPath()}.consumed`)).toBe(true);
    expect(consumed.skipped).toEqual([
      { name: "junk.json", reason: "not JSON" },
    ]);
    expect(io.files.get(rootGrantPath())).toBe(before);
    expect(io.writtenPaths()).toEqual([`${rootGrantPath()}.consumed`]);
    expect(io.operations.filter((entry) => entry.startsWith("list "))).toEqual([
      `list ${DIRECTORY}`,
    ]);
  });

  it.each<[string, Record<string, unknown>, boolean]>([
    ["tool", { tool: "run_discovery_dotnet_analyzer" }, false],
    ["operation", { operation: "parity-report" }, true],
    ["input_sha256", { input_sha256: "d".repeat(64) }, true],
    ["tool wrapped in an array", { tool: ["run_discovery_report"] }, false],
  ])(
    "selects only a file equal in tool, operation, and input_sha256: %s differs",
    (_label, changes, decodable) => {
      for (const foreignHost of [false, true]) {
        const io = seeded();
        const name = issue(io, 1, REPORT);
        alter(io, name, {
          ...changes,
          ...(foreignHost ? { host: "cursor" } : {}),
        });

        const error = refusal(io, REPORT);

        expect(error.code).toBe("DISCOVERY_HOST_BINDING_REQUIRED");
        if (decodable && !foreignHost) {
          expect(error.message).not.toContain("skipped");
        } else {
          expect(error.message).toContain(
            `; skipped 1 undecodable root grant file(s): ${name} (envelope fields)`,
          );
        }
        expect(latches(io)).toEqual([]);
        expect(io.files.has(at(name))).toBe(true);
      }
    },
  );

  it("refuses a non-canonical input before any store operation", () => {
    const io = seeded();
    const expired = issue(io, 3, PREPARE, EXPIRED);
    const before = io.operations.length;

    const error = refusal(io, {
      ...PREPARE,
      inputs: { ...PREPARE.inputs, ratio: 1.5 },
    });

    expect(error.code).toBe("AUTHORIZATION_INPUT_INVALID");
    expect(io.operations).toHaveLength(before);
    expect(io.files.has(at(expired))).toBe(true);
  });

  it("reports each undecodable neighbour with its reason", () => {
    const io = granted();
    io.files.set(at("a-junk.json"), "{");
    io.files.set(at("b-array.json"), "[]");
    io.files.set(at("c-locked.json"), "{}");
    io.failReadWith.set(at("c-locked.json"), ioFailure);
    const keySet = issue(io, 2, REPORT);
    alter(io, keySet, { extra: 1 });
    const envelope = issue(io, 3, REPORT);
    alter(io, envelope, { host: "cursor" });

    const { skipped } = consume(io);

    expect(skipped).toEqual([
      { name: "a-junk.json", reason: "not JSON" },
      { name: "b-array.json", reason: "not an object" },
      { name: "c-locked.json", reason: "unreadable" },
      { name: keySet, reason: "key set" },
      { name: envelope, reason: "envelope fields" },
    ]);
    expect(skipped.every(({ name }) => io.files.has(at(name)))).toBe(true);
    expect(removals(io)).toEqual([]);
  });

  it.each<[string, string, Error]>([
    ["a plain neighbour error", "z-last.json", new Error("disk fault")],
    [
      "a neighbour lock error",
      "z-last.json",
      new DiscoveryAuthorityError("AUTHORITY_LOCKED", "locked"),
    ],
    [
      "an unreadable latch of the selected grant",
      `${GRANT_NAME}.consumed`,
      ioFailure(),
    ],
  ])(
    "propagates every read error other than AUTHORITY_IO: %s",
    (_label, failing, error) => {
      const io = granted();
      // The expired grant is scanned first, so an eager prune would remove it.
      const expired = issue(io, 0, REPORT, EXPIRED);
      io.files.set(at("z-last.json"), "{}");
      io.failReadWith.set(at(failing), () => error);

      expect(thrownBy(() => consume(io))).toBe(error);

      expect(latches(io)).toEqual([]);
      expect(removals(io)).toEqual([]);
      expect(io.files.has(at(expired))).toBe(true);
    },
  );

  it.each<[string, Record<string, unknown>]>([
    ["envelope fields", { host: "cursor" }],
    ["key set", { extra: 1 }],
  ])(
    "refuses a selected grant that fails strict decode without latching: %s",
    (detail, changes) => {
      const io = granted();
      const invalid = issue(io, 2);
      alter(io, invalid, changes);
      const expired = issue(io, 3, REPORT, EXPIRED);

      const error = refusal(io);

      expect(error.code).toBe("AUTHORIZATION_RECORD_INVALID");
      expect(error.message).toContain(invalid);
      expect(error.message).toContain(detail);
      expect(latches(io)).toEqual([]);
      expect(io.files.has(at(invalid))).toBe(true);
      expect(io.files.has(at(expired))).toBe(false);
    },
  );

  it("refuses a selected grant that fails strict decode without latching: the first of several is named", () => {
    const io = seeded();
    const second = issue(io, 2);
    const first = issue(io, 1);
    alter(io, second, { host: "cursor" });
    alter(io, first, { host: "cursor" });

    const error = refusal(io);

    expect(error.code).toBe("AUTHORIZATION_RECORD_INVALID");
    expect(error.message).toContain(first);
    expect(error.message).not.toContain(second);
    expect(latches(io)).toEqual([]);
  });

  it("ignores staging and latch names without reading them", () => {
    const io = granted();
    const ignored = [
      at("grant-x.json.staging-0123456789abcdef0123"),
      at("grant-orphan.json.consumed"),
    ];
    for (const path of ignored) {
      io.files.set(path, "{");
    }

    expect(consume(io).skipped).toEqual([]);

    for (const path of ignored) {
      expect(io.files.has(path)).toBe(true);
      expect(io.operations).not.toContain(`read ${path}`);
      expect(io.operations).not.toContain(`remove ${path}`);
    }
  });

  it("ignores a listed entry whose read returns null", () => {
    const io = granted();
    io.files.set(at("nested.json/inner"), "{");

    expect(consume(io).skipped).toEqual([]);
    expect(io.operations).toContain(`read ${at("nested.json")}`);
  });

  it("scans without removing or writing", () => {
    const io = granted();
    const invalid = issue(io, 2);
    alter(io, invalid, { host: "cursor" });
    const expired = issue(io, 3, REPORT, EXPIRED);
    io.files.set(at("junk.json"), "{");
    const start = io.operations.length;
    const { tool, operation, inputs } = PREPARE;

    const scan = scanRootGrants({
      location: LOCATION,
      io,
      tool,
      operation,
      digest: computeInputDigest(tool, operation, inputs),
      now: NOW,
    });

    expect(scan.selected).toHaveLength(1);
    expect(scan.selected[0]).toMatchObject({
      path: rootGrantPath(),
      record: { grant_ref: ROOT_GRANT_REF },
      latched: false,
    });
    expect(scan.selectedInvalid).toEqual({
      name: invalid,
      reason: "envelope fields",
    });
    expect(scan.skipped).toEqual([{ name: "junk.json", reason: "not JSON" }]);
    expect(scan.expired).toEqual([expired]);
    expect(io.writtenPaths()).toEqual([]);
    expect(io.operations.slice(start).sort()).toEqual(
      [
        `list ${DIRECTORY}`,
        `read ${at(GRANT_NAME)}`,
        `read ${at(GRANT_NAME)}.consumed`,
        `read ${at(invalid)}`,
        `read ${at(expired)}`,
        `read ${at("junk.json")}`,
      ].sort(),
    );
  });
});

describe("consumeRootGrant refusal suffix", () => {
  it.each<[string, string, (io: MemoryStoreIO) => void]>([
    [
      "selected-invalid",
      "AUTHORIZATION_RECORD_INVALID",
      (io) => {
        alter(io, issue(io, 1), { host: "cursor" });
      },
    ],
    ["no candidate", "DISCOVERY_HOST_BINDING_REQUIRED", () => undefined],
    [
      "consumed",
      "AUTHORIZATION_CONSUMED",
      (io) => {
        issueLatched(io, 1);
      },
    ],
    [
      "expired",
      "AUTHORIZATION_EXPIRED",
      (io) => {
        issue(io, 1, PREPARE, EXPIRED);
      },
    ],
    [
      "ambiguous",
      "AUTHORIZATION_AMBIGUOUS",
      (io) => {
        issue(io, 1);
        issue(io, 2);
      },
    ],
    [
      "a lost latch race",
      "AUTHORIZATION_CONSUMED",
      (io) => {
        issue(io, 1);
        io.createExclusive = () => {
          throw new DiscoveryAuthorityError("AUTHORITY_LOCKED", "race");
        };
      },
    ],
  ])(
    "appends the skipped suffix to a refusal only when files were skipped: %s",
    (_label, code, arrange) => {
      const messageOf = (neighbour: boolean): string => {
        const io = seeded();
        arrange(io);
        const expired = issue(io, 9, REPORT, EXPIRED);
        if (neighbour) {
          io.files.set(at("junk.json"), "{");
        }
        const latched = latches(io);

        const error = refusal(io);

        expect(error.code).toBe(code);
        expect(io.files.has(at(expired))).toBe(false);
        expect(latches(io)).toEqual(latched);
        return error.message;
      };

      const plain = messageOf(false);

      expect(plain.startsWith(`${code}: `)).toBe(true);
      expect(plain).not.toContain("skipped");
      expect(messageOf(true)).toBe(
        `${plain}; skipped 1 undecodable root grant file(s): junk.json (not JSON)`,
      );
    },
  );

  it("appends the skipped suffix to a refusal only when files were skipped: an empty partition", () => {
    const io = seeded();

    const error = refusal(io);

    expect(error.code).toBe("DISCOVERY_HOST_BINDING_REQUIRED");
    expect(error.message).toMatch(/^DISCOVERY_HOST_BINDING_REQUIRED: /u);
    expect(error.message).not.toContain("skipped");
    expect(latches(io)).toEqual([]);
  });

  it("lists several skipped files in listing order in the suffix", () => {
    const io = seeded();
    io.files.set(at("b-junk.json"), "{");
    io.files.set(at("a-junk.json"), "[]");

    const { message } = refusal(io);

    expect(
      message.endsWith(
        "; skipped 2 undecodable root grant file(s): a-junk.json (not an object), b-junk.json (not JSON)",
      ),
    ).toBe(true);
  });

  it("refuses with the host binding required when only undecodable files exist", () => {
    const io = seeded();
    io.files.set(at("junk.json"), "{");

    expect(refusal(io).code).toBe("DISCOVERY_HOST_BINDING_REQUIRED");
    expect(io.files.has(at("junk.json"))).toBe(true);
    expect(latches(io)).toEqual([]);
  });
});

describe("consumeRootGrant expiry pruning", () => {
  it("prunes an expired grant with its latch and lists it", () => {
    const io = granted();
    const names = [
      issueLatched(io, 3, PREPARE, EXPIRED),
      issueLatched(io, 4, REPORT, { ...EXPIRED, state: "revoked" }),
      issueLatched(io, 5, REPORT, { expires_at: "2026-10-22T12:00:00Z" }),
    ];

    const { pruned } = consume(io);

    expect(pruned).toEqual({ names, failures: [] });
    expect(removals(io)).toEqual(
      names.flatMap((name) => [
        `remove ${at(name)}`,
        `remove ${at(name)}.consumed`,
      ]),
    );
    for (const name of names) {
      expect(io.files.has(at(name))).toBe(false);
      expect(io.files.has(`${at(name)}.consumed`)).toBe(false);
    }
    const kinds = io.operations.map((entry) => entry.split(" ")[0]);
    const latchIndex = io.operations.indexOf(
      `create ${rootGrantPath()}.consumed`,
    );
    // The read after the latch is the confirmation, not part of the scan.
    expect(kinds.slice(0, latchIndex).lastIndexOf("read")).toBeLessThan(
      kinds.indexOf("remove"),
    );
    expect(kinds.lastIndexOf("remove")).toBeLessThan(latchIndex);
  });

  it("keeps current and not-yet-valid grants and refuses a replay as consumed", () => {
    const io = granted();
    const kept = [
      GRANT_NAME,
      issue(io, 2, REPORT),
      issue(io, 3, REPORT, NOT_YET_VALID),
    ];

    expect(consume(io).pruned).toEqual({ names: [], failures: [] });
    expect(refusal(io).code).toBe("AUTHORIZATION_CONSUMED");
    // A later grant for the same call is live but not yet inside its window.
    kept.push(issue(io, 4, PREPARE, NOT_YET_VALID));
    expect(refusal(io).code).toBe("AUTHORIZATION_EXPIRED");

    expect(kept.every((name) => io.files.has(at(name)))).toBe(true);
    expect(latches(io)).toEqual([`${rootGrantPath()}.consumed`]);
    expect(removals(io)).toEqual([]);
  });

  it("admits the one live grant beside a latched grant for the same call", () => {
    const io = seeded();
    const latched = issueLatched(io, 1);
    const live = issue(io, 2);

    expect(consume(io).path).toBe(at(live));

    expect(io.files.has(at(latched))).toBe(true);
    expect(io.files.has(at(live))).toBe(true);
  });

  it("admits a grant whose issued_at equals now", () => {
    const io = granted();

    const consumed = consume(io, PREPARE, new Date("2026-10-22T11:59:00Z"));

    expect(consumed.pruned).toEqual({ names: [], failures: [] });
    expect(io.files.has(rootGrantPath())).toBe(true);
  });

  it("refuses a replay of a consumed, expired grant as consumed and prunes it", () => {
    const io = seeded();
    const name = issueLatched(io, 1);

    const error = refusal(io, PREPARE, new Date("2026-10-22T12:10:00Z"));

    expect(error.code).toBe("AUTHORIZATION_CONSUMED");
    expect(io.files.has(at(name))).toBe(false);
    expect(latches(io)).toEqual([]);
  });

  it("refuses an unlatched grant expiring exactly at now as expired", () => {
    const io = granted();

    const error = refusal(io, PREPARE, new Date("2026-10-22T12:04:00Z"));

    expect(error.code).toBe("AUTHORIZATION_EXPIRED");
    expect(io.files.has(rootGrantPath())).toBe(false);
  });

  it("reports a prune failure without changing the outcome", () => {
    const arrange = (io: MemoryStoreIO): [string, string] => {
      const first = issueLatched(io, 3, REPORT, EXPIRED);
      const second = issueLatched(io, 4, REPORT, EXPIRED);
      io.failRemoveWith.set(at(first), ioFailure);
      return [first, second];
    };
    const admitted = granted();
    const [first, second] = arrange(admitted);

    const { pruned } = consume(admitted);

    expect(pruned).toEqual({
      names: [second],
      failures: [{ name: first, detail: ioFailure().message }],
    });
    expect(admitted.files.has(at(first))).toBe(true);
    expect(admitted.files.has(`${at(first)}.consumed`)).toBe(true);
    expect(removals(admitted)).not.toContain(`remove ${at(first)}.consumed`);
    expect(admitted.files.has(at(second))).toBe(false);
    expect(admitted.files.has(`${at(second)}.consumed`)).toBe(false);

    const refused = seeded();
    arrange(refused);
    expect(refusal(refused).code).toBe("DISCOVERY_HOST_BINDING_REQUIRED");
  });

  it("lists a grant whose latch removal fails as pruned and reports the latch", () => {
    const io = granted();
    const first = issueLatched(io, 3, REPORT, EXPIRED);
    const second = issueLatched(io, 4, REPORT, EXPIRED);
    io.failRemoveWith.set(`${at(first)}.consumed`, ioFailure);

    const { pruned } = consume(io);

    expect(pruned).toEqual({
      names: [first, second],
      failures: [{ name: `${first}.consumed`, detail: ioFailure().message }],
    });
    expect(io.files.has(at(first))).toBe(false);
    expect(io.files.has(`${at(first)}.consumed`)).toBe(true);
    expect(io.files.has(at(second))).toBe(false);
    expect(io.files.has(`${at(second)}.consumed`)).toBe(false);
  });

  it("propagates a non-authority remove error out of consumeRootGrant", () => {
    const io = granted();
    const name = issue(io, 3, REPORT, EXPIRED);
    const fault = new Error("disk fault");
    io.failRemoveWith.set(at(name), () => fault);

    expect(thrownBy(() => consume(io))).toBe(fault);
    expect(latches(io)).toEqual([]);
    expect(thrownBy(() => pruneExpiredRootGrants(io, DIRECTORY, [name]))).toBe(
      fault,
    );
  });
});
