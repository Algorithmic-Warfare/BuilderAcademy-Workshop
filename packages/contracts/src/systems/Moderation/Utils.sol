// SPDX-License-Identifier: MIT
pragma solidity >=0.8.24;

// MUD imports
import { ResourceId } from "@latticexyz/world/src/WorldResourceId.sol";
import { WorldResourceIdLib } from "@latticexyz/world/src/WorldResourceId.sol";

// Internal imports
import { DEPLOYMENT_NAMESPACE } from "../Constants.sol";

/**
 * @title CoreHelpers
 * @author Ergod
 * @notice Library providing utility functions for the Core system
 * @dev Contains helper functions used by CoreSystem and other core components
 */
library CoreHelpers {
  /**
   * @notice Retrieves the namespace ID for the current deployment
   * @dev Uses the DEPLOYMENT_NAMESPACE constant to encode the namespace ID
   * @return namespaceId The encoded namespace ID
   */
  function getNamespaceId() internal pure returns (ResourceId) {
    return WorldResourceIdLib.encodeNamespace(DEPLOYMENT_NAMESPACE);
  }
}
