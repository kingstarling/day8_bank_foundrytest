// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/NFTMarket.sol";
import "../src/MyNFT.sol";
import "../src/MyToken.sol";

contract NFTMarketTest is Test {
    NFTMarket public market;
    MyNFT public nft;
    MyToken public token;

    address public seller = address(1);
    address public buyer = address(2);
    address public user3 = address(3);

    uint256 public constant INITIAL_BALANCE = 100000 * 10**18;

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

    function setUp() public {
        // 部署合约
        market = new NFTMarket();
        nft = new MyNFT();
        token = new MyToken();

        // 给用户分配Token
        token.mint(seller, INITIAL_BALANCE);
        token.mint(buyer, INITIAL_BALANCE);
        token.mint(user3, INITIAL_BALANCE);

        // 给seller铸造NFT
        vm.startPrank(seller);
        nft.mint(seller); // tokenId 0
        nft.mint(seller); // tokenId 1
        nft.mint(seller); // tokenId 2
        vm.stopPrank();
    }

    /* ============ 上架NFT测试 ============ */

    function testListNFTSuccess() public {
        console.log(unicode"\n=== 测试1: 上架NFT成功 ===");
        
        uint256 tokenId = 0;
        uint256 price = 100 * 10**18;

        vm.startPrank(seller);
        
        // 授权市场合约
        nft.approve(address(market), tokenId);

        // 期望触发事件
        vm.expectEmit(true, true, true, true);
        emit NFTListed(seller, address(nft), tokenId, address(token), price);

        // 上架NFT
        market.listNFT(address(nft), tokenId, address(token), price);

        vm.stopPrank();

        // 验证上架信息
        NFTMarket.Listing memory listing = market.getListing(address(nft), tokenId);
        assertEq(listing.seller, seller, "Seller mismatch");
        assertEq(listing.nftContract, address(nft), "NFT contract mismatch");
        assertEq(listing.tokenId, tokenId, "Token ID mismatch");
        assertEq(listing.paymentToken, address(token), "Payment token mismatch");
        assertEq(listing.price, price, "Price mismatch");
        assertTrue(listing.isActive, "Listing should be active");

        // 验证NFT所有权转移到市场合约
        assertEq(nft.ownerOf(tokenId), address(market), "NFT not transferred to market");

        console.log(unicode"✅ 上架成功");
        console.log("Seller:", seller);
        console.log("Price:", price);
        console.log("NFT Owner:", nft.ownerOf(tokenId));
    }

    function testListNFTFailNotOwner() public {
        console.log(unicode"\n=== 测试2: 上架失败 - 不是NFT所有者 ===");
        
        uint256 tokenId = 0;
        uint256 price = 100 * 10**18;

        vm.startPrank(buyer);
        
        // 期望回滚并显示错误信息
        vm.expectRevert("Not NFT owner");
        market.listNFT(address(nft), tokenId, address(token), price);

        vm.stopPrank();

        console.log(unicode"✅ 正确拒绝非所有者上架");
    }

    function testListNFTFailNotApproved() public {
        console.log(unicode"\n=== 测试3: 上架失败 - 未授权市场合约 ===");
        
        uint256 tokenId = 0;
        uint256 price = 100 * 10**18;

        vm.startPrank(seller);
        
        // 不授权，直接上架
        vm.expectRevert("Market not approved");
        market.listNFT(address(nft), tokenId, address(token), price);

        vm.stopPrank();

        console.log(unicode"✅ 正确拒绝未授权的上架");
    }

    function testListNFTFailZeroPrice() public {
        console.log(unicode"\n=== 测试4: 上架失败 - 价格为0 ===");
        
        uint256 tokenId = 0;
        uint256 price = 0;

        vm.startPrank(seller);
        nft.approve(address(market), tokenId);
        
        vm.expectRevert("Price must be greater than 0");
        market.listNFT(address(nft), tokenId, address(token), price);

        vm.stopPrank();

        console.log(unicode"✅ 正确拒绝价格为0的上架");
    }

    function testListNFTFailInvalidNFTContract() public {
        console.log(unicode"\n=== 测试5: 上架失败 - 无效的NFT合约地址 ===");
        
        uint256 tokenId = 0;
        uint256 price = 100 * 10**18;

        vm.startPrank(seller);
        
        vm.expectRevert("Invalid NFT contract");
        market.listNFT(address(0), tokenId, address(token), price);

        vm.stopPrank();

        console.log(unicode"✅ 正确拒绝无效的NFT合约地址");
    }

    function testListNFTFailInvalidPaymentToken() public {
        console.log(unicode"\n=== 测试6: 上架失败 - 无效的支付Token地址 ===");
        
        uint256 tokenId = 0;
        uint256 price = 100 * 10**18;

        vm.startPrank(seller);
        nft.approve(address(market), tokenId);
        
        vm.expectRevert("Invalid payment token");
        market.listNFT(address(nft), tokenId, address(0), price);

        vm.stopPrank();

        console.log(unicode"✅ 正确拒绝无效的支付Token地址");
    }

    function testListNFTFailAlreadyListed() public {
        console.log(unicode"\n=== 测试7: 上架失败 - NFT已经上架 ===");
        
        uint256 tokenId = 1; // 使用tokenId 1
        uint256 price = 100 * 10**18;

        vm.startPrank(seller);
        
        // 第一次上架
        nft.approve(address(market), tokenId);
        market.listNFT(address(nft), tokenId, address(token), price);
        
        // 验证已上架
        NFTMarket.Listing memory listing = market.getListing(address(nft), tokenId);
        assertTrue(listing.isActive, "Should be listed");
        
        // 尝试再次上架同一个NFT（此时NFT已在市场合约中）
        // 由于NFT已转移到市场，seller不再是所有者，会先触发"Not NFT owner"错误
        vm.expectRevert("Not NFT owner");
        market.listNFT(address(nft), tokenId, address(token), price);

        vm.stopPrank();

        console.log(unicode"✅ 正确拒绝重复上架（NFT所有者检查）");
    }

    /* ============ 购买NFT测试 ============ */

    function testBuyNFTSuccess() public {
        console.log(unicode"\n=== 测试8: 购买NFT成功 ===");
        
        uint256 tokenId = 0;
        uint256 price = 100 * 10**18;

        // Seller上架NFT
        vm.startPrank(seller);
        nft.approve(address(market), tokenId);
        market.listNFT(address(nft), tokenId, address(token), price);
        vm.stopPrank();

        // 记录购买前余额
        uint256 sellerBalanceBefore = token.balanceOf(seller);
        uint256 buyerBalanceBefore = token.balanceOf(buyer);

        // Buyer购买NFT
        vm.startPrank(buyer);
        token.approve(address(market), price);

        // 期望触发事件
        vm.expectEmit(true, true, true, true);
        emit NFTBought(buyer, seller, address(nft), tokenId, address(token), price);

        market.buyNFT(address(nft), tokenId);
        vm.stopPrank();

        // 验证NFT所有权
        assertEq(nft.ownerOf(tokenId), buyer, "NFT not transferred to buyer");

        // 验证Token转移
        assertEq(token.balanceOf(seller), sellerBalanceBefore + price, "Seller balance incorrect");
        assertEq(token.balanceOf(buyer), buyerBalanceBefore - price, "Buyer balance incorrect");

        // 验证上架状态
        NFTMarket.Listing memory listing = market.getListing(address(nft), tokenId);
        assertFalse(listing.isActive, "Listing should be inactive");

        console.log(unicode"✅ 购买成功");
        console.log("NFT Owner:", nft.ownerOf(tokenId));
        console.log("Seller Balance:", token.balanceOf(seller));
        console.log("Buyer Balance:", token.balanceOf(buyer));
    }

    function testBuyNFTFailNotListed() public {
        console.log(unicode"\n=== 测试9: 购买失败 - NFT未上架 ===");
        
        uint256 tokenId = 0;

        vm.startPrank(buyer);
        
        vm.expectRevert("NFT not listed");
        market.buyNFT(address(nft), tokenId);

        vm.stopPrank();

        console.log(unicode"✅ 正确拒绝购买未上架的NFT");
    }

    function testBuyNFTFailBuyOwnNFT() public {
        console.log(unicode"\n=== 测试10: 购买失败 - 不能购买自己的NFT ===");
        
        uint256 tokenId = 0;
        uint256 price = 100 * 10**18;

        vm.startPrank(seller);
        nft.approve(address(market), tokenId);
        market.listNFT(address(nft), tokenId, address(token), price);
        
        token.approve(address(market), price);
        vm.expectRevert("Cannot buy own NFT");
        market.buyNFT(address(nft), tokenId);

        vm.stopPrank();

        console.log(unicode"✅ 正确拒绝购买自己的NFT");
    }

    function testBuyNFTFailAlreadySold() public {
        console.log(unicode"\n=== 测试11: 购买失败 - NFT已被购买 ===");
        
        uint256 tokenId = 0;
        uint256 price = 100 * 10**18;

        // Seller上架
        vm.startPrank(seller);
        nft.approve(address(market), tokenId);
        market.listNFT(address(nft), tokenId, address(token), price);
        vm.stopPrank();

        // Buyer购买
        vm.startPrank(buyer);
        token.approve(address(market), price);
        market.buyNFT(address(nft), tokenId);
        vm.stopPrank();

        // User3尝试购买
        vm.startPrank(user3);
        token.approve(address(market), price);
        vm.expectRevert("NFT not listed");
        market.buyNFT(address(nft), tokenId);
        vm.stopPrank();

        console.log(unicode"✅ 正确拒绝重复购买");
    }

    function testBuyNFTFailInsufficientAllowance() public {
        console.log(unicode"\n=== 测试12: 购买失败 - Token授权不足 ===");
        
        uint256 tokenId = 0;
        uint256 price = 100 * 10**18;

        // Seller上架
        vm.startPrank(seller);
        nft.approve(address(market), tokenId);
        market.listNFT(address(nft), tokenId, address(token), price);
        vm.stopPrank();

        // Buyer尝试购买但授权不足
        vm.startPrank(buyer);
        token.approve(address(market), price - 1); // 授权少于价格
        
        // OpenZeppelin v5 会抛出自定义错误，我们捕获任何revert
        vm.expectRevert();
        market.buyNFT(address(nft), tokenId);
        vm.stopPrank();

        console.log(unicode"✅ 正确拒绝Token授权不足的购买");
    }

    function testBuyNFTFailInsufficientBalance() public {
        console.log(unicode"\n=== 测试13: 购买失败 - Token余额不足 ===");
        
        uint256 tokenId = 0;
        uint256 price = 100 * 10**18;

        // Seller上架
        vm.startPrank(seller);
        nft.approve(address(market), tokenId);
        market.listNFT(address(nft), tokenId, address(token), price);
        vm.stopPrank();

        // 创建余额不足的买家
        address poorBuyer = address(4);
        token.mint(poorBuyer, price - 1);

        vm.startPrank(poorBuyer);
        token.approve(address(market), price);
        
        // OpenZeppelin v5 会抛出自定义错误，我们捕获任何revert
        vm.expectRevert();
        market.buyNFT(address(nft), tokenId);
        vm.stopPrank();

        console.log(unicode"✅ 正确拒绝Token余额不足的购买");
    }

    /* ============ 模糊测试 ============ */

    function testFuzzListAndBuyNFT(uint256 price, address randomBuyer) public {
        // 限制价格范围: 0.01 - 10000 Token
        price = bound(price, 0.01 * 10**18, 10000 * 10**18);
        
        // 确保随机买家不是seller、零地址或合约地址
        vm.assume(randomBuyer != seller);
        vm.assume(randomBuyer != address(0));
        vm.assume(randomBuyer != address(market));
        vm.assume(randomBuyer != address(nft));
        vm.assume(randomBuyer != address(token));
        vm.assume(randomBuyer.code.length == 0); // 不是合约地址

        uint256 tokenId = 2; // 使用tokenId 2，避免与其他测试冲突

        // 给随机买家分配足够的Token
        token.mint(randomBuyer, price);

        // Seller上架
        vm.startPrank(seller);
        nft.approve(address(market), tokenId);
        market.listNFT(address(nft), tokenId, address(token), price);
        vm.stopPrank();

        // 记录余额
        uint256 sellerBalanceBefore = token.balanceOf(seller);
        uint256 buyerBalanceBefore = token.balanceOf(randomBuyer);
        uint256 marketBalanceBefore = token.balanceOf(address(market));

        // 随机买家购买
        vm.startPrank(randomBuyer);
        token.approve(address(market), price);
        market.buyNFT(address(nft), tokenId);
        vm.stopPrank();

        // 验证NFT所有权
        assertEq(nft.ownerOf(tokenId), randomBuyer, "NFT not transferred");

        // 验证Token转移
        assertEq(token.balanceOf(seller), sellerBalanceBefore + price, "Seller balance incorrect");
        assertEq(token.balanceOf(randomBuyer), buyerBalanceBefore - price, "Buyer balance incorrect");
        
        // 验证市场合约没有Token持仓
        assertEq(token.balanceOf(address(market)), marketBalanceBefore, "Market should not hold tokens");
    }

    /* ============ 不可变测试 ============ */

    function invariant_marketHasNoTokenBalance() public view {
        // 市场合约永远不应该持有Token
        assertEq(token.balanceOf(address(market)), 0, "Market should never hold tokens");
    }
}
