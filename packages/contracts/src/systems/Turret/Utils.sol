//SPDX-License-Identifier: MIT
pragma solidity >=0.8.21;

// Eveworld imports
import { Characters } from "@eveworld/world-v2/src/namespaces/evefrontier/codegen/tables/Characters.sol";
import { OwnershipByObject } from "@eveworld/world-v2/src/namespaces/evefrontier/codegen/tables/OwnershipByObject.sol";
import { TargetPriority, Turret, SmartTurretTarget } from "@eveworld/world-v2/src/namespaces/evefrontier/systems/smart-turret/types.sol";

// Tribecore imports
import { PriorityHelpers } from "./Utils.sol";
import { moderationSystem } from "@libraries/ModerationSystemLib.sol";

/**
 * @title PriorityHelpers
 * @author Ergod
 * @notice This library is used to filter, push, and order targets based on their priority weight.
 */
library PriorityHelpers {
  /**
   * Filters the priority queue based on a provided filter function.
   * @param priorityQueue List of targets ordered by priority, with index 0 being the lowest priority
   * @param filter Logic to filter targets.
   * @return filteredPriorityQueue List of targets ordered by priority after filtering
   */
  function filterProximityPriorityQueue(
    TargetPriority[] memory priorityQueue,
    function(SmartTurretTarget memory) returns (bool) filter
  ) internal returns (TargetPriority[] memory) {
    // Initialize the array with the maximum possible size
    TargetPriority[] memory filteredPriorityQueue = new TargetPriority[](priorityQueue.length);

    // Filter the input array and count the filtered elements
    uint256 count;
    for (uint256 i; i < priorityQueue.length; i++) {
      if (filter(priorityQueue[i].target)) {
        filteredPriorityQueue[count++] = priorityQueue[i];
      }
    }

    // Resize the output array to the right size
    assembly {
      mstore(filteredPriorityQueue, count)
    }

    return filteredPriorityQueue;
  }

  /**
   * Adds a new target to the priority queue.
   * @param priorityQueue List of targets ordered by priority, with index 0 being the lowest priority
   * @param newTarget Newly detected target for the turret
   * @return newPriorityQueue Updated list of targets ordered by priority after adding the new target
   * @notice This function appends the new target to the end of the priority queue.
   */
  function pushPriorityQueue(
    TargetPriority[] memory priorityQueue,
    TargetPriority memory newTarget
  ) internal pure returns (TargetPriority[] memory) {
    TargetPriority[] memory newPriorityQueue = new TargetPriority[](priorityQueue.length + 1);
    for (uint256 i; i < priorityQueue.length; i++) {
      newPriorityQueue[i] = priorityQueue[i];
    }
    newPriorityQueue[priorityQueue.length] = newTarget;
    return newPriorityQueue;
  }

  /**
   * Orders the priority queue based on the weight of each target.
   * @param priorityQueue List of targets ordered by priority, with index 0 being the lowest priority
   * @return orderedPriorityQueue List of targets ordered by priority after sorting
   * @notice This function sorts the priority queue in ascending order based on the weight of each target.
   * It uses a simple bubble sort algorithm for demonstration purposes.
   * In production, consider using a more efficient sorting algorithm.
   */
  function orderPriorityQueue(TargetPriority[] memory priorityQueue) internal pure returns (TargetPriority[] memory) {
    for (uint256 i = 0; i < priorityQueue.length; i++) {
      for (uint256 j = i + 1; j < priorityQueue.length; j++) {
        if (priorityQueue[i].weight > priorityQueue[j].weight) {
          TargetPriority memory temp = priorityQueue[i];
          priorityQueue[i] = priorityQueue[j];
          priorityQueue[j] = temp;
        }
      }
    }
    return priorityQueue;
  }

  function computePriorityWeight(
    uint256 hpRatio,
    uint256 armorRatio,
    uint256 shieldRatio
  ) public pure returns (uint256) {
    uint256 weight = 0;
    if (hpRatio < 50) {
      weight += 50;
    }
    if (shieldRatio < 50) {
      weight += 30;
    }
    if (armorRatio < 50) {
      weight += 20;
    }
    return weight;
  }
}

