import { defineWorld } from "@latticexyz/world";

export default defineWorld({
  namespace: "WORKSHOP",
  systems: {
    TurretSystem: {
      name: "TurretSystem",
    },
  },
  codegen: {
    generateSystemLibraries: true,
  },
  tables: {
    GlobalModerators: {
      schema: {
        moderators: "address[]",
      },
      key: [],
    },
    GlobalTribeWhitelist: {
      schema: {
        tribeIds: "uint256[]",
      },
      key: [],
    },
    GlobalTribeBlacklist: {
      schema: {
        tribeIds: "uint256[]",
      },
      key: [],
    },
    GlobalCharacterBlacklist: {
      schema: {
        characterAddresses: "address[]",
      },
      key: [],
    },
    GlobalCharacterWhitelist: {
      schema: {
        characterAddresses: "address[]",
      },
      key: [],
    },
  },
});
