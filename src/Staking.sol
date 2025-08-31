// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title Simple Staking Contract (Demo)
contract Staking is Ownable {
    IERC20 public stakingToken;

    struct Staker {
        uint256 balance;
        uint256 rewardDebt;
    }

    mapping(address => Staker) public stakers;

    uint256 public totalStaked;
    uint256 public rewardRate;          // tokens per second
    uint256 public rewardPerTokenStored;
    uint256 public lastUpdateTime;

    constructor(address _stakingToken) Ownable(msg.sender) {
        stakingToken = IERC20(_stakingToken);
        lastUpdateTime = block.timestamp;
    }

    modifier updateReward(address account) {
         _updateReward(account);
        _;
    }

    function _updateReward(address account) internal {
        rewardPerTokenStored = rewardPerToken();
        lastUpdateTime = block.timestamp;
        if (account != address(0)) {
            stakers[account].rewardDebt = earned(account);
        }
    }

    function rewardPerToken() public view returns (uint256) {
        if (totalStaked == 0) return rewardPerTokenStored;
        uint256 timeDiff = block.timestamp - lastUpdateTime;
        return rewardPerTokenStored + (timeDiff * rewardRate * 1e18) / totalStaked;
    }

    function earned(address account) public view returns (uint256) {
        return (stakers[account].balance * (rewardPerToken() - rewardPerTokenStored)) / 1e18
            + stakers[account].rewardDebt;
    }

    function stake(uint256 amount) external updateReward(msg.sender) {
        require(amount > 0, "Cannot stake 0");
        bool success = stakingToken.transferFrom(msg.sender, address(this), amount);

        // Check if the transfer was successful
        require(success, "Transfer failed");

        stakers[msg.sender].balance += amount;
        totalStaked += amount;
    }

    function withdraw(uint256 amount) external updateReward(msg.sender) {
        require(amount > 0, "Cannot withdraw 0");
        require(stakers[msg.sender].balance >= amount, "Insufficient balance");
        stakers[msg.sender].balance -= amount;
        totalStaked -= amount;
        bool success = stakingToken.transfer(msg.sender, amount);
        require(success, "Transfer failed");
    }

    function getReward() external updateReward(msg.sender) {
        uint256 reward = stakers[msg.sender].rewardDebt;
        require(reward > 0, "No rewards");
        stakers[msg.sender].rewardDebt = 0;
        bool success = stakingToken.transfer(msg.sender, reward);
        require(success, "Transfer failed");
    }

    function setRewardRate(uint256 _rate) external onlyOwner updateReward(address(0)) {
        rewardRate = _rate;
    }

    function getStakerBalance(address account) external view returns (uint256) {
        return stakers[account].balance;
    }
}
