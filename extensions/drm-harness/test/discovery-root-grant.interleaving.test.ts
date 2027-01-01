/**
 * Prove that one root grant admits at most one call for every interleaving of
 * `consumeRootGrant` and `pruneExpiredRootGrants`. Other processes run inside a
 * one-shot hook at a named operation of the in-memory store; the last suite
 * enumerates every schedule. No file, process, timer or clock is touched.
 */

import { DiscoveryAuthorityError } from "../src/discovery-authority";
import {
  type AuthorizationStoreIO,
  DiscoveryAuthorizationError,
} from "../src/discovery-authorization";
import {
  type ConsumedRootGrant,
  consumeRootGrant,
  pruneExpiredRootGrants,
  rootGrantsDirectory,
} from "../src/discovery-root-grant";
import {
  issueRootGrant,
  ROOT_GRANT_REF,
  rootGrantPath,
} from "./discovery-grant-test-support";
import { LOCATION } from "./discovery-invocation-test-support";
import { MemoryStoreIO } from "./discovery-store-test-helpers";

interface RootCall {
  readonly tool: string;
  readonly operation: string;
  readonly inputs: Readonly<Record<string, unknown>>;
}

const NOW = new Date("2026-10-22T12:00:00Z");
/** An instant after the `expires_at` of every grant `issueRootGrant` writes. */
const LATER = new Date("2026-10-22T12:10:00Z");
const DIRECTORY = rootGrantsDirectory(LOCATION);
const GRANT_NAME = `${ROOT_GRANT_REF}.json`;
const GRANT = rootGrantPath();
const LATCH = `${GRANT}.consumed`;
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

interface Hook {
  readonly phase: "before" | "after";
  readonly operation: string;
  readonly action: () => void;
  /** Matching operations left until the hook runs. */
  remaining: number;
  ran: boolean;
}

/** `MemoryStoreIO` that runs one-shot hooks around named operations. */
class HookedStoreIO extends MemoryStoreIO {
  private readonly hooks: Hook[] = [];

  /** Run `action` once, at the `occurrence`-th matching operation from now. */
  once(
    phase: Hook["phase"],
    operation: string,
    action: () => void,
    occurrence = 1,
  ): Readonly<Hook> {
    const hook: Hook = {
      phase,
      operation,
      action,
      remaining: occurrence,
      ran: false,
    };
    this.hooks.push(hook);
    return hook;
  }

  override readText(path: string): string | null {
    return this.around(`read ${path}`, () => super.readText(path));
  }

  override createExclusive(path: string, text: string): void {
    this.around(`create ${path}`, () => {
      super.createExclusive(path, text);
    });
  }

  override remove(path: string): void {
    this.around(`remove ${path}`, () => {
      super.remove(path);
    });
  }

  private around<T>(operation: string, perform: () => T): T {
    this.fire("before", operation);
    const result = perform();
    this.fire("after", operation);
    return result;
  }

  private fire(phase: Hook["phase"], operation: string): void {
    for (const hook of this.hooks) {
      if (hook.ran || hook.phase !== phase || hook.operation !== operation) {
        continue;
      }
      hook.remaining -= 1;
      if (hook.remaining === 0) {
        // Marked first, so operations of the action itself cannot re-enter it.
        hook.ran = true;
        hook.action();
      }
    }
  }
}

/** A store holding only the one current grant of the prepare call. */
function granted(): HookedStoreIO {
  const io = new HookedStoreIO();
  issueRootGrant(io, PREPARE);
  return io;
}

function consume(
  io: AuthorizationStoreIO,
  now: Date = NOW,
  call: RootCall = PREPARE,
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
  throw new Error("The call was admitted instead of being refused.");
}

/** The authorization refusal of one call; any other outcome fails the test. */
function refusal(
  io: AuthorizationStoreIO,
  now: Date = NOW,
  call: RootCall = PREPARE,
): DiscoveryAuthorizationError {
  const error = thrownBy(() => consume(io, now, call));
  if (error instanceof DiscoveryAuthorizationError) {
    return error;
  }
  throw error;
}

/** `admitted`, or the code of the authorization refusal of one call. */
function outcomeOf(io: AuthorizationStoreIO): string {
  try {
    consume(io);
    return "admitted";
  } catch (error) {
    if (error instanceof DiscoveryAuthorizationError) {
      return error.code;
    }
    throw error;
  }
}

