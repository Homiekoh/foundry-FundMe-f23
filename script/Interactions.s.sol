//fund script
//withdraw script

//SPDX-License-Identifier;
pragma solidity ^0.8.18;


//This is our intergration script. Its purpose is to intergrate multiple parts of our code for testing.

import {Script, console} from "forge-std/Script.sol";
import {FundMe} from "../src/Fundme.sol";
import {DevOpsTools} from "../lib/foundry-devops/src/DevOpsTools.sol";

contract FundFundMe is Script {
    uint256 constant SEND_VALUE = 0.01 ether;

    function fundFundMe(address mostRecentlyDeployed) public {
        vm.startBroadcast();
        FundMe(payable(mostRecentlyDeployed)).fund{value: SEND_VALUE}(); //type casting the latest address into a fundMe type
        vm.stopBroadcast();
        console.log("Funded fundMe with $$", SEND_VALUE);
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("fundMe", block.chainid);
        //the above returns the most recent contract address in broadcast
        fundFundMe(mostRecentlyDeployed);
    }
}

contract WithdrawFundMe is Script {

    function withdrawFundMe(address mostRecentlyDeployed) public {
        vm.startBroadcast();
        FundMe(payable(mostRecentlyDeployed)).withdraw(); //type casting the latest address into a fundMe type
        vm.stopBroadcast();
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("fundMe", block.chainid);
        //the above returns the most recent contract address in broadcast
        withdrawFundMe(mostRecentlyDeployed);
    }
}
