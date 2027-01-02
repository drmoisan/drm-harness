/**
 * Wiring tests of the legacy-identity activation in `activate` (issue #1256).
 * The activation module is replaced with a never-settling migration promise,
 * so these tests observe only how `src/extension.ts` calls it and what it does
 * with the result.
 */

import {
  afterEach,
  beforeEach,
  describe,
  expect,
  it,
  jest,
} from "@jest/globals";

let mockMigrationSettled = false;
const mockActivateLegacyIdentity = jest.fn<
  (dependencies: unknown) => Promise<void>
>(() =>
  new Promise<void>(() => undefined).then(() => {
    mockMigrationSettled = true;
  }),
);

jest.mock("../src/legacy-identity/legacy-identity-activation", () => ({
  activateLegacyIdentity: mockActivateLegacyIdentity,
}));

import {
  activateExtension,
  createExtensionContext,
  registerCommandMock,
  resetExtensionHarnessState,
  setLegacyExtensionInstalled,
} from "./extension-test-harness";

describe("activate legacy-identity wiring", () => {
  beforeEach(() => {
    resetExtensionHarnessState();
    mockActivateLegacyIdentity.mockClear();
    mockMigrationSettled = false;
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it("calls activateLegacyIdentity once when the legacy extension is present", () => {
    // Arrange
    setLegacyExtensionInstalled(true);
    const context = createExtensionContext();

    // Act
    activateExtension(context);

    // Assert
    expect(mockActivateLegacyIdentity).toHaveBeenCalledTimes(1);
    expect(mockActivateLegacyIdentity).toHaveBeenCalledWith(
      expect.objectContaining({
        globalState: context.globalState,
        workspaceState: context.workspaceState,
      }),
    );
  });

  it("registers every new command id before activateLegacyIdentity", () => {
    // Arrange
    const context = createExtensionContext();

    // Act
    activateExtension(context);

    // Assert
    const activationOrder =
      mockActivateLegacyIdentity.mock.invocationCallOrder[0] ?? 0;
    const registrationOrders = registerCommandMock.mock.invocationCallOrder;
    expect(activationOrder).toBeGreaterThan(0);
    expect(registrationOrders.length).toBeGreaterThan(0);
    for (const order of registrationOrders) {
      expect(order).toBeLessThan(activationOrder);
    }
  });

  it("activate returns while the migration promise is pending", () => {
    // Arrange
    const context = createExtensionContext();

    // Act
    const returned = activateExtension(context);

    // Assert
    expect(returned).toBeUndefined();
    expect(mockActivateLegacyIdentity).toHaveBeenCalledTimes(1);
    expect(mockMigrationSettled).toBe(false);
  });
});
