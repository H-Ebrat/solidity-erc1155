// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {ERC1155} from "lib/openzeppelin-contracts/contracts/token/ERC1155/ERC1155.sol";
import {SimpleERC1155} from "../src/SimpleERC1155.sol";
import {Test, console2} from "forge-std/Test.sol";
// Add this import:
import {ERC1155Holder} from "lib/openzeppelin-contracts/contracts/token/ERC1155/utils/ERC1155Holder.sol";

contract SimpleERC1155Test is Test, ERC1155Holder {
    SimpleERC1155 public Token;

    function setUp() public {
        Token = new SimpleERC1155();
        Token.initialize("");
        // Mint initial tokens

        // Token.mintToken(address(this), Token.Gold_ID(), 1000, "");
        // Token.mintToken(address(this), Token.Silver_ID(), 1000, "");
        // Token.mintToken(address(this), Token.Bronze_ID(), 1000, "");

        // constructor already mints initial tokens ^^^^^
    }



    function testInitialize() public {
        assertEq(Token.owner(), address(this), "Owner should be deployer");
    }


    function testReinitialize () public {
        vm.expectRevert("Initializable: contract is already initialized");
        Token.initialize("");
    }

    /**  function initialize(string memory baseUri) public initializer {
        __ERC1155_init(baseUri);
        __Ownable_init(msg.sender);
        __Pausable_init();
        __UUPSUpgradeable_init();

        _mint(msg.sender, Gold_ID, 1000, "");
        _mint(msg.sender, Silver_ID, 1000, "");
        _mint(msg.sender, Bronze_ID, 1000, "");

        _baseUri = baseUri;

        // Initialize the deployer as the first authorized signer
        authorizedSigners[msg.sender] = true;
        signerCount = 1;
        emit SignerAdded(msg.sender);
    }
 */


    function testMintToken() public {
        //arrange
        address to = address(0x123);
        uint256 id = Token.Gold_ID();
        uint256 amount = 100;
        bytes memory data = "";

        // Act
        Token.mintToken(to, id, amount, data);

        // assert
        assertEq(Token.balanceOf(to, id), amount, "Token balance should match minted amount");
    }

    function testInitialBalances() public view {
        // arrange
        address owner = address(this);
        uint256 goldBalance = Token.balanceOf(owner, Token.Gold_ID());
        uint256 silverBalance = Token.balanceOf(owner, Token.Silver_ID());
        uint256 bronzeBalance = Token.balanceOf(owner, Token.Bronze_ID());

        //act
        assertEq(goldBalance, 1000, "Initial Gold balance should be 1000");
        assertEq(silverBalance, 1000, "Initial Silver balance should be 1000");
        assertEq(bronzeBalance, 1000, "Initial Bronze balance should be 1000");
    }

    function testCannotMintInvalidTokens() public {
        // arrange
        uint256 invalidId = 99;

        //act
        vm.expectRevert("Invalid token ID");
        Token.mintToken(msg.sender, invalidId, 100, "");
    }

    function testMintTOMultipeAddresses() public {
        //arrange
        address goldReceiver = address(0x111);
        address goldReceiver2 = address(0x222);

        // Act
        Token.mintToken(goldReceiver, Token.Gold_ID(), 100, "");
        Token.mintToken(goldReceiver2, Token.Gold_ID(), 200, "");

        // assert
        assertEq(Token.balanceOf(goldReceiver, Token.Gold_ID()), 100, "Gold balance for first receiver should be 100");
        assertEq(Token.balanceOf(goldReceiver2, Token.Gold_ID()), 200, "Gold balance for second receiver should be 200");
    }

    function testTransfercTokens() public {
        // arrange

        address from = address(this);
        uint256 id = Token.Gold_ID();
        uint256 amount = 100;
        bytes memory data = "";

        address to = address(0x456);

        // act mint tokens
        Token.mintToken(from, id, amount, data);
        // act transfer tokens
        Token.safeTransferFrom(from, to, id, amount, data);
        // assert balances
        assertEq(Token.balanceOf(from, id), 1100 - amount, "From address should have reduced balance");
        assertEq(Token.balanceOf(to, id), amount, "To address should have received tokens");
    }

    function testBatchTransfer() public {
        // arrange
        address from = address(this);
        address to = address(0x123);

        uint256[] memory ids = new uint256[](3);
        ids[0] = Token.Gold_ID();
        ids[1] = Token.Silver_ID();
        ids[2] = Token.Bronze_ID();

        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 100;
        amounts[1] = 200;
        amounts[2] = 300;

        bytes memory data = "";

        // act mint tokens
        Token.safeBatchTransferFrom(from, to, ids, amounts, data);

        //assert
        assertEq(
            Token.balanceOf(from, Token.Gold_ID()), 1000 - amounts[0], "From address should have reduced Gold balance"
        );
        assertEq(
            Token.balanceOf(from, Token.Silver_ID()),
            1000 - amounts[1],
            "From address should have reduced Silver balance"
        );
        assertEq(
            Token.balanceOf(from, Token.Bronze_ID()),
            1000 - amounts[2],
            "From address should have reduced Bronze balance"
        );
    }

    function testApprovalAndTransfer() public {
        //arrange
        address operator = address(0x789);
        address from = address(this);
        address to = address(0x456);
        bytes memory data = "";
        uint256 id = Token.Gold_ID();
        uint256 amount = 100;

        Token.setApprovalForAll(operator, true);
        vm.prank(operator);

        Token.safeTransferFrom(from, to, id, amount, data);

        // assert
        assertEq(Token.balanceOf(to, id), amount, "To address should have received tokens");
        assertEq(Token.balanceOf(from, id), 1000 - amount, "From address should have reduced balance");
        assertTrue(Token.isApprovedForAll(from, operator), "Operator should be approved for all");
    }

    function testBatchMintTokens() public {
        //arrange
        address owner = address(this);
        address to = address(0x123);
        uint256[] memory ids = new uint256[](3);
        ids[0] = Token.Gold_ID();
        ids[1] = Token.Silver_ID();
        ids[2] = Token.Bronze_ID();
        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 100;
        amounts[1] = 200;
        amounts[2] = 300;
        bytes memory data = "";

        // act
        vm.prank(owner);
        Token.batchMintToken(to, ids, amounts, data);

        // assert
        assertEq(Token.balanceOf(to, Token.Gold_ID()), 100, "To address should have Gold balance of 100");
        assertEq(Token.balanceOf(to, Token.Silver_ID()), 200, "To address should have Silver balance of 200");
        assertEq(Token.balanceOf(to, Token.Bronze_ID()), 300, "To address should have Bronze balance of 300");
    }

    function testBatchMintTokensToZeroAddress() public {
        //arrange
        address owner = address(this);
        address to = address(0);
        uint256[] memory ids = new uint256[](3);
        ids[0] = Token.Gold_ID();
        ids[1] = Token.Silver_ID();
        ids[2] = Token.Bronze_ID();
        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 100;
        amounts[1] = 200;
        amounts[2] = 300;
        bytes memory data = "";
        // act
        vm.expectRevert("ERC1155: mint to the zero address");
        vm.prank(owner);
        Token.batchMintToken(to, ids, amounts, data);
    }

    function testBatchMintTokensEmptyIds() public {
        //arrange
        address owner = address(this);
        address to = address(0x123);
        uint256[] memory ids = new uint256[](0); // Empty array
        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 100;
        amounts[1] = 200;
        amounts[2] = 300;
        bytes memory data = "";

        // act
        vm.expectRevert("ERC1155: no token IDs provided");
        vm.prank(owner);
        Token.batchMintToken(to, ids, amounts, data);
    }

    function testBatchBurnToken() public {
        //arrange
        address owner = address(this);
        address to = address(this);
        uint256[] memory ids = new uint256[](3);
        ids[0] = Token.Gold_ID();
        ids[1] = Token.Silver_ID();
        ids[2] = Token.Bronze_ID();

        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 100;
        amounts[1] = 200;
        amounts[2] = 300;
        bytes memory data = "";

        // act
        vm.prank(owner);
        Token.batchMintToken(to, ids, amounts, data);

        Token.batchBurnToken(owner, ids, amounts);

        // assert
        assertEq(Token.balanceOf(owner, Token.Gold_ID()), 1000, "Owner should have reduced Gold balance");
        assertEq(Token.balanceOf(owner, Token.Silver_ID()), 1000, "Owner should have reduced Silver balance");
        assertEq(Token.balanceOf(owner, Token.Bronze_ID()), 1000, "Owner should have reduced Bronze balance");
    }

    function testSetApprovalForAll() public {
        //arrange
        address operator = address(0x789);
        address owner = address(this);
        address to = address(0x456);
        bool approved = true;

        vm.prank(owner);
        Token.setApprovalForAll(operator, approved);

        // assert
        assertTrue(Token.isApprovedForAll(owner, operator), "Operator should be approved for all");

        vm.prank(operator);
        Token.safeTransferFrom(owner, to, Token.Gold_ID(), 100, "");

        assertEq(Token.balanceOf(to, Token.Gold_ID()), 100, "To address should have received tokens");
        assertEq(Token.balanceOf(owner, Token.Gold_ID()), 1000 - 100, "Owner should have reduced balance");
    }

    function testBatchBurnTokensToZeroAddress() public {
        //arrrange
        address from = address(0);
        uint256[] memory ids = new uint256[](3);
        ids[0] = Token.Gold_ID();
        ids[1] = Token.Silver_ID();
        ids[2] = Token.Bronze_ID();

        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 100;
        amounts[1] = 200;
        amounts[2] = 300;

        vm.expectRevert("ERC1155: burn from the zero address");
        Token.batchBurnToken(from, ids, amounts);
    }

    function testApprovedOperatorCanTTransferTokens() public {
        //arrange
        address to = address(0x456);
        address from = address(this);
        address operator = address(0x789);
        address owner = address(this);
        bool approved = true;

        vm.prank(owner);
        Token.setApprovalForAll(operator, approved);

        // assert
        assertTrue(Token.isApprovedForAll(owner, operator), "Operator should be approved for all");

        vm.prank(operator);
        Token.safeTransferFrom(from, to, Token.Gold_ID(), 100, "");

        // assert
        assertEq(Token.balanceOf(to, Token.Gold_ID()), 100, "To address should have received tokens");
        assertEq(Token.balanceOf(from, Token.Gold_ID()), 1000 - 100, "From address should have reduced balance");
    }

    function testCannotTransferTokensWhenPaused() public {
        //arrange
        address from = address(this);
        uint256 id = Token.Gold_ID();
        uint256 amount = 100;
        bytes memory data = "";
        address to = address(0x456);
        Token.mintToken(from, id, amount, data);
        // Pause the contract
        Token.pauseContract();

        vm.expectRevert("Pausable: paused");
        // act transfer tokens
        Token.safeTransferFrom(from, to, id, amount, data);
    }

    function testMintingTokensWhenPaused() public {
        //arrange
        uint256 id = Token.Gold_ID();
        uint256 amount = 100;
        bytes memory data = "";
        address to = address(0x456);

        // Pause the contract
        Token.pauseContract();
        vm.expectRevert("Pausable: paused");
        // Mint tokens
        Token.mintToken(to, id, amount, data);
        // Pause the contract;
    }

    function testRedeemWithValidSignature() public {
        //arrange
        address recipient = address(0x123);
        uint256 tokenId = Token.Gold_ID();
        uint256 amount = 100;
        uint256 expiryStamp = block.timestamp + 1 days;
        bytes memory data = "";

        uint256 privateKey = 12345;
        address signer = vm.addr(privateKey);

        // Create a voucher
        SimpleERC1155.Voucher memory voucher = SimpleERC1155.Voucher({
            recipient: recipient,
            tokenId: tokenId,
            amount: amount,
            expiryStamp: expiryStamp,
            data: data,
            signature: ""
        });

        // Sign the voucher
        bytes32 voucherHash =
            keccak256(abi.encode(voucher.recipient, voucher.tokenId, voucher.amount, voucher.expiryStamp, voucher.data));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(privateKey, voucherHash);
        voucher.signature = abi.encodePacked(r, s, v);

        // Add the signer to the contract
        Token.addSigner(signer);
        // act redeem the voucher
        vm.prank(recipient);
        Token.redeem(voucher);
        // assert
        assertEq(Token.balanceOf(recipient, tokenId), amount, "Recipient should have received tokens");
        assertTrue(Token.redeemedVouchers(voucherHash), "Voucher should be marked as redeemed");
    }

    function testRedeemWithInvalidSignature() public {
        address recipient = address(0x123);
        uint256 tokenId = Token.Gold_ID();
        uint256 amount = 100;
        uint256 expiryStamp = block.timestamp + 1 days;
        bytes memory data = "";
        uint256 invalidPrivateKey = 54321;

        // Create a voucher
        SimpleERC1155.Voucher memory voucher = SimpleERC1155.Voucher({
            recipient: recipient,
            tokenId: tokenId,
            amount: amount,
            expiryStamp: expiryStamp,
            data: data,
            signature: ""
        });

        // Sign the voucher
        bytes32 voucherHash =
            keccak256(abi.encode(voucher.recipient, voucher.tokenId, voucher.amount, voucher.expiryStamp, voucher.data));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(invalidPrivateKey, voucherHash);
        voucher.signature = abi.encodePacked(r, s, v);

        // Add the signer to the contract
        // act redeem the voucher
        vm.prank(recipient);
        vm.expectRevert("Unauthorized signer");

        Token.redeem(voucher);
    }

    function testRedeemWithUnauthorizedSigner() public {
        //arrange

        address recipient = address(0x123);
        uint256 tokenId = Token.Gold_ID();
        uint256 amount = 100;
        uint256 expiryStamp = block.timestamp + 1 days;
        bytes memory data = "";
        uint256 privateKey = 12345;
        // Create a voucher
        SimpleERC1155.Voucher memory voucher = SimpleERC1155.Voucher({
            recipient: recipient,
            tokenId: tokenId,
            amount: amount,
            expiryStamp: expiryStamp,
            data: data,
            signature: ""
        });
        // Sign the voucher
        bytes32 voucherHash =
            keccak256(abi.encode(voucher.recipient, voucher.tokenId, voucher.amount, voucher.expiryStamp, voucher.data));

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(privateKey, voucherHash);
        voucher.signature = abi.encodePacked(r, s, v);
        // Do NOT add the signer to the contract
        // act redeem the voucher
        vm.prank(recipient);
        vm.expectRevert("Unauthorized signer");
        Token.redeem(voucher);
    }

    function testRedeemExpiredVoucher() public {
        //arrange
        address recipient = address(0x123);
        uint256 tokenId = Token.Gold_ID();
        uint256 amount = 100;
        uint256 expiryStamp = block.timestamp + 1 days;
        bytes memory data = "";
        uint256 privateKey = 12345;
        // Create a voucher
        SimpleERC1155.Voucher memory voucher = SimpleERC1155.Voucher({
            recipient: recipient,
            tokenId: tokenId,
            amount: amount,
            expiryStamp: expiryStamp,
            data: data,
            signature: ""
        });
        // Sign the voucher
        bytes32 voucherHash =
            keccak256(abi.encode(voucher.recipient, voucher.tokenId, voucher.amount, voucher.expiryStamp, voucher.data));

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(privateKey, voucherHash);
        voucher.signature = abi.encodePacked(r, s, v);
        // Add the signer to the contract
        Token.addSigner(vm.addr(privateKey));
        // Fast forward time to expire the voucher
        vm.warp(block.timestamp + 2 days);
        // act redeem the voucher
        vm.prank(recipient);
        vm.expectRevert("Voucher expired");
        Token.redeem(voucher);
    }


    function testRedeemAlreadyUsedVoucher() public {
        //arrange
        address recipient = address(0x123);
        uint256 tokenId = Token.Gold_ID();
        uint256 amount = 100;
        uint256 expiryStamp = block.timestamp + 1 days;
        bytes memory data = "";
        uint256 privateKey = 12345;
        address signer = vm.addr(privateKey);
        // Create a voucher
        SimpleERC1155.Voucher memory voucher = SimpleERC1155.Voucher({
            recipient: recipient,
            tokenId: tokenId,
            amount: amount,
            expiryStamp: expiryStamp,
            data: data,
            signature: ""
        });
        // Sign the voucher
        bytes32 voucherHash =
            keccak256(abi.encode(voucher.recipient, voucher.tokenId, voucher.amount, voucher.expiryStamp, voucher.data));

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(privateKey, voucherHash);
        voucher.signature = abi.encodePacked(r, s, v);
        // Add the signer to the contract
        Token.addSigner(signer);
        // act redeem the voucher first time
        vm.prank(recipient);
        Token.redeem(voucher);
        // act redeem the voucher second time
        vm.prank(recipient);
        vm.expectRevert("Voucher already redeemed");
        Token.redeem(voucher);
    }
}

//0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

// Anvil logic contract address: 0x5FbDB2315678afecb367f032d93F642f64180aa3 
// sepolia logic contract address: 0xE25ffB32493E51a1E03b60AC64014e4fB8d145AE