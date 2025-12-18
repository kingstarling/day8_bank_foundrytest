// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721Receiver.sol";

contract NFTMarket is IERC721Receiver {
    struct Listing {
        address seller;
        address nftContract;
        uint256 tokenId;
        address paymentToken;
        uint256 price;
        bool isActive;
    }

    // NFT合约地址 => tokenId => Listing
    mapping(address => mapping(uint256 => Listing)) public listings;

    event NFTListed(
        address indexed seller,
        address indexed nftContract,
        uint256 indexed tokenId,
        address paymentToken,
        uint256 price
    );

    event NFTBought(
        address indexed buyer,
        address indexed seller,
        address indexed nftContract,
        uint256 tokenId,
        address paymentToken,
        uint256 price
    );

    /**
     * @dev 上架NFT
     * @param nftContract NFT合约地址
     * @param tokenId NFT tokenId
     * @param paymentToken 支付Token地址
     * @param price 价格
     */
    function listNFT(
        address nftContract,
        uint256 tokenId,
        address paymentToken,
        uint256 price
    ) external {
        require(nftContract != address(0), "Invalid NFT contract");
        require(paymentToken != address(0), "Invalid payment token");
        require(price > 0, "Price must be greater than 0");

        IERC721 nft = IERC721(nftContract);
        require(nft.ownerOf(tokenId) == msg.sender, "Not NFT owner");
        require(
            nft.getApproved(tokenId) == address(this) || 
            nft.isApprovedForAll(msg.sender, address(this)),
            "Market not approved"
        );

        // 检查是否已经上架
        require(!listings[nftContract][tokenId].isActive, "Already listed");

        // 转移NFT到合约
        nft.safeTransferFrom(msg.sender, address(this), tokenId);

        // 创建上架信息
        listings[nftContract][tokenId] = Listing({
            seller: msg.sender,
            nftContract: nftContract,
            tokenId: tokenId,
            paymentToken: paymentToken,
            price: price,
            isActive: true
        });

        emit NFTListed(msg.sender, nftContract, tokenId, paymentToken, price);
    }

    /**
     * @dev 购买NFT
     * @param nftContract NFT合约地址
     * @param tokenId NFT tokenId
     */
    function buyNFT(address nftContract, uint256 tokenId) external {
        Listing storage listing = listings[nftContract][tokenId];
        
        require(listing.isActive, "NFT not listed");
        require(msg.sender != listing.seller, "Cannot buy own NFT");

        address seller = listing.seller;
        address paymentToken = listing.paymentToken;
        uint256 price = listing.price;

        // 标记为已售出（防止重入）
        listing.isActive = false;

        // 转移Token - 使用 try-catch 捕获错误
        IERC20 token = IERC20(paymentToken);
        try token.transferFrom(msg.sender, seller, price) returns (bool success) {
            require(success, "Token transfer failed");
        } catch {
            revert("Token transfer failed");
        }

        // 转移NFT
        IERC721(nftContract).safeTransferFrom(address(this), msg.sender, tokenId);

        emit NFTBought(msg.sender, seller, nftContract, tokenId, paymentToken, price);
    }

    /**
     * @dev 获取上架信息
     */
    function getListing(address nftContract, uint256 tokenId) 
        external 
        view 
        returns (Listing memory) 
    {
        return listings[nftContract][tokenId];
    }

    /**
     * @dev 实现IERC721Receiver接口
     */
    function onERC721Received(
        address,
        address,
        uint256,
        bytes calldata
    ) external pure override returns (bytes4) {
        return IERC721Receiver.onERC721Received.selector;
    }
}
