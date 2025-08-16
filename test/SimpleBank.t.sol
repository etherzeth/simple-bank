// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test, console} from "forge-std/Test.sol";
import {SimpleBank} from "../src/SimpleBank.sol";

contract SimpleBankTest is Test {
    SimpleBank public simpleBank;

    address user = address(0xABCD);
    address owner = address (0xBEEF);
    
    function setUp() public {
        vm.startPrank(owner);
        simpleBank = new SimpleBank();
        vm.stopPrank();

        vm.deal(user, 7 ether);
        vm.deal(owner, 7 ether);
    }

    function testDepositSuccess() public {
        vm.prank(user);
        simpleBank.deposit{value: 0.051 ether}();
        assertEq(simpleBank.totals(), 0.051 ether);
    }

    function testDepositFailsOnZero() public {
        vm.prank(user);
        vm.expectRevert(SimpleBank.ZeroAmount.selector);
        simpleBank.deposit{value: 0 ether}();
    }

    function testDepositFailsOnLowAmount() public {
        vm.prank(user);
        vm.expectRevert(SimpleBank.Insufficient.selector);
        simpleBank.deposit{value: 0.005 ether}();
    }

    function testWithdrawFailsIfNotOwner() public {
        vm.startPrank(user);
        simpleBank.deposit{value: 0.1 ether}();
        vm.stopPrank();

        vm.startPrank(user);
        vm.expectRevert("Not Owner");
        simpleBank.withdraw(0.1 ether);
        vm.stopPrank();
    }

    function testWithdrawSucceedsIfOwner() public {
        vm.startPrank(owner);
        simpleBank.deposit{value: 0.1 ether}();
        
        simpleBank.withdraw(0.1 ether);
        
        vm.stopPrank();

        assertEq(simpleBank.checkBalances(owner), 0);
        assertEq(simpleBank.totals(), 0);
    }

    function testWithdrawFailsOnLowBalance() public {
        vm.prank(user);
        simpleBank.deposit{value: 1 ether}();

        vm.startPrank(owner);
        vm.expectRevert(SimpleBank.Insufficient.selector);
        simpleBank.withdraw(2 ether);
        vm.stopPrank();
    }

    function testWithdrawSuccess() public{
        vm.prank(user);
        simpleBank.deposit{value: 5  ether}();

        vm.startPrank(owner);
        simpleBank.withdraw(5 ether);
        vm.stopPrank();

        assertEq(simpleBank.totals(), 0);
    }
}