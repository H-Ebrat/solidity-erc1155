// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {Ownable} from "lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import {ERC1155} from "lib/openzeppelin-contracts/contracts/token/ERC1155/ERC1155.sol";
import {Pausable} from "lib/openzeppelin-contracts/contracts/security/Pausable.sol";
// import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract SimpleERC1155 is ERC1155, Ownable, Pausable {
    uint256 public constant Gold_ID = 0;
    uint256 public constant Silver_ID = 1;
    uint256 public constant Bronze_ID = 2;

    uint256 public signerCount = 0;



    // Voucher mapping 
    mapping(bytes32 => bool) public redeemedVouchers;
    mapping(address => bool) public authorizedSigners;

    struct Voucher {
        address recipient;
        uint256 tokenId;
        uint256 amount;
        uint256 expiryStamp;
        bytes data;
        bytes signature;
    }

    event TokenMinted(address indexed to, uint256 indexed id, uint256 amount, bytes data);
    event TokenBurned(address indexed from, uint256 indexed id, uint256 amount);
    event VoucherRedeemed(address indexed recipient, uint256 indexed tokenId, uint256 amount, bytes data);
    event SignerAdded(address indexed signer);
    event SignerRemoved(address indexed signer);


    // modifier whenNotPaused() {
    //     require(!paused(), "Contract is paused");
    //     _;
    // }

    constructor(string memory uri) ERC1155(uri) {
        _mint(msg.sender, Gold_ID, 1000, "");
        _mint(msg.sender, Silver_ID, 1000, "");
        _mint(msg.sender, Bronze_ID, 1000, "");

        // Initialize the authorized signers if needed
        authorizedSigners[msg.sender] = true; // Example: owner is an authorized signer
        signerCount = 1; // Start with one authorized signer (the owner)
        emit SignerAdded(msg.sender); // Emit event for the owner being added as a signer

    }

    function mintToken(address to, uint256 id, uint256 amount, bytes memory data) public whenNotPaused {
        require(id == Gold_ID || id == Silver_ID || id == Bronze_ID, "Invalid token ID");
        _mint(to, id, amount, data);
        emit TokenMinted(to, id, amount, data);
    }

    function batchMintToken(address to, uint256[] memory ids, uint256[] memory amounts, bytes memory data)
        public
        onlyOwner
        whenNotPaused
    {
        require(to != address(0), "ERC1155: mint to the zero address");
        require(ids.length > 0, "ERC1155: no token IDs provided");
        require(amounts.length > 0, "ERC1155: no amounts provided");
        require(ids.length == amounts.length, "IDs and amounts length mismatch");
        for (uint256 i = 0; i < ids.length; i++) {
            require(ids[i] == Gold_ID || ids[i] == Silver_ID || ids[i] == Bronze_ID, "Invalid token ID");
        }
        _mintBatch(to, ids, amounts, data);
        for (uint256 i = 0; i < ids.length; i++) {
            emit TokenMinted(to, ids[i], amounts[i], data);
        }
    }

    function batchBurnToken(address account, uint256[] memory ids, uint256[] memory amounts)
        public
        onlyOwner
        whenNotPaused
    {
        require(account != address(0), "ERC1155: burn from the zero address");
        require(ids.length > 0, "ERC1155: no token IDs provided");
        require(amounts.length > 0, "ERC1155: no amounts provided");
        require(ids.length == amounts.length, "IDs and amounts length mismatch");

        for (uint256 i = 0; i < ids.length; i++) {
            require(ids[i] == Gold_ID || ids[i] == Silver_ID || ids[i] == Bronze_ID, "Invalid token ID");
        }
        _burnBatch(account, ids, amounts);
    }

    function _beforeTokenTransfer(
        address operator,
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) internal override whenNotPaused {
        super._beforeTokenTransfer(operator, from, to, ids, amounts, data);
    }

    function pauseContract() public onlyOwner {
        _pause();
    }

    function unpauseContract() public onlyOwner {
        _unpause();
    }


    function redeem(Voucher memory voucher) public whenNotPaused {
        bytes32 voucherHash = keccak256(abi.encode(
            voucher.recipient,
            voucher.tokenId,
            voucher.amount,
            voucher.expiryStamp,
            voucher.data
            ));


        require(voucher.expiryStamp >= block.timestamp, "Voucher expired");
        require(voucher.recipient == msg.sender, "Invalid recipient");
        require(!redeemedVouchers[voucherHash], "Voucher already redeemed");
        redeemedVouchers[voucherHash] = true;


        // Here you would typically verify the signature of the voucher
        // For simplicity, we are skipping signature verification in this example

        _mint(voucher.recipient, voucher.tokenId, voucher.amount, voucher.data);
        emit TokenMinted(voucher.recipient, voucher.tokenId, voucher.amount, voucher.data);
        emit VoucherRedeemed(voucher.recipient, voucher.tokenId, voucher.amount, voucher.data);
    }

    function addSigner(address signer ) public onlyOwner {
        require(signer != address(0), "Signer cannot be the zero address");
        require(!authorizedSigners[signer], "Signer already exists");
        authorizedSigners[signer] = true;
        signerCount++;
        emit SignerAdded(signer);
    }


    function removeSigner(address signer) public onlyOwner {
        require(authorizedSigners[signer], "Signer does not exist");
        require(signer != address(0), "Signer cannot be the zero address");
        require(signerCount > 1, "Cannot remove the last signer");
        require(signer != owner(), "Cannot remove the owner as a signer");
        authorizedSigners[signer] = false;
        signerCount--;
        emit SignerRemoved(signer);
        }


        function isAuthorizedSigner(address singer) public view returns (bool) {
            return authorizedSigners[singer];
        }


    // function recoverSinger(bytes32 messageHash, bytes memory signature) public pure returns (address) {
    //     require(messageHash != bytes32(0), "Invalid message hash");
    //     require(signature.length == 65, "The signature length is incorrect");

    //     bytes32 r;
    //     bytes32 s;
    //     uint8 v;

    //     assembly {
    //         r := mload(add(signature, 32))
    //         s := mload(add(signature, 64))
    //         v := byte(0, mload(add(signature, 96)))
    //     }

    //     if (v <27) {
    //         v += 27;
    //     }
    //     require (v == 27 || v == 28, "Invalid signature version");

    //      return ecrecover(messageHash, v, r, s);
    // }



    function recoverSigner(bytes32 messagehash, bytes memory signature) public pure returns(address) {
        require(messagehash != bytes23(0), "Invalid message hash");
        require(signature.length == 65, "The signature length is not correct");


        bytes32 r;
        bytes32 s;
        uint8 v;



        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(signature, 96))
        }

        if (v > 27) {
            v += 27;
        }

        require(v== 27 || v ==28, "Invalid signature version");

        return ecrecover(messagehash, v, r, s);
    }



    function getSignerCount() public view returns (uint256) {
        return signerCount;
    }   

    function isAuthorizedSigner(address signer) public view returns (bool) {
        return authorizedSigners[signer];
    }

}



