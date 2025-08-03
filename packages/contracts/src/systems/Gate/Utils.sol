pragma solidity >=0.8.24;

// Eveworld imports
import { OwnershipByObject } from "@eveworld/world-v2/src/namespaces/evefrontier/codegen/tables/OwnershipByObject.sol";
import { Characters } from "@eveworld/world-v2/src/namespaces/evefrontier/codegen/tables/Characters.sol";

import { moderationSystem } from "@libraries/ModerationSystemLib.sol";

/**
 * @title Gate Decision Helpers
 * @author Ergod
 * @notice This library contains helper functions for gate access control.
 * It provides functions to check if a character and their tribe are whitelisted.
 */
library DecisionHelpers {
  /**
   * @notice Check if a character can pass through a gate
   * @param characterId The ID of the character to check
   * @return true if the character and their tribe are both whitelisted, false otherwise
   */
  function canPassGate(uint256 characterId) internal view returns (bool) {
    uint256 tribeId = Characters.getTribeId(characterId);
    address characterAddress = OwnershipByObject.getAccount(characterId);

    return moderationSystem.isCharacterWhitelisted(characterAddress) || moderationSystem.isTribeWhitelisted(tribeId);
  }
}
