// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.7;

import "forge-std/Test.sol";
import "../src/Bank.sol";

contract BankTest is Test {
    Bank public bank;
    address public owner;
    address public user1;
    address public user2;
    address public user3;
    address public user4;

    function setUp() public {
        owner = address(this);
        user1 = address(0x1);
        user2 = address(0x2);
        user3 = address(0x3);
        user4 = address(0x4);

        bank = new Bank();
        
        vm.deal(user1, 100 ether);
        vm.deal(user2, 100 ether);
        vm.deal(user3, 100 ether);
        vm.deal(user4, 100 ether);
    }

    // 添加 receive 函数以接收 ETH
    receive() external payable {}

    // Test Case 1: 检查存款前后余额更新
    function testDepositUpdatesBalance() public {
        console.log(unicode"=== Test Case 1: 检查存款前后余额更新 ===");

        vm.startPrank(user1);

        uint256 balanceBefore = bank.balances(user1);
        console.log(unicode"存款前余额:", balanceBefore);

        bank.deposit{value: 1 ether}();

        uint256 balanceAfter = bank.balances(user1);
        console.log(unicode"存款后余额:", balanceAfter);

        assertEq(balanceAfter, balanceBefore + 1 ether);

        vm.stopPrank();
    }

    // Test Case 2.1: 1个用户
    function testTop3With1User() public {
        console.log(unicode"=== Test Case 2.1: 1个用户 ===");

        vm.prank(user1);
        bank.deposit{value: 1 ether}();

        assertEq(bank.top3(0), user1);
        assertEq(bank.top3(1), address(0));
        assertEq(bank.top3(2), address(0));
    }

    // Test Case 2.2: 2个用户
    function testTop3With2Users() public {
        console.log(unicode"=== Test Case 2.2: 2个用户 ===");

        vm.prank(user1);
        bank.deposit{value: 2 ether}();

        vm.prank(user2);
        bank.deposit{value: 1 ether}();

        assertEq(bank.top3(0), user1);
        assertEq(bank.top3(1), user2);
        assertEq(bank.top3(2), address(0));
    }

    // Test Case 2.3: 3个用户
    function testTop3With3Users() public {
        console.log(unicode"=== Test Case 2.3: 3个用户 ===");

        vm.prank(user1);
        bank.deposit{value: 3 ether}();

        vm.prank(user2);
        bank.deposit{value: 2 ether}();

        vm.prank(user3);
        bank.deposit{value: 1 ether}();

        assertEq(bank.top3(0), user1);
        assertEq(bank.top3(1), user2);
        assertEq(bank.top3(2), user3);
    }

    // Test Case 2.4: 4个用户
    function testTop3With4Users() public {
        console.log(unicode"=== Test Case 2.4: 4个用户 ===");

        vm.prank(user1);
        bank.deposit{value: 4 ether}();

        vm.prank(user2);
        bank.deposit{value: 3 ether}();

        vm.prank(user3);
        bank.deposit{value: 2 ether}();

        vm.prank(user4);
        bank.deposit{value: 1 ether}();

        assertEq(bank.top3(0), user1);
        assertEq(bank.top3(1), user2);
        assertEq(bank.top3(2), user3);

        assertTrue(bank.top3(0) != user4 && bank.top3(1) != user4 && bank.top3(2) != user4);
    }

    // Test Case 2.5: 同一用户多次存款
    function testTop3WithSameUserMultipleDeposits() public {
        console.log(unicode"=== Test Case 2.5: 同一用户多次存款 ===");

        vm.prank(user1);
        bank.deposit{value: 1 ether}();

        vm.prank(user2);
        bank.deposit{value: 3 ether}();

        vm.prank(user3);
        bank.deposit{value: 2 ether}();

        vm.prank(user1);
        bank.deposit{value: 3 ether}();

        assertEq(bank.top3(0), user1);
        assertEq(bank.balances(user1), 4 ether);
    }

    // Test Case 3.1: 管理员可以取款
    function testOwnerCanWithdraw() public {
        console.log(unicode"=== Test Case 3.1: 管理员可以取款 ===");

        vm.prank(user1);
        bank.deposit{value: 5 ether}();

        uint256 contractBalanceBefore = address(bank).balance;
        uint256 ownerBalanceBefore = address(this).balance;

        console.log(unicode"提款前合约余额:", contractBalanceBefore);
        console.log(unicode"提款前管理员余额:", ownerBalanceBefore);

        bank.withdraw();

        uint256 contractBalanceAfter = address(bank).balance;
        uint256 ownerBalanceAfter = address(this).balance;

        console.log(unicode"提款后合约余额:", contractBalanceAfter);
        console.log(unicode"提款后管理员余额:", ownerBalanceAfter);

        assertEq(contractBalanceAfter, 0, "Contract balance should be 0");
        assertEq(ownerBalanceAfter, ownerBalanceBefore + 5 ether, "Owner should receive 5 ether");
    }

    // Test Case 3.2: 非管理员不能取款
    function testNonOwnerCannotWithdraw() public {
        console.log(unicode"=== Test Case 3.2: 非管理员不能取款 ===");

        vm.prank(user1);
        bank.deposit{value: 5 ether}();

        vm.prank(user1);
        vm.expectRevert("Only owner");
        bank.withdraw();

        console.log(unicode"✅ 非管理员取款被正确拒绝");
    }
}