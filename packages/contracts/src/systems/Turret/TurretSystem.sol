// SPDX-License-Identifier: MIT
pragma solidity >=0.8.24;

// Eveworld imports
import { Characters } from "@eveworld/world-v2/src/namespaces/evefrontier/codegen/tables/Characters.sol";
import { OwnershipByObject } from "@eveworld/world-v2/src/namespaces/evefrontier/codegen/tables/OwnershipByObject.sol";
import { TargetPriority, Turret, SmartTurretTarget, AggressionParams } from "@eveworld/world-v2/src/namespaces/evefrontier/systems/smart-turret/types.sol";
import { System } from "@latticexyz/world/src/System.sol";

// Tribecore imports
import { PriorityHelpers, DecisionHelpers } from "./Utils.sol";

/**
 * @title TurretSystem
 * @author Ergod
 * @notice This system is maintained by Algorithmic Warfare.
 * @dev This contract implements the logic for smart turrets in the Eve Frontier game.
 * It extends the AssemblySystem to provide functionality for managing smart turrets.
 * @dev This system allows turrets to make decisions based on proximity and aggression.
 * It includes functions to filter and prioritize targets based on turret logic.
 * It also provides a way to handle turret ownership and interactions with characters.
 */
contract TurretSystem is System {
  /**
   * Triggers when a smart turret detects a target within proximity.
   * @param smartTurretId Identifier for the smart turret
   * @param priorityQueue List of existing targets ordered by priority, with index 0 being the lowest priority
   * @param turret Turret data structure containing turret properties
   * @param turretTarget Newly detected target for the turret
   * @return updatedPriorityQueue Updated list of targets ordered by priority after applying proximity logic
   * @notice This function implements the logic for smart turret targeting based on proximity.
   * It filters the existing priority queue to include only targets that are within proximity.
   * If the turret should shoot the target based on proximity, it adds the target to the priority queue
   * and orders the queue by priority weight.
   * @dev The function uses the DecisionHelpers to determine if the turret should shoot in proximity.
   * It also uses the PriorityHelpers to filter, push, and order the priority queue.
   * The priority weight is computed based on the target's health, armor, and shield ratios.
   */
  function inProximity(
    uint256 smartTurretId,
    TargetPriority[] memory priorityQueue,
    Turret memory turret,
    SmartTurretTarget memory turretTarget
  ) public returns (TargetPriority[] memory updatedPriorityQueue) {
    updatedPriorityQueue = PriorityHelpers.filterProximityPriorityQueue(
      priorityQueue,
      DecisionHelpers.shouldShootInProximity
    );
    if (DecisionHelpers.shouldShootInProximity(turretTarget)) {
      updatedPriorityQueue = PriorityHelpers.pushPriorityQueue(
        updatedPriorityQueue,
        TargetPriority(
          turretTarget,
          PriorityHelpers.computePriorityWeight(turretTarget.hpRatio, turretTarget.armorRatio, turretTarget.shieldRatio)
        )
      );

      updatedPriorityQueue = PriorityHelpers.orderPriorityQueue(updatedPriorityQueue);
    }
  }

  /**
   * Triggers when a smart turret detects aggression within its range.
   * @param params Parameters for aggression logic including aggressor, victim, and priority queue
   * @return updatedPriorityQueue Updated list of targets ordered by priority after applying aggression logic
   * @notice This function implements the logic for smart turret aggression.
   * It checks if the turret should shoot the aggressor or victim based on their states.
   * If both of them are blacklisted, it will start shooting the aggressor to ruin his day.
   * If one of them is blacklisted, it will shoot them imediately.
   */
  function aggression(
    AggressionParams memory params
  ) public view returns (TargetPriority[] memory updatedPriorityQueue) {
    updatedPriorityQueue = params.priorityQueue;
    if (DecisionHelpers.shouldShootAggressorOnAggression(params.aggressor, params.victim)) {
      updatedPriorityQueue = PriorityHelpers.pushPriorityQueue(
        updatedPriorityQueue,
        TargetPriority(
          params.aggressor,
          PriorityHelpers.computePriorityWeight(
            params.aggressor.hpRatio,
            params.aggressor.armorRatio,
            params.aggressor.shieldRatio
          )
        )
      );
    }
    if (DecisionHelpers.shouldShootVictimOnAggression(params.aggressor, params.victim)) {
      updatedPriorityQueue = PriorityHelpers.pushPriorityQueue(
        updatedPriorityQueue,
        TargetPriority(
          params.victim,
          PriorityHelpers.computePriorityWeight(
            params.victim.hpRatio,
            params.victim.armorRatio,
            params.victim.shieldRatio
          )
        )
      );
    }
  }
}
