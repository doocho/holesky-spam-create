// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {MinimalImpl} from "../contracts/MinimalImpl.sol";
import {CloneFactory} from "../contracts/CloneFactory.sol";

contract DeployFactoryScript is Script {
    function run() external returns (address impl, address factory) {
        vm.startBroadcast();

        MinimalImpl implementation = new MinimalImpl();
        CloneFactory f = new CloneFactory(address(implementation));

        vm.stopBroadcast();

        impl = address(implementation);
        factory = address(f);

        console2.log("MinimalImpl:", impl);
        console2.log("CloneFactory:", factory);
    }
}


