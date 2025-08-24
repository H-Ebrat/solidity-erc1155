// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {Script} from "forge-std/Script.sol";
import {SimpleERC1155} from "../src/SimpleERC1155.sol";



contract DeploySImpleERC1155 is Script{
    function run() external returns (SimpleERC1155) {


        string memory baseUri = "https://example.com/metadata";
        vm.startBroadcast();
        SimpleERC1155 simpleERC1155 = new SimpleERC1155(baseUri);
        vm.stopBroadcast();

        return simpleERC1155;
    }
}

//0xE005FDA6E7abCD6EEaE24029055F74aD08Ecc6EA address
// 78c109b096dc85ffb898b3862dff35dd0b4a346f8b3d28f558f9d99e23a4c5bb


/*
forge script scripts/DeploySimpleERC1155.s.sol:DeploySimpleERC1155 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key 78c109b096dc85ffb898b3862dff35dd0b4a346f8b3d28f558f9d99e23a4c5bb \  # Type directly
  --broadcast
*/

