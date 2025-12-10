// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

library AccountStorage {
    bytes32 constant STORAGE_SLOT = bytes32(uint256(keccak256("account.storage")) - 1);

    struct Layout {
        address owner;
        bool isInitialized;
    }

    function layout() internal pure returns (Layout storage l) {
        bytes32 slot = STORAGE_SLOT;
        assembly { l.slot := slot }
    }
}
