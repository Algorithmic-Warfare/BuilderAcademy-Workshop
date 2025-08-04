// SPDX-License-Identifier: MIT
pragma solidity >=0.8.24;

import { GlobalModerators, GlobalTribeWhitelist, GlobalCharacterWhitelist, GlobalTribeBlacklist, GlobalCharacterBlacklist } from "@store/index.sol";

// MUD imports
import { ResourceId } from "@latticexyz/world/src/WorldResourceId.sol";
import { System } from "@latticexyz/world/src/System.sol";
import { NamespaceOwner } from "@latticexyz/world/src/codegen/tables/NamespaceOwner.sol";

// Internal imports
import { CoreHelpers } from "./Utils.sol";
import { ModerationErrors as Errors } from "./Errors.sol";

/**
 * @title ModerationSystem
 * @author Ergod
 * @notice System contract for managing moderation functionality
 * @dev Provides functions to manage global moderators and integrate with blacklist/whitelist systems
 * This system is responsible for enforcing moderation policies across the Tribecore ecosystem.
 */
contract ModerationSystem is System {
  /**
   * @notice Restricts function access to namespace owners
   * @dev Checks against NamespaceOwner table to verify caller is the owner
   */
  modifier onlyNamespaceOwner() {
    ResourceId namespaceId = CoreHelpers.getNamespaceId();
    address owner = NamespaceOwner.get(namespaceId);
    require(_msgSender() == owner, "Caller is not namespace owner");
    _;
  }

  /**
   * @notice Adds a new global moderator
   * @param newModerator Address of the new moderator
   * @dev Checks if the address is already a moderator to prevent duplicates
   */
  function addGlobalModerator(address newModerator) external onlyNamespaceOwner {
    address[] memory moderators = GlobalModerators.get();
    address[] memory newModerators = new address[](moderators.length + 1);
    for (uint256 i = 0; i < moderators.length; i++) {
      if (moderators[i] == newModerator) {
        revert Errors.AlreadyModerator();
      }
      newModerators[i] = moderators[i];
    }
    newModerators[moderators.length] = newModerator;
    GlobalModerators.set(newModerators);
  }

  /**
   * @notice Removes a global moderator
   * @param moderator Address of the moderator to remove
   * @dev Checks if the moderator exists before removing
   */
  function removeGlobalModerator(address moderator) external onlyNamespaceOwner {
    address[] memory moderators = GlobalModerators.get();
    address[] memory newModerators = new address[](moderators.length - 1);

    // Check if the moderator exists in the list
    bool moderatorExists = false;
    for (uint256 i = 0; i < moderators.length; i++) {
      if (moderators[i] == moderator) {
        moderatorExists = true;
        continue; // Skip the moderator to be removed
      }
      newModerators[i - (moderatorExists ? 1 : 0)] = moderators[i];
    }

    if (!moderatorExists) {
      revert Errors.NotModerator();
    }

    GlobalModerators.set(newModerators);
  }

  /**
   * @notice Checks if an address is a global moderator
   * @param account Address to check
   * @return isModerator True if the address is a moderator, false otherwise
   */
  function isGlobalModerator(address account) public view returns (bool) {
    address[] memory moderators = GlobalModerators.get();
    for (uint256 i = 0; i < moderators.length; i++) {
      if (moderators[i] == account) {
        return true;
      }
    }
    return false;
  }

  /**
   * @notice Restricts access to global moderators only
   * @dev Reverts if the caller is not a global moderator
   */
  modifier onlyGlobalModerators() {
    require(isGlobalModerator(_msgSender()), "Only global moderators can call this function");
    _;
  }

  /**
   * @notice Adds a character to the global whitelist
   * @param characterAddress Address of the character to whitelist
   * @dev Checks if the character is already whitelisted to prevent duplicates
   */
  function addGlobalWhitelistedCharacter(address characterAddress) public onlyGlobalModerators {
    address[] memory whitelistedCharacters = GlobalCharacterWhitelist.get();

    // Check if the address already exists
    for (uint256 i = 0; i < whitelistedCharacters.length; i++) {
      if (whitelistedCharacters[i] == characterAddress) {
        return; // Address already exists, do not add anything
      }
    }

    // Add the new whitelisted character address
    address[] memory newWhitelistedCharacters = new address[](whitelistedCharacters.length + 1);
    for (uint256 i = 0; i < whitelistedCharacters.length; i++) {
      newWhitelistedCharacters[i] = whitelistedCharacters[i];
    }
    newWhitelistedCharacters[whitelistedCharacters.length] = characterAddress;
    GlobalCharacterWhitelist.set(newWhitelistedCharacters);
  }

  /**
   * @notice Removes a character from the global whitelist
   * @param characterAddress Address of the character to remove from whitelist
   * @dev Checks if the character exists in the whitelist before removing
   */
  function removeGlobalWhitelistedCharacter(address characterAddress) public onlyGlobalModerators {
    address[] memory whitelistedCharacters = GlobalCharacterWhitelist.get();
    address[] memory newWhitelistedCharacters = new address[](whitelistedCharacters.length - 1);

    bool characterExists = false;
    // Check if the character address exists in the list
    for (uint256 i = 0; i < whitelistedCharacters.length; i++) {
      if (whitelistedCharacters[i] == characterAddress) {
        characterExists = true; // Character address exists, proceed to remove
      }
    }

    if (!characterExists) {
      return;
    }

    uint256 newIndex = 0;
    for (uint256 i = 0; i < whitelistedCharacters.length; i++) {
      if (characterAddress != whitelistedCharacters[i]) {
        newWhitelistedCharacters[newIndex] = whitelistedCharacters[i];
        newIndex++;
      }
    }
    GlobalCharacterWhitelist.set(newWhitelistedCharacters);
  }

  /**
   * @notice Adds a tribe to the global whitelist
   * @param tribeId ID of the tribe to whitelist
   * @dev Checks if the tribe is already whitelisted to prevent duplicates
   */
  function addGlobalWhitelistedTribe(uint256 tribeId) public onlyGlobalModerators {
    uint256[] memory whitelistedTribes = GlobalTribeWhitelist.get();

    // Check if the tribeId already exists
    for (uint256 i = 0; i < whitelistedTribes.length; i++) {
      if (whitelistedTribes[i] == tribeId) {
        return; // TribeId already exists, do not add anything
      }
    }

    // Add the new whitelisted tribeId
    uint256[] memory newWhitelistedTribes = new uint256[](whitelistedTribes.length + 1);
    for (uint256 i = 0; i < whitelistedTribes.length; i++) {
      newWhitelistedTribes[i] = whitelistedTribes[i];
    }
    newWhitelistedTribes[whitelistedTribes.length] = tribeId;
    GlobalTribeWhitelist.set(newWhitelistedTribes);
  }

  /**
   * @notice Removes a tribe from the global whitelist
   * @param tribeId ID of the tribe to remove from whitelist
   * @dev Checks if the tribe exists in the whitelist before removing
   */
  function removeGlobalWhitelistedTribe(uint256 tribeId) public onlyGlobalModerators {
    uint256[] memory whitelistedTribes = GlobalTribeWhitelist.get();
    uint256[] memory newWhitelistedTribes = new uint256[](whitelistedTribes.length - 1);

    bool tribeExists = false;
    // Check if the tribeId exists in the list
    for (uint256 i = 0; i < whitelistedTribes.length; i++) {
      if (whitelistedTribes[i] == tribeId) {
        tribeExists = true; // TribeId exists, proceed to remove
      }
    }

    if (!tribeExists) {
      return;
    }

    uint256 newIndex = 0;
    for (uint256 i = 0; i < whitelistedTribes.length; i++) {
      if (tribeId != whitelistedTribes[i]) {
        newWhitelistedTribes[newIndex] = whitelistedTribes[i];
        newIndex++;
      }
    }
    GlobalTribeWhitelist.set(newWhitelistedTribes);
  }

  /**
   * @notice Checks if a character is whitelisted
   * @param characterAddress Address of the character to check
   * @return isWhitelisted True if the character is whitelisted, false otherwise
   */
  function isCharacterWhitelisted(address characterAddress) public view returns (bool) {
    address[] memory whitelistedCharacters = GlobalCharacterWhitelist.get();
    for (uint256 i = 0; i < whitelistedCharacters.length; i++) {
      if (whitelistedCharacters[i] == characterAddress) {
        return true;
      }
    }
    return false;
  }

  /**
   * @notice Checks if a tribe is whitelisted
   * @param tribeId ID of the tribe to check
   * @return isWhitelisted True if the tribe is whitelisted, false otherwise
   */
  function isTribeWhitelisted(uint256 tribeId) public view returns (bool) {
    uint256[] memory whitelistedTribes = GlobalTribeWhitelist.get();
    for (uint256 i = 0; i < whitelistedTribes.length; i++) {
      if (whitelistedTribes[i] == tribeId) {
        return true;
      }
    }
    return false;
  }

  /**
   * @notice Adds a character to the global blacklist
   * @param characterAddress Address of the character to blacklist
   * @dev Checks if the character is already blacklisted to prevent duplicates
   */
  function addBlacklistedCharacter(address characterAddress) public onlyGlobalModerators {
    address[] memory blacklistedCharacters = GlobalCharacterBlacklist.get();

    // Check if the address already exists
    for (uint256 i = 0; i < blacklistedCharacters.length; i++) {
      if (blacklistedCharacters[i] == characterAddress) {
        return; // Address already exists, do not add anything
      }
    }

    // Add the new blacklisted character address
    address[] memory newBlacklistedCharacters = new address[](blacklistedCharacters.length + 1);
    for (uint256 i = 0; i < blacklistedCharacters.length; i++) {
      newBlacklistedCharacters[i] = blacklistedCharacters[i];
    }
    newBlacklistedCharacters[blacklistedCharacters.length] = characterAddress;
    GlobalCharacterBlacklist.set(newBlacklistedCharacters);
  }

  /**
   * @notice Removes a character from the global blacklist
   * @param characterAddress Address of the character to remove from blacklist
   * @dev Checks if the character exists in the blacklist before removing
   */
  function removeBlacklistedCharacter(address characterAddress) public onlyGlobalModerators {
    address[] memory blacklistedCharacters = GlobalCharacterBlacklist.get();
    address[] memory newBlacklistedCharacters = new address[](blacklistedCharacters.length - 1);

    bool characterExists = false;
    // Check if the character address exists in the list
    for (uint256 i = 0; i < blacklistedCharacters.length; i++) {
      if (blacklistedCharacters[i] == characterAddress) {
        characterExists = true; // Character address exists, proceed to remove
      }
    }

    if (!characterExists) {
      return;
    }

    uint256 newIndex = 0;
    for (uint256 i = 0; i < blacklistedCharacters.length; i++) {
      if (characterAddress != blacklistedCharacters[i]) {
        newBlacklistedCharacters[newIndex] = blacklistedCharacters[i];
        newIndex++;
      }
    }
    GlobalCharacterBlacklist.set(newBlacklistedCharacters);
  }

  /**
   * @notice Adds a tribe to the global blacklist
   * @param tribeId ID of the tribe to blacklist
   * @dev Checks if the tribe is already blacklisted to prevent duplicates
   */
  function addGlobalBlacklistedTribe(uint256 tribeId) public onlyGlobalModerators {
    uint256[] memory blacklistedTribes = GlobalTribeBlacklist.get();

    // Check if the tribeId already exists
    for (uint256 i = 0; i < blacklistedTribes.length; i++) {
      if (blacklistedTribes[i] == tribeId) {
        return; // TribeId already exists, do not add anything
      }
    }

    // Add the new blacklisted tribeId
    uint256[] memory newBlacklistedTribes = new uint256[](blacklistedTribes.length + 1);
    for (uint256 i = 0; i < blacklistedTribes.length; i++) {
      newBlacklistedTribes[i] = blacklistedTribes[i];
    }
    newBlacklistedTribes[blacklistedTribes.length] = tribeId;
    GlobalTribeBlacklist.set(newBlacklistedTribes);
  }

  /**
   * @notice Removes a tribe from the global blacklist
   * @param tribeId ID of the tribe to remove from blacklist
   * @dev Checks if the tribe exists in the blacklist before removing
   */
  function removeGlobalBlacklistTribe(uint256 tribeId) public onlyGlobalModerators {
    uint256[] memory blacklistedTribes = GlobalTribeBlacklist.get();
    uint256[] memory newBlacklistedTribes = new uint256[](blacklistedTribes.length - 1);

    bool tribeExists = false;
    // Check if the tribeId exists in the list
    for (uint256 i = 0; i < blacklistedTribes.length; i++) {
      if (blacklistedTribes[i] == tribeId) {
        tribeExists = true; // TribeId exists, proceed to remove
      }
    }

    if (!tribeExists) {
      return;
    }

    uint256 newIndex = 0;
    for (uint256 i = 0; i < blacklistedTribes.length; i++) {
      if (tribeId != blacklistedTribes[i]) {
        newBlacklistedTribes[newIndex] = blacklistedTribes[i];
        newIndex++;
      }
    }
    GlobalTribeBlacklist.set(newBlacklistedTribes);
  }

  /**
   * @notice Checks if a tribe is blacklisted
   * @param tribeId ID of the tribe to check
   * @return isBlacklisted True if the tribe is blacklisted, false otherwise
   */
  function isTribeBlacklisted(uint256 tribeId) public view returns (bool) {
    uint256[] memory blacklistedTribes = GlobalTribeBlacklist.get();
    for (uint256 i = 0; i < blacklistedTribes.length; i++) {
      if (blacklistedTribes[i] == tribeId) {
        return true;
      }
    }
    return false;
  }

  /**
   * @notice Checks if a character is blacklisted
   * @param characterAddress Address of the character to check
   * @return isBlacklisted True if the character is blacklisted, false otherwise
   */
  function isCharacterBlacklisted(address characterAddress) public view returns (bool) {
    address[] memory blacklistedCharacters = GlobalCharacterBlacklist.get();
    for (uint256 i = 0; i < blacklistedCharacters.length; i++) {
      if (blacklistedCharacters[i] == characterAddress) {
        return true;
      }
    }
    return false;
  }
}
