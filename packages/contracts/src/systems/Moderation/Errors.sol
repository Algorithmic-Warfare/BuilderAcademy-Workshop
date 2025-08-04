// SPDX-License-Identifier: MIT
pragma solidity >=0.8.24;

library ModerationErrors {
  error NotAuthorized();
  error AlreadyModerator();
  error NotModerator();
}

library WhitelistErrors {
  error NotWhitelisted(address account);
  error AlreadyWhitelisted(address account);
}

library BlacklistErrors {
  error AlreadyBlacklisted();
  error NotBlacklisted();
}
