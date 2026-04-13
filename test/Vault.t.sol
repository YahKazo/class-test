// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {VulnerableVault, SecureVault} from "../src/Vault.sol";
import {ReentrancyAttacker, SecureAttacker} from "../src/Attacker.sol";

contract VaultTest is Test {
    address luffy = makeAddr("luffy");
    address zoro   = makeAddr("zoro");


    function test_initial_state_vul_vault() public {
        VulnerableVault vault = new VulnerableVault();
        assertEq(address(vault).balance, 0);
        assertEq(vault.balances(luffy), 0);
    }

    function test_initial_state_secure_vault() public {
        SecureVault vault = new SecureVault();
        assertEq(address(vault).balance, 0);
        assertEq(vault.balances(zoro), 0);
    }

function test_reen_exploit_pass_on_vul_vault() public {
    VulnerableVault vault = new VulnerableVault();

    vm.deal(luffy, 5 ether);
    vm.prank(luffy);
    vault.deposit{value: 5 ether}();

    ReentrancyAttacker attacker = new ReentrancyAttacker(address(vault));
    attacker.attack{value: 1 ether}();

    assertEq(address(vault).balance, 0, "vault should be drained");

    assertEq(attacker.stolenBalance(), 6 ether, "attacker stole luffy's funds");
}


    function test_reentrancy_exploit_fails_on_secure_vault() public {
        SecureVault vault = new SecureVault();

        vm.deal(luffy, 5 ether);
        vm.prank(luffy);
        vault.deposit{value: 5 ether}();

        SecureAttacker attacker = new SecureAttacker(address(vault));
        vm.deal(address(attacker), 1 ether);

        
        vm.expectRevert();
        attacker.attack{value: 1 ether}();

    
        assertEq(address(vault).balance, 5 ether);
    }



    function test_legit_withdraw_works_on_secure_vault() public {
        SecureVault vault = new SecureVault();

        vm.deal(luffy, 3 ether);
        vm.prank(luffy);
        vault.deposit{value: 3 ether}();

        uint256 before = luffy.balance;
        vm.prank(luffy);
        vault.withdraw(2 ether);

        assertEq(luffy.balance, before + 2 ether);
        assertEq(vault.balances(luffy), 1 ether);
    }

    function test_withdraw_fails_on_insufficient_balance() public {
        SecureVault vault = new SecureVault();

        vm.deal(zoro, 1 ether);
        vm.prank(zoro);
        vault.deposit{value: 1 ether}();

        vm.prank(zoro);
        vm.expectRevert("Insufficient balance");
        vault.withdraw(2 ether);
    }
}
