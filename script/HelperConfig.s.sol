// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

// 1. Deploy Mocks on a local chain
// 2. Keep track of contract address across different chains
// 3. Simplify the contract deployment process
import { Script } from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

contract HelperConfig is Script {
// If we are on a local chain, we deploy mocks
// Otherwise, we grab the existing address from the network
NetworkConfig public activeNetworkConfig;
struct NetworkConfig {
  address priceFeed; //Eth/USD price feed address
}

uint8 public constant DECIMALS = 8;
int256 public constant INITIAL_PRICE = 2000e8; //2000.00000000

constructor() {
    if (block.chainid == 11155111) {
      activeNetworkConfig = getSepoliaEthConfig();
    } else if (block.chainid == 1) {
      activeNetworkConfig = getMainNetEthConfig();
    }
    
    else {
      activeNetworkConfig = getOrCreateAnvilEthConfig();
    }
  }

function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
    // Sepolia ETH / USD Address
    // https://docs.chain.link/data-feeds/price-feeds/addresses
    //return 0x694AA1769357215DE4FAC081bf1f309aDC325306;
    NetworkConfig memory sepoliaconfig = NetworkConfig({
      priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306
    });
    return sepoliaconfig;
  }

function getMainNetEthConfig() public pure returns (NetworkConfig memory) {
    // Mainnet ETH / USD Address
    // https://docs.chain.link/data-feeds/price-feeds/addresses
    //return 0x694AA1769357215DE4FAC081bf1f309aDC325306;
    NetworkConfig memory mainnetConfig = NetworkConfig({
      priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306
    });
    return mainnetConfig;
  }

  function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory) {
    if(activeNetworkConfig.priceFeed != address(0)) {
      return activeNetworkConfig;
    }
    // Anvil ETH / USD Address
    // https://docs.chain.link/data-feeds/price-feeds/addresses
    //return 0x694AA1769357215DE4FAC081bf1f309aDC325306;
    // Deploying mock price feed
    // Returning the mock address
    vm.startBroadcast();

MockV3Aggregator mockPriceFeed = new MockV3Aggregator(DECIMALS, INITIAL_PRICE);
    vm.stopBroadcast();

    NetworkConfig memory anvilConfig = NetworkConfig({
      priceFeed: address(mockPriceFeed)
    });
    return anvilConfig;
  }



}