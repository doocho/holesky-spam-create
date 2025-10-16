// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {CloneFactory} from "../contracts/CloneFactory.sol";
import {MinimalImpl} from "../contracts/MinimalImpl.sol";

contract SpamCreate2 is Script {
    // Helper overload: deploys its own implementation and factory, then batches
    function run(uint256 start, uint256 count, uint256 batch) external {
        vm.startBroadcast();

        MinimalImpl implementation = new MinimalImpl();
        CloneFactory f = new CloneFactory(address(implementation));

        _batch(f, start, count, batch);

        vm.stopBroadcast();
    }

    function run(address factory, uint256 start, uint256 count, uint256 batch) external {
        vm.startBroadcast();
        CloneFactory f = CloneFactory(factory);
        _batch(f, start, count, batch);
        vm.stopBroadcast();
    }

    function _batch(CloneFactory f, uint256 start, uint256 count, uint256 batch) internal {
        bytes32[] memory salts = new bytes32[](batch);
        uint256 end = start + count;
        uint256 k = 0;
        uint256 emitted = 0;

        for (uint256 i = start; i < end; ) {
            bytes32 salt = bytes32(i);
            // Skip if already deployed (safe to resume after partial runs)
            if (f.exists(salt)) {
                unchecked { ++i; }
                continue;
            }

            salts[k] = salt;
            unchecked {
                ++i;
                ++k;
            }
            if (k == batch) {
                // Copy only the filled portion to avoid zeroed entries
                bytes32[] memory chunk = new bytes32[](k);
                for (uint256 j; j < k; ) {
                    chunk[j] = salts[j];
                    unchecked { ++j; }
                }
                f.deployBatch(chunk);
                emitted += k;
                console2.log("Batch deployed, total:", emitted);
                k = 0;
            }
        }

        if (k != 0) {
            bytes32[] memory tail = new bytes32[](k);
            for (uint256 j; j < k; ) {
                tail[j] = salts[j];
                unchecked { ++j; }
            }
            f.deployBatch(tail);
            emitted += k;
            console2.log("Final batch deployed, total:", emitted);
        }
    }
}


