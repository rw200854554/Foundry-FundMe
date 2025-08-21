//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fm;
    address USER = makeAddr("tester");
    uint256 constant AMOUNT = 1 ether;
    uint256 constant STARTING_BALANCE = 10000 ether;
    uint256 constant GAS_PRICE = 1;

    //Setup will be run before every test
    function setUp() external {
        DeployFundMe dfm = new DeployFundMe();
        fm = dfm.run();
        vm.deal(USER, STARTING_BALANCE);
        //fm = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
    }

    function testDemo() public view {
        assertEq(fm.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMsgSender() public view {
        assertEq(fm.i_owner(), msg.sender);
    }

    function testGetVersion() public view {
        uint256 version = fm.getVersion();
        uint256 ans;
        if (block.chainid == 11155111) ans = 4;
        else if (block.chainid == 1) ans = 6;
        else ans = 4;
        //console.log(version);
        assertEq(version, ans);
    }

    function testInsufficientFundMe() public {
        vm.expectRevert();
        fm.fund{value: 1e10}();
    }

    function testFunderDataStruct() public userFunded {
        assertEq(fm.getAddress2Amount(USER), AMOUNT);
    }

    function testFundersArray() public userFunded {
        assertEq(fm.getfunder(0), USER);
    }

    function testOnlyOwnerCanWithdraw() public userFunded {
        //send fund from user

        //user tries to withdraw fund, expect revert because is not owner
        vm.expectRevert();
        vm.prank(USER);
        fm.withdraw();
    }

    function testWithdrawWithSingleFunder() public userFunded {
        //initialize
        uint256 initialBalanceOfOwner = fm.getOwner().balance;
        uint256 initFundMeBalance = address(fm).balance;
        //test
        uint256 startGas = gasleft();
        vm.txGasPrice(GAS_PRICE);
        vm.prank(fm.getOwner());
        fm.withdraw();
        uint256 finalGas = gasleft();
        uint256 gasSpent = (startGas - finalGas) * tx.gasprice;
        console.log(gasSpent);

        uint256 finalBalnceOfOwner = fm.getOwner().balance;
        uint256 finalFundMeBalance = address(fm).balance;
        uint256 amount = finalBalnceOfOwner - initialBalanceOfOwner;
        assertEq(amount, AMOUNT);
        assertEq(finalFundMeBalance, 0);
        assertEq(
            initFundMeBalance + initialBalanceOfOwner,
            finalFundMeBalance + finalBalnceOfOwner
        );
    }

    function testWithdrawWithMultipleFunder() public userFunded {
        uint8 numFunder = 10;
        uint startId = 1;
        for (uint256 i = startId; i < numFunder; i++) {
            hoax(address(uint160(i)), STARTING_BALANCE);
            fm.fund{value: AMOUNT}();
        }
        uint256 initialBalanceOfOwner = fm.getOwner().balance;
        uint256 initFundMeBalance = address(fm).balance;
        vm.prank(fm.getOwner());
        fm.withdraw();
        uint256 finalBalnceOfOwner = fm.getOwner().balance;
        uint256 finalFundMeBalance = address(fm).balance;
        uint256 amount = finalBalnceOfOwner - initialBalanceOfOwner;
        assertEq(amount, AMOUNT * numFunder);
        assertEq(finalFundMeBalance, 0);
        assertEq(
            initFundMeBalance + initialBalanceOfOwner,
            finalFundMeBalance + finalBalnceOfOwner
        );
    }

    function testWithdrawWithMultipleFunderCheaper() public userFunded {
        uint8 numFunder = 10;
        uint startId = 1;
        for (uint256 i = startId; i < numFunder; i++) {
            hoax(address(uint160(i)), STARTING_BALANCE);
            fm.fund{value: AMOUNT}();
        }
        uint256 initialBalanceOfOwner = fm.getOwner().balance;
        uint256 initFundMeBalance = address(fm).balance;
        vm.prank(fm.getOwner());
        fm.cheaperWithdraw();
        uint256 finalBalnceOfOwner = fm.getOwner().balance;
        uint256 finalFundMeBalance = address(fm).balance;
        uint256 amount = finalBalnceOfOwner - initialBalanceOfOwner;
        assertEq(amount, AMOUNT * numFunder);
        assertEq(finalFundMeBalance, 0);
        assertEq(
            initFundMeBalance + initialBalanceOfOwner,
            finalFundMeBalance + finalBalnceOfOwner
        );
    }

    modifier userFunded() {
        vm.prank(USER);
        fm.fund{value: AMOUNT}();
        _;
    }
}
