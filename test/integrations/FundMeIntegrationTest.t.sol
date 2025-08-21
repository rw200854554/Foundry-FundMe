//SPDX-License-Identifier:MIT
pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe, WithdrawFundMe} from "../../script/Interactions.s.sol";

contract FundMeIntegrationTest is Test {
    FundMe fm;
    address USER = makeAddr("tester");
    uint256 constant AMOUNT = 1 ether;
    uint256 constant STARTING_BALANCE = 10000 ether;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        DeployFundMe dfm = new DeployFundMe();
        fm = dfm.run();
        vm.deal(USER, STARTING_BALANCE);
    }

    function testUserCanFund() public {
        FundFundMe ffm = new FundFundMe();
        ffm.fundFundMe(address(fm));

        WithdrawFundMe wfm = new WithdrawFundMe();

        wfm.withdrawFundMe(address(fm));
        assertEq(address(fm).balance, 0);
    }

    // function testUserCanWithdraw() public {

    //     assertEq(fm.getfunder(0), USER);
    // }
}
