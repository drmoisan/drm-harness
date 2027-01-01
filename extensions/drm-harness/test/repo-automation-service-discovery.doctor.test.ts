/**
 * Prove the doctor projection takes the host and session from the root grant
 * of the doctor call and otherwise answers `context-missing`; the runtime is
 * an in-memory launcher and no Python process, filesystem or network is
 * touched.
 */

import { describe, expect, it, jest } from "@jest/globals";

jest.mock("vscode", () => ({}), { virtual: true });

import { DiscoveryAuthorityError } from "../src/discovery-authority";
import { DiscoveryAuthorizationError } from "../src/discovery-authorization";
import { rootGrantsDirectory } from "../src/discovery-root-grant";
import { projectDoctorCapability } from "../src/repo-automation-service-discovery-agent";
import { issueRootGrant, rootGrantPath } from "./discovery-grant-test-support";
import { LOCATION, RUNTIME, seeded } from "./discovery-invocation-test-support";
import type { MemoryStoreIO } from "./discovery-store-test-helpers";
import {
  buildServiceResult,
  FakeLauncher,
  successOutcome,
} from "./discovery-test-helpers";
import {
  provider,
  service,
  WS_ROOT,
} from "./repo-automation-service-discovery-test-support";

const DOCTOR_RAW = { workspace_root: WS_ROOT };

