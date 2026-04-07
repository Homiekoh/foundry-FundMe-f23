//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/Fundme.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    address USER = makeAddr("user"); //make an address with the label "user"
    uint256 constant SEND_VALUE = 0.1 ether; //100000000000000000
    uint256 STARTING_BALANCE = 10 ether;
    uint256 GAS_PRICE = 1;


    function setUp() public {
        //fundMe = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run(); //the foundry player (defualt) is now the deployer "msg.sender"
        vm.deal(msg.sender, 10 ether);
        vm.deal(USER, STARTING_BALANCE);
        console.log("USER balance:", USER.balance);
    }

    function testMinimumDollarIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testIfIOwner() public view {
        console.log(msg.sender);
        console.log("FundMe OWNER:", fundMe.getOwner());
        console.log("ADDRESS THIS:", address(this));
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersionIsAccurate() public view {
        assertEq(fundMe.getVersion(), 4);
    }

    //checks balance- assuming the only fund received is 6 only.
    function testFund() public payable {
        uint256 startingBalance = address(fundMe).balance;
        fundMe.fund{value: SEND_VALUE}();
        uint256 endingBalance = address(fundMe).balance;
        assertEq(startingBalance + SEND_VALUE, endingBalance);
        console.log("FundMe Balance:", address(fundMe).balance);
    }

    //checks if insuffincient funding fails
    function testFundFailsWithoutEnoughETH() public {
        vm.expectRevert(); //tells foundry to expect this below command to fail, test passes if it fails.
        fundMe.fund();
    }

    function testFundUpdatesFundedDataStructure() public {
        vm.prank(USER); // let the next tx call be send by USER
        fundMe.fund{value: SEND_VALUE}();
        uint256 amount = fundMe.getAddressToAmountFunded(USER);
        assertEq(amount, SEND_VALUE);
    }

    function testAddFunderToArrayOfFunders() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        address funder = fundMe.getFunders(0);
        console.log("Funder:", funder, "\nUSER:", USER);
        assertEq(funder, USER);

    }

    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        _;

    } 

    function testWithdrawFailsIfNotUser() public funded {
        vm.prank(address(this));
        vm.expectRevert();
        fundMe.withdraw();
    }

    //my withdraw by owner
    function testWithdrawIfUser() public funded {
        vm.prank(msg.sender);
        fundMe.withdraw();
    }

    function testWithdrawWithSingleFunder() public funded {
        //arrange
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        //Act
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        //assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(startingOwnerBalance + startingFundMeBalance, endingOwnerBalance);

    }

    function testWithdrawFromMultipleFunders() public {
        //arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;
        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            hoax(address(i), STARTING_BALANCE); //hoax creates (prank) and funds an address at the same time.
            fundMe.fund{value: SEND_VALUE}(); 
        }
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        //act
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        //assert
        assertEq(address(fundMe).balance, 0);
        assertEq(startingOwnerBalance + startingFundMeBalance, fundMe.getOwner().balance);

    }

    function testWithdrawFromMultipleFundersCheaper() public {
        //arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;
        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            hoax(address(i), STARTING_BALANCE); //hoax creates (prank) and funds an address at the same time.
            fundMe.fund{value: SEND_VALUE}(); 
        }
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        //act
        vm.prank(fundMe.getOwner());
        fundMe.cheaperWithdraw();

        //assert
        assertEq(address(fundMe).balance, 0);
        assertEq(startingOwnerBalance + startingFundMeBalance, fundMe.getOwner().balance);
    }
}

/* Types of test
   1. Unit - testing a specific part of our code
   2. intergrated- testing how our code work with other parts of our code
   3. forked- testing our code on a simulated real environment 
   4. Staging - testing our code in  real environment that is not a prod*/