/** Process C: an unrelated root call after expiry, which prunes the grant. */
function pruneByLaterCall(io: HookedStoreIO): void {
  expect(refusal(io, LATER, REPORT).code).toBe(
    "DISCOVERY_HOST_BINDING_REQUIRED",
  );
  expect(io.files.has(GRANT)).toBe(false);
}

/** A prune whose scan already listed the grant as expired. */
function prune(io: AuthorizationStoreIO): void {
  pruneExpiredRootGrants(io, DIRECTORY, [GRANT_NAME]);
}

/** A prune whose process ends between its two removals. */
function pruneStoppedBeforeLatch(io: HookedStoreIO): void {
  const stopped = new Error("process ended");
  io.once("before", `remove ${LATCH}`, () => {
    throw stopped;
  });
  expect(
    thrownBy(() => {
      prune(io);
    }),
  ).toBe(stopped);
}

/** Entry names left under `root-grants/`. */
function remaining(io: MemoryStoreIO): string[] {
  return [...io.files.keys()]
    .filter((path) => path.startsWith(`${DIRECTORY}/`))
    .map((path) => path.slice(DIRECTORY.length + 1));
}

const ioFailure = (): DiscoveryAuthorityError =>
  new DiscoveryAuthorityError("AUTHORITY_IO", "Protected store access failed");

describe("consumeRootGrant beside a concurrent prune", () => {
  it("refuses the second consumer when a prune removes the grant and latch before its latch", () => {
    const io = granted();
    let processB = "not run";
    io.once("before", `create ${LATCH}`, () => {
      processB = outcomeOf(io);
      pruneByLaterCall(io);
    });

    const processA = outcomeOf(io);

    expect({ processA, processB }).toEqual({
      processA: "AUTHORIZATION_EXPIRED",
      processB: "admitted",
    });
    expect(remaining(io)).toEqual([]);
  });

  it("refuses a consumer whose grant is pruned between its scan and its latch", () => {
    const io = granted();
    io.once("before", `create ${LATCH}`, () => {
      pruneByLaterCall(io);
    });

    expect(refusal(io).code).toBe("AUTHORIZATION_EXPIRED");

    expect(remaining(io)).toEqual([]);
  });

  it("refuses a consumer whose grant is pruned between its latch and its confirmation", () => {
    const io = granted();
    io.once("after", `create ${LATCH}`, () => {
      pruneByLaterCall(io);
    });

    expect(refusal(io).code).toBe("AUTHORIZATION_EXPIRED");

    expect(remaining(io)).toEqual([]);
  });

  it("admits a consumer whose grant is pruned after its confirmation and refuses the replay", () => {
    const io = granted();
    const hook = io.once(
      "after",
      `read ${GRANT}`,
      () => {
        pruneByLaterCall(io);
      },
      2,
    );

    const consumed = consume(io);

    expect(hook.ran).toBe(true);
    expect(consumed.rootGrantRef).toBe(ROOT_GRANT_REF);
    expect(refusal(io).code).toBe("DISCOVERY_HOST_BINDING_REQUIRED");
  });

  it("refuses a suspended consumer when two prunes overlap", () => {
    const io = granted();
    io.once("before", `create ${LATCH}`, () => {
      consume(io);
      io.once("before", `remove ${LATCH}`, () => {
        prune(io);
      });
      prune(io);
    });

    expect(refusal(io).code).toBe("AUTHORIZATION_EXPIRED");

    expect(remaining(io)).toEqual([]);
  });

  it("refuses a suspended consumer as consumed when a prune stops before the latch", () => {
    const io = granted();
    io.once("before", `create ${LATCH}`, () => {
      consume(io);
      pruneStoppedBeforeLatch(io);
    });

    expect(refusal(io).code).toBe("AUTHORIZATION_CONSUMED");

    expect(remaining(io)).toEqual([`${GRANT_NAME}.consumed`]);
  });

  it("refuses a suspended consumer when a prune stops and no latch exists", () => {
    const io = granted();
    io.once("before", `create ${LATCH}`, () => {
      pruneStoppedBeforeLatch(io);
    });

    expect(refusal(io).code).toBe("AUTHORIZATION_EXPIRED");

    expect(remaining(io)).toEqual([]);
  });
});

