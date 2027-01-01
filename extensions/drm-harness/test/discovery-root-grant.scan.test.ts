/**
 * Prove the tolerant root grant scan: a call is decided by its own grants only,
 * so an undecodable neighbour never refuses it. Every store is the in-memory
 * `MemoryStoreIO`; no file, process, network or clock is touched.
 */

import {
  consumeRootGrant,
  rootGrantsDirectory,
} from "../src/discovery-root-grant";
import {
  issueRootGrant,
  ROOT_GRANT_REF,
  rootGrantPath,
} from "./discovery-grant-test-support";
import { LOCATION, seeded } from "./discovery-invocation-test-support";

const NOW = new Date("2026-10-22T12:00:00Z");
const PREPARE = {
  tool: "prepare_discovery_agent",
  operation: "prepare-agent",
  inputs: {
    workspace_root: LOCATION.workspace,
    skill_id: "inventory-legacy-system",
  },
};

describe("consumeRootGrant tolerant scan", () => {
  it("admits its own grant beside an undecodable neighbour and latches it", () => {
    const io = seeded();
    issueRootGrant(io, PREPARE);
    io.files.set(`${rootGrantsDirectory(LOCATION)}/junk.json`, "{");

    const consumed = consumeRootGrant({
      location: LOCATION,
      io,
      ...PREPARE,
      now: NOW,
    });

    expect(consumed.rootGrantRef).toBe(ROOT_GRANT_REF);
    expect(io.files.has(`${rootGrantPath()}.consumed`)).toBe(true);
  });
});
