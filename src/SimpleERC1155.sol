// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {OwnableUpgradeable} from "lib/openzeppelin-contracts-upgradeable/contracts/access/OwnableUpgradeable.sol";
import {ERC1155Upgradeable} from "lib/openzeppelin-contracts-upgradeable/contracts/token/ERC1155/ERC1155Upgradeable.sol";
import {PausableUpgradeable} from "lib/openzeppelin-contracts-upgradeable/contracts/utils/PausableUpgradeable.sol";
import {Strings} from "lib/openzeppelin-contracts/contracts/utils/Strings.sol";
import {UUPSUpgradeable} from "lib/openzeppelin-contracts-upgradeable/contracts/proxy/utils/UUPSUpgradeable.sol";

contract SimpleERC1155 is 
ERC1155Upgradeable,
OwnableUpgradeable,
PausableUpgradeable, 
UUPSUpgradeable {


    uint256 public constant Gold_ID = 0;
    uint256 public constant Silver_ID = 1;
    uint256 public constant Bronze_ID = 2;


    string private _baseUri;

    uint256 public signerCount = 0;

    // Voucher mapping
    mapping(bytes32 => bool) public redeemedVouchers;
    mapping(address => bool) public authorizedSigners;

    uint256[50] private __gap;


    uint256 public upgradeDelay  = 2 days;
    uint256 public upgradeScheduledTime ;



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
    event ContractPaused();
    event ContractUnpaused();
    event BaseURIUpdated(string newBaseURI);
    event UpgradeScheduled(address newImplementation, uint256 scheduledTime);
    event UpgradeExecuted(address newImplementation);
   


    function initialize(string memory baseUri) public initializer {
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


    function scheduleUpgrade(address newImplementation) external onlyOwner {
        require(newImplementation != address(0), "New implementation is the zero address");
        upgradeScheduledTime = block.timestamp + upgradeDelay;
        emit UpgradeScheduled(newImplementation, upgradeScheduledTime);
    }
    
    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {
        require(newImplementation != address(0), "New implementation is the zero address");
        require(block.timestamp >= upgradeScheduledTime, "Upgrade not scheduled or delay not passed");
        upgradeScheduledTime = 0; // Reset the scheduled time after upgrade
        emit UpgradeExecuted(newImplementation);
    }


    function setBaseURI(string memory newBaseURI) public onlyOwner {
        _baseUri = newBaseURI;
        emit BaseURIUpdated(newBaseURI);
    }

    function uri(uint256 tokenId) public view override returns (string memory) {
        require(tokenId == Gold_ID || tokenId == Silver_ID || tokenId == Bronze_ID, "Invalid token ID");
        return string(abi.encodePacked(_baseUri, "/", Strings.toString(tokenId), ".json"));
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

    // function _beforeTokenTransfer(
    //     address operator,
    //     address from,
    //     address to,
    //     uint256[] memory ids,
    //     uint256[] memory amounts,
    //     bytes memory data
    // ) internal override (ERC1155Upgradeable, PausableUpgradeable) whenNotPaused {
    //     super._beforeTokenTransfer(operator, from, to, ids, amounts, data);
    // }


    function pauseContract() public onlyOwner {
        _pause();
    }

    function unpauseContract() public onlyOwner {
        _unpause();
    }

    function redeem(Voucher memory voucher) public whenNotPaused {
        bytes32 voucherHash =
            keccak256(abi.encode(voucher.recipient, voucher.tokenId, voucher.amount, voucher.expiryStamp, voucher.data));

        require(voucher.expiryStamp >= block.timestamp, "Voucher expired");
        require(voucher.recipient == msg.sender, "Invalid recipient");
        require(!redeemedVouchers[voucherHash], "Voucher already redeemed");
        redeemedVouchers[voucherHash] = true;

        // Here you would typically verify the signature of the voucher
        address signer = recoverSigner(voucherHash, voucher.signature);
        require(authorizedSigners[signer], "Unauthorized signer");

        // Mint the token to the recipient
        _mint(voucher.recipient, voucher.tokenId, voucher.amount, voucher.data);
        emit TokenMinted(voucher.recipient, voucher.tokenId, voucher.amount, voucher.data);
        emit VoucherRedeemed(voucher.recipient, voucher.tokenId, voucher.amount, voucher.data);
    }

    function addSigner(address signer) public onlyOwner {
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

    function recoverSigner(bytes32 messageHash, bytes memory signature) public pure returns (address) {
        require(messageHash != bytes32(0), "Invalid message hash");
        require(signature.length == 65, "Invalid signature length");

        bytes32 r;
        bytes32 s;
        uint8 v;

        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }

        if (v < 27) {
            v += 27;
        }

        require(v == 27 || v == 28, "Invalid signature version");
        return ecrecover(messageHash, v, r, s);
    }

}