describe("consumeRootGrant confirmation of the latched grant", () => {
  /** Raise `error` at the confirmation, the second read of the grant. */
  const failConfirmation = (io: HookedStoreIO, error: Error): void => {
    io.once(
      "before",
      `read ${GRANT}`,
      () => {
        throw error;
      },
      2,
    );
  };

  /** Prune before the latch, then let the removal of the latch raise `error`. */
  const failLatchRemoval = (io: HookedStoreIO, error: Error): void => {
    io.once("before", `create ${LATCH}`, () => {
      pruneByLaterCall(io);
      io.failRemoveWith.set(LATCH, () => error);
    });
  };

  it("keeps the latch of a consumer interrupted before its confirmation", () => {
    const io = granted();
    const interrupted = new Error("process ended");
    failConfirmation(io, interrupted);

    expect(thrownBy(() => consume(io))).toBe(interrupted);

    expect(io.files.has(LATCH)).toBe(true);
    expect(refusal(io).code).toBe("AUTHORIZATION_CONSUMED");
    pruneByLaterCall(io);
    expect(remaining(io)).toEqual([]);
  });

  it("propagates a failed confirmation read and keeps the latch", () => {
    const io = granted();
    const failure = ioFailure();
    failConfirmation(io, failure);

    expect(thrownBy(() => consume(io))).toBe(failure);

    expect(io.files.has(LATCH)).toBe(true);
    expect(refusal(io).code).toBe("AUTHORIZATION_CONSUMED");
  });

  it("names the removed grant and the skipped files in the confirmation refusal", () => {
    const messageOf = (neighbour: boolean): string => {
      const io = granted();
      if (neighbour) {
        io.files.set(`${DIRECTORY}/junk.json`, "{");
      }
      io.once("before", `create ${LATCH}`, () => {
        pruneByLaterCall(io);
      });
      return refusal(io).message;
    };

    const plain = messageOf(false);

    expect(plain.startsWith("AUTHORIZATION_EXPIRED: ")).toBe(true);
    expect(plain).toContain("removed while this call was being admitted");
    expect(plain).not.toContain("skipped");
    expect(messageOf(true)).toBe(
      `${plain}; skipped 1 undecodable root grant file(s): junk.json (not JSON)`,
    );
  });

  it("refuses when its own latch cannot be removed", () => {
    const io = granted();
    failLatchRemoval(io, ioFailure());

    expect(refusal(io).code).toBe("AUTHORIZATION_EXPIRED");

    expect(remaining(io)).toEqual([`${GRANT_NAME}.consumed`]);
  });

  it("propagates a non-authority error of its own latch removal", () => {
    const io = granted();
    const fault = new Error("disk fault");
    failLatchRemoval(io, fault);

    expect(thrownBy(() => consume(io))).toBe(fault);
  });

  it("confirms the grant after the latch and removes nothing on admission", () => {
    const io = granted();

    consume(io);

    expect(io.operations.slice(-2)).toEqual([
      `create ${LATCH}`,
      `read ${GRANT}`,
    ]);
    expect(
      io.operations.filter((entry) => entry.startsWith("remove ")),
    ).toEqual([]);
  });
});

/** What one store operation of a process returned or raised. */
type Outcome = { readonly value: unknown } | { readonly error: unknown };

/** Raised at the operation after the one a step performs. */
class StepEnd extends Error {}

/**
 * Store of one process step: replays the recorded outcomes of the process,
 * performs exactly one further operation on the shared store, then stops.
 */
class SteppedStoreIO implements AuthorizationStoreIO {
  readonly outcomes: Outcome[];
  private position = 0;

  constructor(
    private readonly shared: MemoryStoreIO,
    private readonly recorded: readonly Outcome[],
  ) {
    this.outcomes = [...recorded];
  }

  readText(path: string): string | null {
    return this.step(() => this.shared.readText(path));
  }

  createExclusive(path: string, text: string): void {
    this.step(() => {
      this.shared.createExclusive(path, text);
    });
  }

  publish(stagedPath: string, targetPath: string, replace: boolean): void {
    this.step(() => {
      this.shared.publish(stagedPath, targetPath, replace);
    });
  }

  remove(path: string): void {
    this.step(() => {
      this.shared.remove(path);
    });
  }

  ensureDirectory(path: string): void {
    this.step(() => {
      this.shared.ensureDirectory(path);
    });
  }

