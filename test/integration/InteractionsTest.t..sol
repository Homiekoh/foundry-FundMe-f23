//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/Fundme.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe, WithdrawFundMe} from "../../script/Interactions.s.sol";

/*the purpose of this code is to prove that the individual "units" of your project 
(the Contract, the Deployment Script, and the Interaction Script) all work together as a complete system.
This is the testing of our integration script*/

contract InteractionsTest is Test {

    FundMe fundMe;
    address USER = makeAddr("user"); //make an address with the label "user"
    uint256 constant SEND_VALUE = 0.1 ether; //100000000000000000
    uint256 STARTING_BALANCE = 10 ether;
    uint256 GAS_PRICE = 1;


    function setUp() public {

        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run(); //the foundry player (defualt) is now the deployer "msg.sender"
        vm.deal(USER, STARTING_BALANCE);
    }

    function testUserCanFundInteractions() public {
        FundFundMe fundFundMe = new FundFundMe();
        fundFundMe.fundFundMe(address(fundMe));

        WithdrawFundMe withdrawFundMe = new WithdrawFundMe();
        withdrawFundMe.withdrawFundMe(address(fundMe));

        assertEq(address(fundMe).balance, 0);

    }

}