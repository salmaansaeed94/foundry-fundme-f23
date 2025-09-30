// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {FundMe} from "../src/FundMe.sol";
import {Script} from "forge-std/Script.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is Script {
    function run() external returns (FundMe) {
       //Before starting broadcast, we want to get the price feed address -> not a real Tx
        HelperConfig helperConfig = new HelperConfig();
      address ethUsdPriceFeed = helperConfig.activeNetworkConfig();
       
       // After starting broadcast, all the tx we send will be a real tx
       // we need to sign the tx we send
       // we need a private key
       // we can get a private key from an env variable
        vm.startBroadcast();
        FundMe fundMe =new FundMe(ethUsdPriceFeed);
        vm.stopBroadcast();
        return fundMe;
    }
}


