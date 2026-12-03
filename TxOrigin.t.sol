// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {VulnerableWallet} from "../src/VulnerableWallet.sol";
import {TxOriginAttacker} from "../src/TxOriginAttacker.sol";

contract TxOriginTest is Test {
    address owner = makeAddr("owner");
    address payable thief = payable(makeAddr("thief"));
    VulnerableWallet wallet;

    function setUp() public {
        vm.deal(owner, 20 ether);
        vm.deal(thief, 5 ether);
        vm.prank(owner);
        wallet = new VulnerableWallet{value: 10 ether}();
    }

    // Test 1 : le propriétaire peut utiliser son wallet normalement.
    function test_owner_can_withdraw() public {
        uint256 before_ = owner.balance;
        vm.prank(owner, owner); // msg.sender = owner ET tx.origin = owner
        wallet.transferTo(payable(owner), 1 ether);
        assertEq(owner.balance - before_, 1 ether);
    }

    // Test 2 : un voleur qui appelle DIRECTEMENT le wallet est bloqué.
    function test_direct_attack_fails() public {
        vm.prank(thief);
        vm.expectRevert("not owner");
        wallet.transferTo(thief, 1 ether);
    }

    // Test 3 : l'attaque par contrat intermédiaire RÉUSSIT.
    function test_txorigin_exploit() public {
        TxOriginAttacker attacker = new TxOriginAttacker(address(wallet), thief);

        // La victime appelle le contrat piégé en croyant réclamer un lot.
        vm.prank(owner, owner);
        attacker.claimPrize();

        assertEq(address(wallet).balance, 0, "wallet vide");
        assertEq(thief.balance, 15 ether, "5 de depart + 10 voles");
    }
}
