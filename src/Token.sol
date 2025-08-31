// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @title Demo ERC20 Token for Staking
contract Token is ERC20 {
    constructor(uint256 initialSupply) ERC20("DemoToken", "DMT") {
        _mint(msg.sender, initialSupply);
    }
}
