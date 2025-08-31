// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {Token} from "../src/Token.sol";
import {Staking} from "../src/Staking.sol";

contract DeployScript is Script {
    function run() external {
        vm.startBroadcast();

        Token token = new Token(1_000_000 ether);
        Staking staking = new Staking(address(token));

        require(token.transfer(msg.sender, 1000 ether), "Transfer failed");
        staking.setRewardRate(1 ether);

        vm.stopBroadcast();
    }
}
