//SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/mockV3Aggregator.sol";

contract HelperConfig is Script {
    uint8 constant DECIMALS = 8;
    int256 constant DEFAULT_PRICE = 10000e8;
    struct NetworkConfig {
        address priceFeed;
    }
    NetworkConfig public nc;

    constructor() {
        if (block.chainid == 11155111) nc = getSepoliaConfig();
        else if (block.chainid == 1) nc = getMainnetETHConfig();
        else nc = getOrCreateAnvilETHConfig();
    }

    function getSepoliaConfig() public pure returns (NetworkConfig memory) {
        return
            NetworkConfig({
                priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306
            });
    }

    function getOrCreateAnvilETHConfig() public returns (NetworkConfig memory) {
        if (nc.priceFeed != address(0)) return nc;
        vm.startBroadcast();
        MockV3Aggregator ma = new MockV3Aggregator(DECIMALS, DEFAULT_PRICE);
        vm.stopBroadcast();
        return NetworkConfig({priceFeed: address(ma)});
    }

    function getMainnetETHConfig() public pure returns (NetworkConfig memory) {
        return
            NetworkConfig({
                priceFeed: 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419
            });
    }
}