  listEntries(directory: string): string[] {
    return this.step(() => this.shared.listEntries(directory));
  }

  private step<T>(perform: () => T): T {
    const index = this.position;
    this.position += 1;
    if (index > this.recorded.length) {
      throw new StepEnd();
    }
    if (index === this.recorded.length) {
      try {
        this.outcomes.push({ value: perform() });
      } catch (error) {
        this.outcomes.push({ error });
      }
    }
    const outcome = this.outcomes[index]!;
    if ("error" in outcome) {
      throw outcome.error;
    }
    return outcome.value as T;
  }
}

type Ending = "admitted" | "refused" | "pruned";

/** One process: its recorded outcomes and, once it has returned, its ending. */
interface ProcessState {
  readonly outcomes: readonly Outcome[];
  readonly ending: Ending | null;
}

interface SystemState {
  readonly files: ReadonlyMap<string, string>;
  readonly processes: readonly ProcessState[];
  /** Process index of each step that led here, for the failure message. */
  readonly schedule: string;
}

type Program = (io: AuthorizationStoreIO) => Ending;

const consumer: Program = (io) =>
  outcomeOf(io) === "admitted" ? "admitted" : "refused";
const pruner: Program = (io) => {
  prune(io);
  return "pruned";
};

/** Advance process `index` by one store operation. */
function advance(
  state: SystemState,
  programs: readonly Program[],
  index: number,
): SystemState {
  const shared = new MemoryStoreIO();
  for (const [path, text] of state.files) {
    shared.files.set(path, text);
  }
  const io = new SteppedStoreIO(shared, state.processes[index]!.outcomes);
  let ending: Ending | null = null;
  try {
    ending = programs[index]!(io);
  } catch (error) {
    if (!(error instanceof StepEnd)) {
      throw error;
    }
  }
  return {
    files: shared.files,
    processes: state.processes.map((process, position) =>
      position === index ? { outcomes: io.outcomes, ending } : process,
    ),
    schedule: `${state.schedule}${String(index)}`,
  };
}

/** Identity of a state: the shared files and every recorded outcome. */
function keyOf({ files, processes }: SystemState): string {
  const outcomes = processes.map((process) =>
    process.outcomes.map((outcome) =>
      "error" in outcome
        ? `error ${String(outcome.error)}`
        : JSON.stringify(outcome.value ?? null),
    ),
  );
  return JSON.stringify([[...files].sort(), outcomes]);
}

/** Every distinct state the programs can reach, by depth-first search. */
function reachableStates(
  files: ReadonlyMap<string, string>,
  programs: readonly Program[],
): SystemState[] {
  const initial: SystemState = {
    files,
    processes: programs.map(() => ({ outcomes: [], ending: null })),
    schedule: "",
  };
  const visited = new Map([[keyOf(initial), initial]]);
  const pending = [initial];
  for (let state = pending.pop(); state !== undefined; state = pending.pop()) {
    for (const [index, process] of state.processes.entries()) {
      if (process.ending !== null) {
        continue;
      }
      const next = advance(state, programs, index);
      const key = keyOf(next);
      if (!visited.has(key)) {
        visited.set(key, next);
        pending.push(next);
      }
    }
  }
  return [...visited.values()];
}

describe("consumeRootGrant under every schedule", () => {
  it("admits at most one call in every interleaving of two consumers and two prunes", () => {
    // Each visited state is also the state after a crash of its unfinished
    // processes. The prunes ignore expiry, so no time margin is assumed.
    const states = reachableStates(granted().files, [
      consumer,
      consumer,
      pruner,
      pruner,
    ]);
    const admissions = ({ processes }: SystemState): number =>
      processes.filter(({ ending }) => ending === "admitted").length;
    const schedules = (selected: SystemState[]): string[] =>
      selected.map(({ schedule }) => schedule);
    const finished = states.filter(({ processes }) =>
      processes.every(({ ending }) => ending !== null),
    );

    expect(
      schedules(states.filter((state) => admissions(state) > 1)).slice(0, 5),
    ).toEqual([]);
    expect(states.some((state) => admissions(state) === 1)).toBe(true);
    expect(finished.length).toBeGreaterThan(0);
    expect(
      schedules(
        finished.filter(({ files }) =>
          [...files.keys()].some((path) => path.startsWith(`${DIRECTORY}/`)),
        ),
      ),
    ).toEqual([]);
  });
});
