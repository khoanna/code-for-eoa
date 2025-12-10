// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {SmartAccount7702} from "../src/EIP7702.sol";

contract DeployAccount is Script {
    SmartAccount7702 public account;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        account = new SmartAccount7702();

        vm.stopBroadcast();
    }
}