describe("discovery request composition", () => {
  describe("doctor capability projection", () => {
    const unavailable = {
      code: "DISCOVERY_ENFORCEMENT_UNAVAILABLE",
      severity: "warning" as const,
      artifact_path: null,
      pointer: "/summary/deployment",
      related_ids: [],
      related_paths: [],
      message: "Native discovery capability has not been verified.",
      next_action: "Install and verify a supported native capability provider.",
    };
    const doctor = (runtime: typeof RUNTIME | null = RUNTIME) =>
      new FakeLauncher(
        successOutcome(
          buildServiceResult({
            operation: "doctor",
            runtime,
            findings: [unavailable],
          }),
        ),
      );
    const codes = (result: {
      discovery?: {
        findings: ReadonlyArray<{ code: string; message: string }>;
      };
    }) =>
      result.discovery?.findings.map(
        (finding) => `${finding.code} ${finding.message}`,
      ) ?? [];
    /** Seed the root grant the native gate issued for the doctor call. */
    const granted = (io: MemoryStoreIO): MemoryStoreIO => {
      issueRootGrant(io, {
        tool: "run_discovery_doctor",
        operation: "doctor",
        inputs: DOCTOR_RAW,
      });
      return io;
    };
    const doctorInput = { workspaceRoot: WS_ROOT, toolInputs: DOCTOR_RAW };
    /** Path of one file beside the doctor grant in `root-grants/`. */
    const neighbour = (name: string): string =>
      `${rootGrantsDirectory(LOCATION)}/${name}`;
    /** The fields every warning about one skipped grant file carries. */
    const skipWarning = (name: string) => ({
      code: "DISCOVERY_ROOT_GRANT_SKIPPED",
      severity: "warning",
      pointer: "/summary/deployment",
      next_action: expect.stringContaining(name),
    });

    it("projects the lazily created host provider without an injected one", async () => {
      // Production never injects a provider, so the doctor must still project the
      // session capability; a call no host gate observed has no root grant, which
      // is the exact context-missing deficiency, reported before any protected
      // path is resolved.
      const result = await service(doctor()).runDiscoveryDoctor({
        workspaceRoot: WS_ROOT,
      });
      expect(codes(result)).toEqual([
        `${unavailable.code} Native discovery capability is unavailable (context-missing): no root grant of the native host gate supplied a session context for this call.`,
      ]);
    });

    it("reports a verified capability from the protected attestation of the grant's session", async () => {
      const io = granted(seeded());
      const result = await service(doctor(), provider(io)).runDiscoveryDoctor(
        doctorInput,
      );
      expect(codes(result)).toEqual([
        expect.stringContaining(
          "DISCOVERY_ENFORCEMENT_VERIFIED Native discovery capability verified by attestation attestation-alpha",
        ),
      ]);
      expect(io.files.has(`${rootGrantPath()}.consumed`)).toBe(true);
    });

    it("reports the verified capability and one skip warning beside a malformed unrelated grant", async () => {
      const io = granted(seeded());
      io.files.set(neighbour("junk.json"), "{");

      const result = await service(doctor(), provider(io)).runDiscoveryDoctor(
        doctorInput,
      );

      expect(codes(result)).toEqual([
        expect.stringContaining("DISCOVERY_ENFORCEMENT_VERIFIED"),
        expect.stringContaining("DISCOVERY_ROOT_GRANT_SKIPPED"),
      ]);
      expect(result.discovery?.findings[1]).toMatchObject(
        skipWarning("junk.json"),
      );
    });

    it("reports a skip warning on the refused path without a doctor grant", async () => {
      const io = seeded();
      io.files.set(neighbour("b-junk.json"), "{");
      io.files.set(neighbour("a-junk.json"), "[]");

      const result = await service(doctor(), provider(io)).runDiscoveryDoctor(
        doctorInput,
      );

      const findings = result.discovery?.findings ?? [];
      expect(findings).toHaveLength(3);
      expect(findings[0]?.message).toContain("(context-missing)");
      expect(findings[1]).toMatchObject(skipWarning("a-junk.json"));
      expect(findings[2]).toMatchObject(skipWarning("b-junk.json"));
    });

    /** Seed a readable but invalid grant bound to the doctor call itself. */
    const grantedInvalid = (io: MemoryStoreIO): string => {
      const ref = issueRootGrant(io, {
        tool: "run_discovery_doctor",
        operation: "doctor",
        inputs: DOCTOR_RAW,
        host: "cursor",
      });
      return `${ref}.json`;
    };

    it("names an invalid root grant bound to the doctor call and answers context-missing", async () => {
      const io = seeded();
      const name = grantedInvalid(io);

      const result = await service(doctor(), provider(io)).runDiscoveryDoctor(
        doctorInput,
      );

      const findings = result.discovery?.findings ?? [];
      expect(codes(result)).toEqual([
        expect.stringContaining("(context-missing)"),
        expect.stringContaining(`${name} was skipped`),
      ]);
      expect(findings[1]).toMatchObject(skipWarning(name));
      expect(findings[1]?.message).toContain("(envelope fields)");
      expect(io.files.has(rootGrantPath())).toBe(true);
      expect(io.files.has(`${rootGrantPath()}.consumed`)).toBe(false);
    });

    it("lists skipped neighbours before the invalid grant of the doctor call", async () => {
      const io = seeded();
      const name = grantedInvalid(io);
      io.files.set(neighbour("z-junk.json"), "{");

      const result = await service(doctor(), provider(io)).runDiscoveryDoctor(
        doctorInput,
      );

      expect(codes(result)).toEqual([
        expect.stringContaining("(context-missing)"),
        expect.stringContaining("z-junk.json was skipped"),
        expect.stringContaining(`${name} was skipped`),
      ]);
    });

    it.each([
      ["the listing is refused", true, DOCTOR_RAW],
      ["the input is not canonical", false, { ...DOCTOR_RAW, ratio: 1.5 }],
    ])(
      "answers context-missing when the skip list cannot be computed: %s",
      async (_label, refuseListing, toolInputs) => {
        const io = seeded();
        io.files.set(neighbour("junk.json"), "{");
        if (refuseListing) {
          io.listEntries = () => {
            throw new DiscoveryAuthorizationError(
              "AUTHORIZATION_IO",
              "listing refused",
            );
          };
        }

        const result = await service(doctor(), provider(io)).runDiscoveryDoctor(
          { workspaceRoot: WS_ROOT, toolInputs },
        );

        expect(codes(result)).toEqual([
          expect.stringContaining("(context-missing)"),
        ]);
      },
    );

    it("propagates a non-authorization error raised while listing skipped files", async () => {
      const io = seeded();
      const fault = new Error("disk fault");
      const listed = io.listEntries.bind(io);
      let calls = 0;
      io.listEntries = (directory) => {
        calls += 1;
        if (calls > 1) {
          throw fault;
        }
        return listed(directory);
      };

      await expect(
        service(doctor(), provider(io)).runDiscoveryDoctor(doctorInput),
      ).rejects.toBe(fault);
      expect(calls).toBe(2);
    });

    it("reports no skip warning and reads no grant without raw tool input", async () => {
      const io = seeded();
      io.files.set(neighbour("junk.json"), "{");

      const result = await service(doctor(), provider(io)).runDiscoveryDoctor({
        workspaceRoot: WS_ROOT,
      });

      expect(codes(result)).toEqual([
        expect.stringContaining("(context-missing)"),
      ]);
      expect(io.operations.join("\n")).not.toContain("root-grants");
    });

    it.each([
      [
        "a missing attestation",
        granted(seeded(null)),
        {},
        "(attestation-missing)",
      ],
      ["no root grant for this call", seeded(), {}, "(context-missing)"],
      [
        "an unreadable activation",
        granted(seeded()),
        {
          activation: () => ({
            envelope: () => {
              throw new DiscoveryAuthorityError(
                "ACTIVATION_INACTIVE",
                "inactive",
              );
            },
          }),
        },
        "(activation-unavailable)",
      ],
    ])(
      "explains %s as a deficiency warning",
      async (_label, io, overrides, text) => {
        const before = new Set(io.files.keys());
        const result = await service(
          doctor(),
          provider(io, overrides),
        ).runDiscoveryDoctor(doctorInput);
        expect(codes(result)).toEqual([
          expect.stringContaining(
            `DISCOVERY_ENFORCEMENT_UNAVAILABLE Native discovery capability is unavailable ${text}`,
          ),
        ]);
        // Doctor writes nothing protected; at most the consumed grant latch appears.
        const added = [...io.files.keys()].filter((key) => !before.has(key));
        expect(added.every((key) => key.endsWith(".consumed"))).toBe(true);
      },
    );

    it("names a runtime without identity and passes through results without a discovery payload", async () => {
      const result = await service(
        doctor(null),
        provider(granted(seeded())),
      ).runDiscoveryDoctor(doctorInput);
      expect(codes(result)).toEqual([
        expect.stringContaining("(runtime-mismatch)"),
      ]);
      const bare = {
        tool: "run_discovery_doctor" as const,
        workspaceRoot: WS_ROOT,
        summary: "none",
      };
      expect(
        projectDoctorCapability(provider(seeded()), doctorInput, bare),
      ).toBe(bare);
    });
  });
});
