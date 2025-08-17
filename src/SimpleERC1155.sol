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


    struct Voucher {
        address recipient;
        uint256 tokenId;
        uint256 amount;
        uint256 expiryStamp;
        bytes data;
        bytes signature;
    }

    event TokenMinted(address indexed to, uint256 indexed id, uint256 amount, bytes data);

    // modifier whenNotPaused() {
    //     require(!paused(), "Contract is paused");
    //     _;
    // }

    constructor(string memory uri) ERC1155(uri) {
        _mint(msg.sender, Gold_ID, 1000, "");
        _mint(msg.sender, Silver_ID, 1000, "");
        _mint(msg.sender, Bronze_ID, 1000, "");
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


    function supportsInterface(bytes4 interfaceId) public view virtual override(ERC1155, Ownable) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
    function setURI(string memory newuri) public onlyOwner {
        _setURI(newuri);
    }
    function getURI() public view returns (string memory) {
        return uri(0);
    }
}



