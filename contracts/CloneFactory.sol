// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Clones} from "@openzeppelin/contracts/proxy/Clones.sol";

contract CloneFactory {
    using Clones for address;

    address public immutable implementation;

    event ProxyDeployed(address proxy, bytes32 salt);

    constructor(address _implementation) {
        implementation = _implementation;
    }

    function deployDeterministic(bytes32 salt) external returns (address proxy) {
        proxy = implementation.cloneDeterministic(salt);
        emit ProxyDeployed(proxy, salt);
    }

    function deployBatch(bytes32[] calldata salts) external returns (address[] memory proxies) {
        uint256 n = salts.length;
        proxies = new address[](n);
        for (uint256 i; i < n; ) {
            address p = implementation.cloneDeterministic(salts[i]);
            proxies[i] = p;
            emit ProxyDeployed(p, salts[i]);
            unchecked { ++i; }
        }
    }

    function predict(bytes32 salt) external view returns (address) {
        return implementation.predictDeterministicAddress(salt, address(this));
    }

    function exists(bytes32 salt) external view returns (bool) {
        address predicted = implementation.predictDeterministicAddress(salt, address(this));
        return predicted.code.length != 0;
    }
}


