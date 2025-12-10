// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccountStorage} from "./Storage.sol";

contract SmartAccount7702 {
    struct Call {
        address to;
        uint256 value;
        bytes data;
    }

    error AlreadyInitialized();
    error NotAuthorized();
    error CallFailed(uint256 index, bytes reason);

    /// @notice One-time initialization for this delegated EOA.
    /// @dev Must be called with `_owner` = delegated EOA address.
    function initialize(address _owner) external {
        AccountStorage.Layout storage s = AccountStorage.layout();
        if (s.isInitialized) revert AlreadyInitialized();

        require(_owner == address(this), "Owner must be this delegated EOA");

        s.owner = _owner;
        s.isInitialized = true;
    }

    /// @notice Execute a batch of calls from this EOA-smart-account.
    function execute(Call[] calldata calls) external payable {
        _requireFromOwner();

        for (uint256 i = 0; i < calls.length; i++) {
            (bool success, bytes memory result) = calls[i].to.call{value: calls[i].value}(calls[i].data);

            if (!success) {
                assembly ("memory-safe") {
                    revert(add(result, 32), mload(result))
                }
            }
        }
    }

    function owner() external view returns (address) {
        return AccountStorage.layout().owner;
    }

    function _requireFromOwner() internal view {
        AccountStorage.Layout storage s = AccountStorage.layout();
        if (msg.sender != s.owner && msg.sender != address(this)) {
            revert NotAuthorized();
        }
    }

    receive() external payable {}
    fallback() external payable {}
}
