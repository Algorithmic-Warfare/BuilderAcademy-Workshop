/**
 * @title Gate System
 * @author Ergod
 * @notice This system is maintained by Algorithmic Warfare.
 * @dev This contract implements the logic for gate access control in the Eve Frontier game.
 * It extends the AssemblySystem to provide functionality for managing gate access.
 * The gate access is controlled by whitelist logic, where only whitelisted characters
 * from whitelisted tribes can pass through the gate.
 */

pragma solidity >=0.8.24;

// Eveworld imports
import { OwnershipByObject } from "@eveworld/world-v2/src/namespaces/evefrontier/codegen/tables/OwnershipByObject.sol";

// MUD imports
import { IERC721 } from "@latticexyz/world-modules/src/modules/erc721-puppet/IERC721.sol";
import { System } from "@latticexyz/world/src/System.sol";

// Tribecore imports
import { DecisionHelpers } from "./Utils.sol";

contract GateSystem is System {
  /**
   * @notice Restricts function access to the owner of a smart object
   * @param smartObjectId Identifier of the smart object
   * @dev Checks against OwnershipByObject table to verify caller is the owner
   */
  modifier onlyOwner(uint256 smartObjectId) {
    address owner = OwnershipByObject.get(smartObjectId);
    require(_msgSender() == owner, "Only owner can call this function");
    _;
  }

  /**
   * @notice Check if a character can jump through a gate
   * @param characterId The ID of the character trying to jump
   * @param sourceGateId The ID of the source gate
   * @param destinationGateId The ID of the destination gate
   * @return true if the character can jump through the gate, false otherwise
   * @dev This function checks if the character and their tribe are whitelisted.
   * The gate IDs are provided for consistency with the SmartGateSystem interface,
   * but they are not used in the whitelist logic.
   */
  function canJump(uint256 characterId, uint256 sourceGateId, uint256 destinationGateId) public view returns (bool) {
    return DecisionHelpers.canPassGate(characterId);
  }
}
