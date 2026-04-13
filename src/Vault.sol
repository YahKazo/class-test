// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract VulnerableVault {
  mapping(address => uint256) public balances;

function deposit() public payable {
    balances[msg.sender] += msg.value;
}

function withdraw(uint256 amount) public {
    require(balances[msg.sender] >= amount, "Insufficient balance");

    (bool success, ) = msg.sender.call{value: amount}("");
    require(success, "Transfer failed");

        unchecked {
             balances[msg.sender] -= amount;
        }
       
    
}
}

contract SecureVault {
    mapping(address => uint256) public balances;
    bool private _locked;

    modifier nonReentrant() {
        require(!_locked, "Reentrant call");
        _locked = true;
        _;
        _locked = false;
    }   

    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw(uint256 amount) public nonReentrant {
        require(balances[msg.sender] >= amount, "Insufficient balance");

        balances[msg.sender] -= amount; 
        (bool success,) = msg.sender.call{value: amount}(""); 
        require(success, "Transfer failed");
    }
}
