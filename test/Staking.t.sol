// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {Token} from "../src/Token.sol";
import {Staking} from "../src/Staking.sol";

contract StakingTest is Test {
    Token token;
    Staking staking;

    address alice = address(0x1);
    address bob   = address(0x2);

    function setUp() public {
        // Deploy token and staking contracts
        token = new Token(1_000_000 ether);
        staking = new Staking(address(token));

        // Give Alice and Bob some tokens
        require(token.transfer(alice, 1000 ether), "Transfer failed");
        require(token.transfer(bob, 1000 ether), "Transfer failed");

        // Approvals
        vm.startPrank(alice);
        token.approve(address(staking), type(uint256).max);
        vm.stopPrank();

        vm.startPrank(bob);
        token.approve(address(staking), type(uint256).max);
        vm.stopPrank();

        // Set reward rate (tokens per second)
        staking.setRewardRate(1 ether);
    }

    function testStake() public {
        vm.startPrank(alice);
        staking.stake(100 ether);
        vm.stopPrank();

        assertEq(staking.totalStaked(), 100 ether);
        assertEq(staking.getStakerBalance(alice), 100 ether);
    }

    function testWithdraw() public {
        vm.startPrank(alice);
        staking.stake(100 ether);
        staking.withdraw(50 ether);
        vm.stopPrank();

        assertEq(staking.totalStaked(), 50 ether);
        assertEq(staking.getStakerBalance(alice), 50 ether);
    }

    function testEarnRewards() public {
        vm.startPrank(alice);
        staking.stake(100 ether);

        // Warp forward in time 10 seconds
        vm.warp(block.timestamp + 10);

        uint256 earned = staking.earned(alice);
        assertGt(earned, 0);

        staking.getReward();
        vm.stopPrank();

        assertEq(token.balanceOf(alice), 1000 ether + earned - 100 ether); // initial + rewards - stake
    }

    function testMultipleStakers() public {
        vm.startPrank(alice);
        staking.stake(100 ether);
        vm.stopPrank();

        vm.startPrank(bob);
        staking.stake(200 ether);
        vm.stopPrank();

        vm.warp(block.timestamp + 10);

        uint256 earnedAlice = staking.earned(alice);
        uint256 earnedBob   = staking.earned(bob);

        assertGt(earnedAlice, 0);
        assertGt(earnedBob, 0);
    }
}
