// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {SmartAccount7702} from "../src/EIP7702.sol";
import {AccountStorage} from "../src/Storage.sol";

contract SmartAccount7702Test is Test {
    SmartAccount7702 impl;
    address ACCOUNT;

    SmartAccount7702 account;

    address user = address(0xBEEF);
    address attacker = address(0xDEAD);

    function setUp() public {
        ACCOUNT = address(0x1234);

        impl = new SmartAccount7702();

        // Deploy the account with the implementation's code
        vm.etch(ACCOUNT, address(impl).code);

        account = SmartAccount7702(payable(ACCOUNT));

        vm.deal(ACCOUNT, 10 ether);
    }

    function testInitialize() public {
        vm.prank(ACCOUNT);

        account.initialize(ACCOUNT);

        assertEq(account.owner(), ACCOUNT);
    }

    function testInitializeWrongOwnerReverts() public {
        vm.prank(ACCOUNT);

        vm.expectRevert("Owner must be this delegated EOA");
        account.initialize(user); 
    }

    function testInitializeTwiceReverts() public {
        vm.startPrank(ACCOUNT);
        account.initialize(ACCOUNT);

        vm.expectRevert(SmartAccount7702.AlreadyInitialized.selector);
        account.initialize(ACCOUNT);
        vm.stopPrank();
    }

    function testExecuteOnlyOwner() public {
        // Initialize
        vm.prank(ACCOUNT);
        account.initialize(ACCOUNT);

        // Attacker tries to call execute
        vm.prank(attacker);

        vm.expectRevert(SmartAccount7702.NotAuthorized.selector);
        SmartAccount7702.Call[] memory calls = new SmartAccount7702.Call[](1);
        account.execute(calls);
    }

    function testExecuteSendETH() public {
        // Initialize
        vm.prank(ACCOUNT);
        account.initialize(ACCOUNT);

        SmartAccount7702.Call[] memory calls = new SmartAccount7702.Call[](1);
        calls[0] = SmartAccount7702.Call({to: user, value: 1 ether, data: ""});

        uint256 before = user.balance;

        vm.prank(ACCOUNT);
        account.execute{value: 1 ether}(calls);

        assertEq(user.balance, before + 1 ether);
    }

    function testExecuteWithCallData() public {
        vm.prank(ACCOUNT);
        account.initialize(ACCOUNT);

        Helper helper = new Helper();

        bytes memory data = abi.encodeWithSelector(helper.increment.selector);

        SmartAccount7702.Call[] memory calls = new SmartAccount7702.Call[](1);
        calls[0] = SmartAccount7702.Call({
            to: address(helper),
            value: 0,
            data: data
        });

        vm.prank(ACCOUNT);
        account.execute(calls);

        assertEq(helper.counter(), 1);
    }
}

contract Helper {
    uint256 public counter;

    function increment() external {
        counter++;
    }
}

contract Reverter {
    fallback() external {
        revert("Nope");
    }
}
