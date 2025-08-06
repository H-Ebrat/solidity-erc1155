// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {ERC1155} from "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";


contract MultiTokenMarketplace is ERC1155, Ownable {
    uint256 tokenCounter = 0;

    


    // Event to log token creation
    event TokenListed(uint256 indexed tokenId, address indexed seller, uint256 quantity, uint256 price);
    event TokenSold(uint256 indexed tokenId, address indexed seller, address indexed buyer, uint256 quantity, uint256 price);

    //Mapping to track token prices
    mapping(uint256 => mapping(address => uint256)) public tokenPrices;
    mapping(uint256 => mapping(address => uint256)) public tokenQuantities; 

   constructor(string memory uri) ERC1155(uri) Ownable() {
    tokenCounter = 0;
    }


    function mint(address to, uint256 id, uint256 amount, bytes memory data) external onlyOwner {
        _mint(to, id, amount, data);
    }


    function listForSale(uint256 tokenId, uint256 quantity, uint256 price) external {
        // Logic to list the token for sale
        require(quantity > 0, "Quantity must be greater than zero");
        require(price > 0, "Price must be greater than zero");
        require(balanceOf(msg.sender, tokenId) >= quantity, "Insufficient token balance");

        // Set the price for the token
        tokenPrices[tokenId][msg.sender] = price;
        tokenQuantities[tokenId][msg.sender] = quantity;
        emit TokenListed(tokenId , msg.sender , quantity, price);

    }



    function buyToken(uint256 tokenId, address seller, uint256 quantity) external payable {
        // Logic to buy a token
        require(tokenQuantities[tokenId][seller] >= quantity, "Insufficient token balance");
        // require(TokenListed[tokenId][msg.sender] > 0, "Token not listed for sale");
        require(tokenPrices[tokenId][seller] > 0, "Token not listed for sale");
        require(msg.value >= tokenPrices[tokenId][seller ] * quantity, "Insufficient payment");
        require(quantity > 0, "Quantity must be greater than zero");

        //don't know how to do the transfer of tokens here

        emit TokenSold(tokenId, seller, msg.sender, quantity, tokenPrices[tokenId][seller] * quantity);
    }
}