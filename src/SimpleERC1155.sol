// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {Ownable} from "lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import {ERC1155} from "lib/openzeppelin-contracts/contracts/token/ERC1155/ERC1155.sol";
// import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";



contract SimpleERC1155 is ERC1155, Ownable {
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


    function batchMintToken(address to, 
    uint256[] memory ids,
    uint256[] memory amounts, 
    bytes memory data) public onlyOwner{

        require(to != address(0), "ERC1155: mint to the zero address");
        require(ids.length > 0, "ERC1155: no token IDs provided");
        require(amounts.length > 0, "ERC1155: no amounts provided");
        require(ids.length == amounts.length, "IDs and amounts length mismatch");
        for (uint256 i= 0; i < ids.length; i++) {
            require(ids[i] == Gold_ID || ids[i] == Silver_ID || ids[i] == Bronze_ID, "Invalid token ID");
        }
        _mintBatch(to, ids, amounts, data);
        for (uint256 i = 0; i < ids.length; i++) {
            emit TokenMinted(to, ids[i], amounts[i], data);

        }
    }



    function batchBurnToken(
        address account,
        uint256[] memory ids,
        uint256[] memory amounts
    ) public onlyOwner {
        require(account != address(0),"ERC1155: burn from the zero address");
        require(ids.length > 0, "ERC1155: no token IDs provided");
        require(amounts.length > 0, "ERC1155: no amounts provided");
        require(ids.length == amounts.length, "IDs and amounts length mismatch");

        for(uint256 i = 0; i < ids.length; i++) {
            require(ids[i] == Gold_ID || ids[i] == Silver_ID || ids[i] == Bronze_ID, "Invalid token ID");
        }
        _burnBatch(account, ids, amounts);
    }

}





     



