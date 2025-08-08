// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {ERC1155} from "lib/openzeppelin-contracts/contracts/token/ERC1155/ERC1155.sol";
// import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";



contract SimpleERC1155 is ERC1155 {
    uint256 public constant Gold_ID = 0;
    uint256 public constant Silver_ID = 1;
    uint256 public constant Bronze_ID = 2;


event TokenMinted(address indexed to, uint256 indexed id, uint256 amount, bytes data);


    constructor(string memory uri) ERC1155(uri) {
        _mint(msg.sender, Gold_ID, 1000, "");
        _mint(msg.sender, Silver_ID, 1000, "");
        _mint(msg.sender, Bronze_ID, 1000, "");
    } 



    function mintToken(address to, uint256 id, uint256 amount, bytes memory data) public {
        require(id == Gold_ID || id == Silver_ID || id == Bronze_ID, "Invalid token ID");
        _mint(to, id, amount, data);
        emit TokenMinted(to, id, amount, data);

    } 




     
}


