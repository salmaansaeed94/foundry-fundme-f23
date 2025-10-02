// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

//Fund
//Withdraw
import {Script, console} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {DevOpsTools} from "../lib/foundry-devops/src/DevOpsTools.sol";
contract FundFundMe is Script{
    uint256 constant SEND_VALUE = 0.1 ether;
    function fundFundMe(address mostRecentlyDeployedFundMe) public {
       
        FundMe(payable(mostRecentlyDeployedFundMe)).fund{value:SEND_VALUE}();
        
        console.log("Funded FundMe with $ ",SEND_VALUE);
    }
    function run () external {
       address mostRecentlyDeployedFundMe = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        vm.startBroadcast();
         FundFundMe(mostRecentlyDeployedFundMe);
         vm.stopBroadcast();
    }
}
    contract WithdrawFundMe is Script{
       
        function withdraw(address mostRecentlyDeployedFundMe) public {
             vm.startBroadcast();
            FundMe(payable(mostRecentlyDeployedFundMe)).withdraw();
            vm.stopBroadcast();
        //     
        //     FundMe(fundMe).withdraw();
        //     
        }
        function run () external {
           address mostRecentlyDeployedFundMe = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
            vm.startBroadcast();
             withdraw(mostRecentlyDeployedFundMe);
             vm.stopBroadcast();
        }
    }