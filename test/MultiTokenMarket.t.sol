// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {Test, console} from "forge-std/Test.sol";
import {MultiTokenMarketplace} from "src/MultiTokenMarket.sol";

contract MultiTokenMarketplaceTest is Test {
    MultiTokenMarketplace public marketplace;
    
    address public owner = address(1);
    address public seller = address(2);
    address public buyer = address(3);
    
    uint256 public constant TOKEN_ID = 1;
    uint256 public constant MINT_AMOUNT = 100;
    uint256 public constant LIST_QUANTITY = 10;
    uint256 public constant LIST_PRICE = 1 ether;
    
    function setUp() public {
        // Deploy the marketplace contract
        vm.prank(owner);
        marketplace = new MultiTokenMarketplace("https://example.com/metadata/");
        
        // Give seller some tokens to sell
        vm.prank(owner);
        marketplace.mint(seller, TOKEN_ID, MINT_AMOUNT, "");
        
        // Give buyer some ETH to buy with
        vm.deal(buyer, 10 ether);
    }
    
    // Test 1: Basic listing functionality
    function testListTokenForSale() public {
        vm.prank(seller);
        marketplace.listForSale(TOKEN_ID, LIST_QUANTITY, LIST_PRICE);
        
        // Check that price was stored
        uint256 storedPrice = marketplace.tokenPrices(TOKEN_ID, seller);
        assertEq(storedPrice, LIST_PRICE, "Price should be stored correctly");
        
        // Check that quantity was stored
        uint256 storedQuantity = marketplace.tokenQuantities(TOKEN_ID, seller);
        assertEq(storedQuantity, LIST_QUANTITY, "Quantity should be stored correctly");
    }
    
    // Test 2: Should revert if trying to list more tokens than owned
    function testCannotListMoreThanOwned() public {
        vm.prank(seller);
        vm.expectRevert("Insufficient token balance");
        marketplace.listForSale(TOKEN_ID, MINT_AMOUNT + 1, LIST_PRICE);
    }
    
    // Test 3: Should revert if price is zero
    function testCannotListWithZeroPrice() public {
        vm.prank(seller);
        vm.expectRevert("Price must be greater than zero");
        marketplace.listForSale(TOKEN_ID, LIST_QUANTITY, 0);
    }
    
    // Test 4: Should revert if quantity is zero
    function testCannotListWithZeroQuantity() public {
        vm.prank(seller);
        vm.expectRevert("Quantity must be greater than zero");
        marketplace.listForSale(TOKEN_ID, 0, LIST_PRICE);
    }



    function testBuyToken() public {
        vm.prank(seller);
        marketplace.listForSale(TOKEN_ID, LIST_QUANTITY, LIST_PRICE);
        
        // Check that price was stored
        uint256 storedPrice = marketplace.tokenPrices(TOKEN_ID, seller);
        assertEq(storedPrice, LIST_PRICE, "Price should be stored correctly");
        
        // Check that quantity was stored
        uint256 storedQuantity = marketplace.tokenQuantities(TOKEN_ID, seller);
        assertEq(storedQuantity, LIST_QUANTITY, "Quantity should be stored correctly");


        // Buyer attempts to buy the token
        vm.prank(buyer);
        // marketplace.buyToken(value, LIST_PRICE * LIST_QUANTITY, TOKEN_ID, LIST_QUANTITY);
        marketplace.buyToken{value: LIST_PRICE * LIST_QUANTITY}(TOKEN_ID, seller, LIST_QUANTITY);
        // Check that the buyer's balance of the token increased
        uint256 buyerBalance = marketplace.balanceOf(buyer, TOKEN_ID);
        assertEq(buyerBalance, LIST_QUANTITY, "Buyer should have received the correct quantity of tokens"); 


    }
}