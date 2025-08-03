import { defineWorld } from "@latticexyz/world";

export default defineWorld({
  namespace: "WORKSHOP",
  systems: {
    GateSystem: {
      name: "GateSystem",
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
    GlobalCharacterWhitelist: {
      schema: {
        characterAddresses: "address[]",
      },
      key: [],
    },
  },
});