library DecisionHelpers {
  /**
   * Decision function based on moderation systems.
   * @param characterAddress the address of the character
   * @param tribeId ID of the tribe
   * @return bool indicating whether the character or tribe is blacklisted or not whitelisted
   * @notice Key behavior:
   * - Blacklists override everything (cases 1-3)
   * - Whitelists act as exceptions only when no blacklists exist (cases 5-7)
   * - Default shooting when no lists apply (case 4)
   *
   * Scenario Matrix
   *
   * | Case | Char Blacklisted (A) | Tribe Blacklisted (B) | Char Whitelisted (C) | Tribe Whitelisted (D) | Result  |
   * |------|-----------------------|------------------------|-----------------------|------------------------|---------|
   * | 1    | Yes                   | Yes                    | Any                   | Any                    | Shoot   |
   * | 2    | Yes                   | No                     | Any                   | Any                    | Shoot   |
   * | 3    | No                    | Yes                    | Any                   | Any                    | Shoot   |
   * | 4    | No                    | No                     | No                    | No                     | Shoot   |
   * | 5    | No                    | No                     | Yes                   | No                     | Don't   |
   * | 6    | No                    | No                     | No                    | Yes                    | Don't   |
   * | 7    | No                    | No                     | Yes                   | Yes                    | Don't   |
   *
   */
  function __shouldShootBasedOnModeration(address characterAddress, uint256 tribeId) internal view returns (bool) {
    return
      (moderationSystem.isCharacterBlacklisted(characterAddress) || moderationSystem.isTribeBlacklisted(tribeId)) ||
      !(moderationSystem.isCharacterWhitelisted(characterAddress) || moderationSystem.isTribeWhitelisted(tribeId));
  }

  function __shouldShootBasedOnTargetType(uint256 shipTypeId) internal pure returns (bool) {
    // Only shoot at a selection of ship types, Reiver, Reflex, and Wend.
    if (
      TargetHelpers.isReiver(shipTypeId) ||
      TargetHelpers.isReflex(shipTypeId) ||
      TargetHelpers.isWend(shipTypeId) ||
      TargetHelpers.isRecurve(shipTypeId)
    ) {
      return true;
    }
    return false;
  }

  function shouldShootInProximity(SmartTurretTarget memory target) internal view returns (bool) {
    address characterAddress = OwnershipByObject.get(target.characterId);
    uint256 characterTribeId = Characters.getTribeId(target.characterId);
    uint256 shipTypeId = target.shipTypeId;
    if (
      __shouldShootBasedOnModeration(characterAddress, characterTribeId) && __shouldShootBasedOnTargetType(shipTypeId)
    ) {
      return true;
    }

    return false;
  }

  function shouldShootVictimOnAggression(
    SmartTurretTarget memory aggressor,
    SmartTurretTarget memory victim
  ) internal view returns (bool) {
    address characterAddress = OwnershipByObject.get(victim.characterId);
    uint256 characterTribeId = Characters.getTribeId(victim.characterId);
    uint256 shipTypeId = victim.shipTypeId;
    if (
      __shouldShootBasedOnModeration(characterAddress, characterTribeId) && __shouldShootBasedOnTargetType(shipTypeId)
    ) {
      return true;
    }

    return false;
  }

  function shouldShootAggressorOnAggression(
    SmartTurretTarget memory aggressor,
    SmartTurretTarget memory victim
  ) internal view returns (bool) {
    address characterAddress = OwnershipByObject.get(aggressor.characterId);
    uint256 characterTribeId = Characters.getTribeId(aggressor.characterId);
    uint256 shipTypeId = aggressor.shipTypeId;
    if (
      __shouldShootBasedOnModeration(characterAddress, characterTribeId) && __shouldShootBasedOnTargetType(shipTypeId)
    ) {
      return true;
    }

    return false;
  }
}

library TargetHelpers {
  uint256 constant RECURVE = 87846;
  uint256 constant REIVER = 87848;
  uint256 constant REFLEX = 87847;
  uint256 constant WEND = 87698;

  function isReiver(uint256 shipTypeId) internal pure returns (bool) {
    return shipTypeId == REIVER;
  }

  function isReflex(uint256 shipTypeId) internal pure returns (bool) {
    return shipTypeId == REFLEX;
  }

  function isWend(uint256 shipTypeId) internal pure returns (bool) {
    return shipTypeId == WEND;
  }

  function isRecurve(uint256 shipTypeId) internal pure returns (bool) {
    return shipTypeId == RECURVE;
  }
}
