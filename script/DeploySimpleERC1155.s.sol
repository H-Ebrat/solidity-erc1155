// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {Script} from "forge-std/Script.sol";
import {SimpleERC1155} from "../src/SimpleERC1155.sol";



contract DeploySimpleERC1155 is Script{
    function run() external returns (SimpleERC1155) {


        string memory baseUri = "https://example.com/metadata";
        vm.startBroadcast();
        SimpleERC1155 simpleERC1155 = new SimpleERC1155();
        simpleERC1155.initialize(baseUri);
        vm.stopBroadcast();

        return simpleERC1155;
    }
}

// // Example deployment command:
// forge script script/DeploySimpleERC1155.s.sol:DeploySImpleERC1155 \
//   --rpc-url http://localhost:8545 \
//   --private-key $PRIVATE_KEY \
//   --broadcast \
//   --verify

