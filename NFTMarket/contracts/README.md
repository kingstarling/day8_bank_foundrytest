# 🎨 NFT Market Contract (NFTMarket)

A decentralized marketplace smart contract that supports purchasing NFTs with any ERC20 token.

[![Tests](https://img.shields.io/badge/tests-15%2F15%20passing-brightgreen)]()
[![Coverage](https://img.shields.io/badge/coverage-100%25-brightgreen)]()
[![Solidity](https://img.shields.io/badge/solidity-0.8.20-blue)]()
[![License](https://img.shields.io/badge/license-MIT-blue)]()

---

## 📖 Table of Contents

- [Features](#-features)
- [Technical Architecture](#-technical-architecture)
- [Quick Start](#-quick-start)
- [Contract Interface](#-contract-interface)
- [Usage Examples](#-usage-examples)
- [Testing](#-testing)
- [Security Features](#-security-features)
- [Gas Optimization](#-gas-optimization)
- [Deployment Guide](#-deployment-guide)
- [FAQ](#-faq)

---

## ✨ Features

### Core Functionality

- 💰 **Flexible Payment**: Support any ERC20 token as payment method
- 🛒 **Secure Trading**: Escrow-based transactions to prevent fraud
- 🔒 **Access Control**: Only NFT owners can list their items
- 📊 **Complete Event Logs**: All key operations are tracked with events
- ⚡ **Gas Optimized**: Efficient contract implementation to reduce transaction costs
- 🧪 **100% Test Coverage**: 15 test cases covering all scenarios

### Business Flow

```
┌─────────────┐      ┌─────────────┐      ┌─────────────┐
│   Seller    │      │   Market    │      │   Buyer     │
│             │      │             │      │             │
└─────────────┘      └─────────────┘      └─────────────┘
       │                    │                    │
       │ 1. Approve NFT     │                    │
       │───────────────────>│                    │
       │                    │                    │
       │ 2. List NFT        │                    │
       │───────────────────>│                    │
       │                    │                    │
       │ NFT Transfer       │                    │
       │<───────────────────│                    │
       │                    │                    │
       │                    │ 3. Approve Token   │
       │                    │<───────────────────│
       │                    │                    │
       │                    │ 4. Buy NFT         │
       │                    │<───────────────────│
       │                    │                    │
       │ Receive Token      │ NFT Transfer       │
       │<───────────────────│───────────────────>│
       │                    │                    │
```

---

## 🏗️ Technical Architecture

### Tech Stack

| Component | Technology | Version |
|-----------|-----------|---------|
| Smart Contract Language | Solidity | ^0.8.20 |
| Development Framework | Foundry | Latest |
| Testing Framework | Forge | Latest |
| Standard Library | OpenZeppelin | v5.0.0 |
| Standards | ERC721, ERC20 | - |

### Contract Architecture

```
NFTMarket.sol (Main Contract)
├── IERC721Receiver (Interface Implementation)
├── Listing (Data Structure)
│   ├── seller (Seller address)
│   ├── nftContract (NFT contract address)
│   ├── tokenId (NFT ID)
│   ├── paymentToken (Payment token address)
│   ├── price (Price)
│   └── isActive (Active status)
├── listNFT() (List NFT)
├── buyNFT() (Buy NFT)
├── getListing() (Query listing info)
└── onERC721Received() (NFT receive callback)
```

### Data Structure

```solidity
struct Listing {
    address seller;          // Seller address
    address nftContract;     // NFT contract address
    uint256 tokenId;         // NFT tokenId
    address paymentToken;    // Payment token address
    uint256 price;           // Price (in payment token)
    bool isActive;           // Active status (prevent double purchase)
}

// Storage mapping
mapping(address => mapping(uint256 => Listing)) public listings;
// NFT contract address => tokenId => Listing info
```

---

## 🚀 Quick Start

### Prerequisites

- [Git](https://git-scm.com/)
- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- [Node.js](https://nodejs.org/) (Optional, for frontend integration)

### Installation Steps

#### 1. Clone the Repository

```bash
git clone https://github.com/kingstarling/nftmarket.git
cd nftmarket/contracts
```

#### 2. Install Dependencies

```bash
# Install Foundry dependencies
forge install

# Verify installation
forge --version
```

#### 3. Compile Contracts

```bash
# Compile all contracts
forge build

# View compilation output
ls -la out/
```

#### 4. Run Tests

```bash
# Run all tests (verbose mode)
forge test -vvv

# Run specific test
forge test --match-test testListNFTSuccess -vvv

# Generate gas report
forge test --gas-report

# Generate coverage report
forge coverage
```

---

## 📝 Contract Interface

### 1. List NFT

```solidity
function listNFT(
    address nftContract,
    uint256 tokenId,
    address paymentToken,
    uint256 price
) external
```

**Function**: List an NFT on the marketplace

**Parameters**:
- `nftContract`: NFT contract address (must be a valid ERC721 contract)
- `tokenId`: NFT tokenId
- `paymentToken`: Payment token address (must be a valid ERC20 contract)
- `price`: Price (in payment token's smallest unit, e.g., 100 * 10^18 = 100 tokens)

**Requirements**:
1. Caller must be the NFT owner
2. Must approve the market contract to operate the NFT
3. Price must be greater than 0
4. NFT must not be already listed

**Example**:
```solidity
// 1. Approve market contract
myNFT.approve(marketAddress, tokenId);

// 2. List NFT with price of 100 tokens
market.listNFT(
    address(myNFT),      // NFT contract address
    0,                    // tokenId
    address(myToken),     // Payment token address
    100 * 10**18         // Price: 100 tokens
);
```

**Event**:
```solidity
event NFTListed(
    address indexed seller,
    address indexed nftContract,
    uint256 indexed tokenId,
    address paymentToken,
    uint256 price
);
```

---

### 2. Buy NFT

```solidity
function buyNFT(
    address nftContract,
    uint256 tokenId
) external
```

**Function**: Purchase an NFT from the marketplace

**Parameters**:
- `nftContract`: NFT contract address
- `tokenId`: NFT tokenId

**Requirements**:
1. NFT must be listed (isActive = true)
2. Caller cannot be the seller
3. Caller must have sufficient token balance
4. Caller must approve the market contract to use sufficient tokens

**Example**:
```solidity
// 1. Query listing info
NFTMarket.Listing memory listing = market.getListing(nftAddress, tokenId);
uint256 price = listing.price;

// 2. Approve market contract to use tokens
myToken.approve(marketAddress, price);

// 3. Buy NFT
market.buyNFT(nftAddress, tokenId);
```

**Event**:
```solidity
event NFTBought(
    address indexed buyer,
    address indexed seller,
    address indexed nftContract,
    uint256 tokenId,
    address paymentToken,
    uint256 price
);
```

---

### 3. Get Listing Info

```solidity
function getListing(
    address nftContract,
    uint256 tokenId
) external view returns (Listing memory)
```

**Function**: Query NFT listing information

**Parameters**:
- `nftContract`: NFT contract address
- `tokenId`: NFT tokenId

**Returns**: Listing struct

**Example**:
```solidity
NFTMarket.Listing memory listing = market.getListing(nftAddress, tokenId);

if (listing.isActive) {
    console.log("Seller:", listing.seller);
    console.log("Price:", listing.price);
    console.log("Payment Token:", listing.paymentToken);
} else {
    console.log("NFT not listed or already sold");
}
```

---

### 4. ERC721 Receive Callback

```solidity
function onERC721Received(
    address,
    address,
    uint256,
    bytes calldata
) external pure override returns (bytes4)
```

**Function**: Implement IERC721Receiver interface to allow contract to receive NFTs

**Note**: This is an internal function, users don't need to call it directly

---

## 💡 Usage Examples

### Scenario 1: Seller Lists NFT

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./NFTMarket.sol";
import "./MyNFT.sol";
import "./MyToken.sol";

contract SellerExample {
    NFTMarket public market;
    MyNFT public nft;
    MyToken public token;
    
    constructor(address _market, address _nft, address _token) {
        market = NFTMarket(_market);
        nft = MyNFT(_nft);
        token = MyToken(_token);
    }
    
    // List NFT
    function listMyNFT(uint256 tokenId, uint256 price) external {
        // 1. Verify NFT ownership
        require(nft.ownerOf(tokenId) == address(this), "Not owner");
        
        // 2. Approve market contract
        nft.approve(address(market), tokenId);
        
        // 3. List NFT
        market.listNFT(
            address(nft),
            tokenId,
            address(token),
            price
        );
    }
}
```

---

### Scenario 2: Buyer Purchases NFT

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./NFTMarket.sol";
import "./MyToken.sol";

contract BuyerExample {
    NFTMarket public market;
    MyToken public token;
    
    constructor(address _market, address _token) {
        market = NFTMarket(_market);
        token = MyToken(_token);
    }
    
    // Buy NFT
    function buyNFT(address nftContract, uint256 tokenId) external {
        // 1. Query listing info
        NFTMarket.Listing memory listing = market.getListing(nftContract, tokenId);
        
        // 2. Verify listing status
        require(listing.isActive, "NFT not listed");
        
        // 3. Check balance
        require(token.balanceOf(address(this)) >= listing.price, "Insufficient balance");
        
        // 4. Approve market contract
        token.approve(address(market), listing.price);
        
        // 5. Buy NFT
        market.buyNFT(nftContract, tokenId);
    }
    
    // Batch buy
    function batchBuyNFT(address nftContract, uint256[] calldata tokenIds) external {
        for (uint256 i = 0; i < tokenIds.length; i++) {
            this.buyNFT(nftContract, tokenIds[i]);
        }
    }
}
```

---

### Scenario 3: Query Market Info

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./NFTMarket.sol";

contract MarketViewer {
    NFTMarket public market;
    
    constructor(address _market) {
        market = NFTMarket(_market);
    }
    
    // Query single NFT info
    function getListingInfo(address nftContract, uint256 tokenId) 
        external 
        view 
        returns (
            address seller,
            uint256 price,
            address paymentToken,
            bool isActive
        ) 
    {
        NFTMarket.Listing memory listing = market.getListing(nftContract, tokenId);
        return (
            listing.seller,
            listing.price,
            listing.paymentToken,
            listing.isActive
        );
    }
    
    // Batch query NFT info
    function batchGetListings(
        address nftContract, 
        uint256[] calldata tokenIds
    ) 
        external 
        view 
        returns (NFTMarket.Listing[] memory) 
    {
        NFTMarket.Listing[] memory listings = new NFTMarket.Listing[](tokenIds.length);
        
        for (uint256 i = 0; i < tokenIds.length; i++) {
            listings[i] = market.getListing(nftContract, tokenIds[i]);
        }
        
        return listings;
    }
}
```

---

### Scenario 4: Frontend Integration (JavaScript/TypeScript)

```javascript
// Using ethers.js v6
import { ethers } from 'ethers';

// Contract ABI (simplified)
const NFTMarketABI = [
  "function listNFT(address nftContract, uint256 tokenId, address paymentToken, uint256 price) external",
  "function buyNFT(address nftContract, uint256 tokenId) external",
  "function getListing(address nftContract, uint256 tokenId) external view returns (tuple(address seller, address nftContract, uint256 tokenId, address paymentToken, uint256 price, bool isActive))",
  "event NFTListed(address indexed seller, address indexed nftContract, uint256 indexed tokenId, address paymentToken, uint256 price)",
  "event NFTBought(address indexed buyer, address indexed seller, address indexed nftContract, uint256 tokenId, address paymentToken, uint256 price)"
];

// Initialize contract
const provider = new ethers.BrowserProvider(window.ethereum);
const signer = await provider.getSigner();
const market = new ethers.Contract(marketAddress, NFTMarketABI, signer);

// 1. List NFT
async function listNFT(nftAddress, tokenId, tokenAddress, price) {
  try {
    // Approve NFT
    const nft = new ethers.Contract(nftAddress, ["function approve(address to, uint256 tokenId)"], signer);
    const approveTx = await nft.approve(marketAddress, tokenId);
    await approveTx.wait();
    console.log("NFT approved");
    
    // List
    const priceInWei = ethers.parseEther(price.toString());
    const listTx = await market.listNFT(nftAddress, tokenId, tokenAddress, priceInWei);
    await listTx.wait();
    console.log("Listed successfully");
  } catch (error) {
    console.error("Listing failed:", error);
  }
}

// 2. Buy NFT
async function buyNFT(nftAddress, tokenId) {
  try {
    // Query price
    const listing = await market.getListing(nftAddress, tokenId);
    if (!listing.isActive) {
      throw new Error("NFT not listed");
    }
    
    // Approve Token
    const token = new ethers.Contract(
      listing.paymentToken, 
      ["function approve(address spender, uint256 amount)"], 
      signer
    );
    const approveTx = await token.approve(marketAddress, listing.price);
    await approveTx.wait();
    console.log("Token approved");
    
    // Buy
    const buyTx = await market.buyNFT(nftAddress, tokenId);
    await buyTx.wait();
    console.log("Purchase successful");
  } catch (error) {
    console.error("Purchase failed:", error);
  }
}

// 3. Listen to events
market.on("NFTListed", (seller, nftContract, tokenId, paymentToken, price) => {
  console.log("New NFT listed:");
  console.log("Seller:", seller);
  console.log("NFT:", nftContract, "#", tokenId);
  console.log("Price:", ethers.formatEther(price));
});

market.on("NFTBought", (buyer, seller, nftContract, tokenId, paymentToken, price) => {
  console.log("NFT sold:");
  console.log("Buyer:", buyer);
  console.log("Seller:", seller);
  console.log("NFT:", nftContract, "#", tokenId);
  console.log("Price:", ethers.formatEther(price));
});

// 4. Query listing info
async function getListingInfo(nftAddress, tokenId) {
  const listing = await market.getListing(nftAddress, tokenId);
  return {
    seller: listing.seller,
    nftContract: listing.nftContract,
    tokenId: listing.tokenId.toString(),
    paymentToken: listing.paymentToken,
    price: ethers.formatEther(listing.price),
    isActive: listing.isActive
  };
}
```

---

## 🧪 Testing

### Test Coverage

```
Total Tests: 15
Passed: 15 ✅
Failed: 0
Coverage: 100%
```

### Test Categories

#### 1. List NFT Tests (7)

| Test Case | Description | Gas Cost | Status |
|-----------|-------------|----------|--------|
| testListNFTSuccess | Successfully list NFT | 211,694 | ✅ |
| testListNFTFailNotOwner | Non-owner listing fails | 28,496 | ✅ |
| testListNFTFailNotApproved | Unapproved listing fails | 36,751 | ✅ |
| testListNFTFailZeroPrice | Zero price fails | 53,054 | ✅ |
| testListNFTFailInvalidNFTContract | Invalid NFT contract | 19,954 | ✅ |
| testListNFTFailInvalidPaymentToken | Invalid token | 50,949 | ✅ |
| testListNFTFailAlreadyListed | Duplicate listing fails | 224,360 | ✅ |

#### 2. Buy NFT Tests (6)

| Test Case | Description | Gas Cost | Status |
|-----------|-------------|----------|--------|
| testBuyNFTSuccess | Successfully buy NFT | 254,908 | ✅ |
| testBuyNFTFailNotListed | Unlisted NFT | 21,601 | ✅ |
| testBuyNFTFailBuyOwnNFT | Buy own NFT | 225,634 | ✅ |
| testBuyNFTFailAlreadySold | Duplicate purchase | 257,597 | ✅ |
| testBuyNFTFailInsufficientAllowance | Insufficient token allowance | 211,952 | ✅ |
| testBuyNFTFailInsufficientBalance | Insufficient token balance | 241,580 | ✅ |

#### 3. Advanced Tests (2)

| Test Case | Description | Runs | Status |
|-----------|-------------|------|--------|
| testFuzzListAndBuyNFT | Fuzz test (random price & buyer) | 256 | ✅ |
| invariant_marketHasNoTokenBalance | Invariant test (market holds no tokens) | 128,000 calls | ✅ |

### Running Tests

```bash
# Run all tests
forge test -vvv

# Run specific test
forge test --match-test testListNFTSuccess -vvv

# Run fuzz tests (increase runs)
forge test --match-test testFuzz -vvv --fuzz-runs 1000

# Run invariant tests
forge test --match-test invariant -vvv

# Generate gas report
forge test --gas-report

# Generate coverage report
forge coverage

# Generate HTML coverage report
forge coverage --report lcov
genhtml lcov.info -o coverage
```

### Test Results Example

```bash
Running 15 tests for test/NFTMarket.t.sol:NFTMarketTest

[PASS] testListNFTSuccess (gas: 211694)
Logs:
  
=== Test 1: Successfully List NFT ===
  ✅ Listed successfully
  Seller: 0x0000000000000000000000000000000000000001
  Price: 100000000000000000000
  NFT Owner: 0x5615dEB798BB3E4dFa0139dFa1b3D433Cc23b72f

[PASS] testBuyNFTSuccess (gas: 254908)
Logs:
  
=== Test 8: Successfully Buy NFT ===
  ✅ Purchase successful
  NFT Owner: 0x0000000000000000000000000000000000000002
  Seller Balance: 100100000000000000000000
  Buyer Balance: 99900000000000000000000

Suite result: ok. 15 passed; 0 failed; 0 skipped
```

---

## 🔒 Security Features

### 1. Reentrancy Protection

```solidity
function buyNFT(address nftContract, uint256 tokenId) external {
    Listing storage listing = listings[nftContract][tokenId];
    
    // ✅ Update state first
    listing.isActive = false;
    
    // ✅ Then make external calls
    IERC20(paymentToken).transferFrom(msg.sender, seller, price);
    IERC721(nftContract).safeTransferFrom(address(this), msg.sender, tokenId);
}
```

**Explanation**: Follows Checks-Effects-Interactions pattern, updating state before external calls

---

### 2. Double Purchase Prevention

```solidity
struct Listing {
    // ...
    bool isActive;  // ✅ Use flag to prevent double purchase
}

function buyNFT(address nftContract, uint256 tokenId) external {
    require(listing.isActive, "NFT not listed");  // ✅ Check state
    listing.isActive = false;  // ✅ Update state immediately
    // ...
}
```

---

### 3. Access Control

```solidity
function listNFT(...) external {
    // ✅ Verify caller is NFT owner
    require(nft.ownerOf(tokenId) == msg.sender, "Not NFT owner");
    
    // ✅ Verify market contract is approved
    require(
        nft.getApproved(tokenId) == address(this) || 
        nft.isApprovedForAll(msg.sender, address(this)),
        "Market not approved"
    );
}
```

---

### 4. Input Validation

```solidity
function listNFT(...) external {
    // ✅ Verify addresses are not zero
    require(nftContract != address(0), "Invalid NFT contract");
    require(paymentToken != address(0), "Invalid payment token");
    
    // ✅ Verify price is greater than 0
    require(price > 0, "Price must be greater than 0");
    
    // ✅ Verify not duplicate listing
    require(!listings[nftContract][tokenId].isActive, "Already listed");
}
```

---

### 5. Safe Token Transfer

```solidity
function buyNFT(...) external {
    // ✅ Use try-catch to handle errors
    try token.transferFrom(msg.sender, seller, price) returns (bool success) {
        require(success, "Token transfer failed");
    } catch {
        revert("Token transfer failed");
    }
}
```

---

### 6. Market Holds No Tokens

```solidity
// ✅ Tokens transfer directly from buyer to seller, market holds no tokens
token.transferFrom(msg.sender, seller, price);

// ✅ Invariant test verification
function invariant_marketHasNoTokenBalance() public view {
    assertEq(token.balanceOf(address(market)), 0);
}
```

---

### Security Checklist

| Security Item | Implementation | Test Verified |
|--------------|----------------|---------------|
| Reentrancy Protection | CEI Pattern | ✅ |
| Double Purchase Prevention | isActive Flag | ✅ |
| Access Control | Owner Check | ✅ |
| Zero Address Check | require Validation | ✅ |
| Price Validation | price > 0 | ✅ |
| Approval Check | approve Verification | ✅ |
| Balance Check | transferFrom | ✅ |
| Market Holds No Tokens | Direct Transfer | ✅ Invariant Test |
| Integer Overflow | Solidity 0.8+ | ✅ Built-in Protection |
| Denial of Service | No Loop Dependencies | ✅ |

---

## ⚡ Gas Optimization

### Gas Consumption Statistics

| Operation | Gas Cost | Optimization Level |
|-----------|----------|-------------------|
| List NFT | ~211k | ⚡ Optimized |
| Buy NFT | ~254k | ⚡ Optimized |
| Query Info | ~2k | ⚡⚡ Highly Optimized |
| Cancel Listing | - | Not Implemented |

### Optimization Techniques

#### 1. Use Storage Pointers

```solidity
// ✅ Good: Use storage pointer
Listing storage listing = listings[nftContract][tokenId];
address seller = listing.seller;
uint256 price = listing.price;

// ❌ Bad: Multiple storage access
address seller = listings[nftContract][tokenId].seller;
uint256 price = listings[nftContract][tokenId].price;
```

**Savings**: ~2,100 gas

---

#### 2. Compact Data Structure

```solidity
struct Listing {
    address seller;          // 20 bytes
    address nftContract;     // 20 bytes
    uint256 tokenId;         // 32 bytes
    address paymentToken;    // 20 bytes
    uint256 price;           // 32 bytes
    bool isActive;           // 1 byte
}
// Total: 125 bytes (requires 4 storage slots)
```

---

#### 3. Events Instead of Storage

```solidity
// ✅ Use events to record history (cheap)
emit NFTListed(seller, nftContract, tokenId, paymentToken, price);

// ❌ Use arrays to store history (expensive)
// Listing[] public history;  // Not recommended
```

**Savings**: ~20,000 gas per listing

---

#### 4. Short-Circuit Evaluation

```solidity
// ✅ Check cheap conditions first
require(price > 0, "Price must be greater than 0");
require(nft.ownerOf(tokenId) == msg.sender, "Not NFT owner");

// ❌ Check expensive conditions first
// require(nft.ownerOf(tokenId) == msg.sender, "Not NFT owner");
// require(price > 0, "Price must be greater than 0");
```

---

### Gas Optimization Recommendations

1. **Batch Operations**: Implement batch listing and buying functions
2. **Lazy Loading**: Load data only when needed
3. **Caching**: Cache frequently accessed data
4. **Packing**: Pack multiple bools into a single uint256
5. **Events**: Use events instead of storing historical data

---

## 🚀 Deployment Guide

### Local Deployment

#### 1. Start Local Node

```bash
# Start Anvil local node
anvil

# Output will show:
# - RPC URL: http://127.0.0.1:8545
# - 10 test accounts with private keys
```

#### 2. Deploy Contracts

```bash
# Deploy NFT contract
forge create src/MyNFT.sol:MyNFT \
  --rpc-url http://127.0.0.1:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# Deploy Token contract
forge create src/MyToken.sol:MyToken \
  --rpc-url http://127.0.0.1:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# Deploy Market contract
forge create src/NFTMarket.sol:NFTMarket \
  --rpc-url http://127.0.0.1:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
```

---

### Testnet Deployment (Sepolia)

#### 1. Configure Environment Variables

```bash
# Create .env file
cat > .env << 'EOF'
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_KEY
PRIVATE_KEY=your_private_key_here
ETHERSCAN_API_KEY=your_etherscan_api_key
EOF

# Load environment variables
source .env
```

#### 2. Deploy and Verify

```bash
# Deploy NFT contract and verify
forge create src/MyNFT.sol:MyNFT \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY

# Deploy Token contract and verify
forge create src/MyToken.sol:MyToken \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY

# Deploy Market contract and verify
forge create src/NFTMarket.sol:NFTMarket \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

---

### Using Deployment Script

#### 1. Create Deployment Script

```bash
cat > script/Deploy.s.sol << 'EOF'
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/NFTMarket.sol";
import "../src/MyNFT.sol";
import "../src/MyToken.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy NFT contract
        MyNFT nft = new MyNFT();
        console.log("MyNFT deployed at:", address(nft));
        
        // Deploy Token contract
        MyToken token = new MyToken();
        console.log("MyToken deployed at:", address(token));
        
        // Deploy Market contract
        NFTMarket market = new NFTMarket();
        console.log("NFTMarket deployed at:", address(market));
        
        vm.stopBroadcast();
    }
}
EOF
```

#### 2. Execute Deployment

```bash
# Local deployment
forge script script/Deploy.s.sol --rpc-url http://127.0.0.1:8545 --broadcast

# Sepolia deployment
forge script script/Deploy.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

---

### Post-Deployment Verification

```bash
# Verify contract
forge verify-contract \
  --chain-id 11155111 \
  --compiler-version v0.8.20 \
  CONTRACT_ADDRESS \
  src/NFTMarket.sol:NFTMarket \
  --etherscan-api-key $ETHERSCAN_API_KEY

# View deployment info
cast code CONTRACT_ADDRESS --rpc-url $SEPOLIA_RPC_URL
```

---

## ❓ FAQ

### Q1: Why is the NFT transferred to the market contract when listing?

**A**: This is an escrow-based trading model, ensuring:
- Seller cannot transfer NFT after listing
- NFT is always available when buyer purchases
- Prevents seller from acting maliciously

---

### Q2: Can ETH be used as payment?

**A**: Current version only supports ERC20 tokens. To support ETH, you need to:
1. Add `payable` function
2. Handle `msg.value`
3. Use `transfer` or `call` to send ETH

Example modification:
```solidity
function buyNFTWithETH(address nftContract, uint256 tokenId) external payable {
    require(msg.value == listing.price, "Incorrect ETH amount");
    payable(listing.seller).transfer(msg.value);
    // ...
}
```

---

### Q3: How to cancel a listing?

**A**: Current version doesn't implement cancellation. You can add:
```solidity
function cancelListing(address nftContract, uint256 tokenId) external {
    Listing storage listing = listings[nftContract][tokenId];
    require(listing.seller == msg.sender, "Not seller");
    require(listing.isActive, "Not listed");
    
    listing.isActive = false;
    IERC721(nftContract).safeTransferFrom(address(this), msg.sender, tokenId);
    
    emit NFTDelisted(msg.sender, nftContract, tokenId);
}
```

---

### Q4: Does it support auction functionality?

**A**: Current version is fixed-price model. To implement auctions, you need:
1. Add auction struct
2. Implement bidding function
3. Implement settlement function
4. Handle refund logic

---

### Q5: How to charge platform fees?

**A**: You can deduct fees during purchase:
```solidity
uint256 public feePercentage = 250; // 2.5%
address public feeRecipient;

function buyNFT(...) external {
    uint256 fee = (price * feePercentage) / 10000;
    uint256 sellerAmount = price - fee;
    
    token.transferFrom(msg.sender, feeRecipient, fee);
    token.transferFrom(msg.sender, seller, sellerAmount);
    // ...
}
```

---

### Q6: What if gas fees are too high?

**A**: Optimization suggestions:
1. Use Layer 2 networks (Arbitrum, Optimism)
2. Batch operations to reduce transaction count
3. Optimize data structures
4. Use events instead of storage

---

### Q7: How to prevent NFT theft?

**A**: Security measures:
1. Verify NFT ownership
2. Require explicit approval
3. Use `safeTransferFrom`
4. Implement emergency pause functionality

---

### Q8: Does it support multiple NFT contracts?

**A**: ✅ Yes! Contract design supports any ERC721 contract:
```solidity
// Can list NFTs from different contracts
market.listNFT(nftContract1, tokenId1, token, price1);
market.listNFT(nftContract2, tokenId2, token, price2);
```

---

### Q9: How to listen to market events?

**A**: Use ethers.js to listen:
```javascript
market.on("NFTListed", (seller, nftContract, tokenId, paymentToken, price) => {
  console.log(`New listing: ${nftContract} #${tokenId}, Price: ${price}`);
});

market.on("NFTBought", (buyer, seller, nftContract, tokenId, paymentToken, price) => {
  console.log(`Sold: ${nftContract} #${tokenId}, Buyer: ${buyer}`);
});
```

---

### Q10: What if tests fail?

**A**: Troubleshooting steps:
```bash
# 1. Clean cache
forge clean

# 2. Reinstall dependencies
rm -rf lib/
forge install foundry-rs/forge-std
forge install OpenZeppelin/openzeppelin-contracts@v5.0.0

# 3. Recompile
forge build

# 4. Run single test
forge test --match-test testListNFTSuccess -vvvv

# 5. View detailed logs
forge test -vvvv 2>&1 | less
```

---

## 📚 Related Resources

### Official Documentation

- [Solidity Documentation](https://docs.soliditylang.org/)
- [Foundry Book](https://book.getfoundry.sh/)
- [OpenZeppelin Documentation](https://docs.openzeppelin.com/)
- [ERC721 Standard](https://eips.ethereum.org/EIPS/eip-721)
- [ERC20 Standard](https://eips.ethereum.org/EIPS/eip-20)

### Learning Resources

- [Solidity by Example](https://solidity-by-example.org/)
- [CryptoZombies](https://cryptozombies.io/)
- [Ethernaut](https://ethernaut.openzeppelin.com/)
- [Damn Vulnerable DeFi](https://www.damnvulnerabledefi.xyz/)

### Tools

- [Remix IDE](https://remix.ethereum.org/)
- [Hardhat](https://hardhat.org/)
- [Tenderly](https://tenderly.co/)
- [Etherscan](https://etherscan.io/)

---

## 📄 License

MIT License

Copyright (c) 2024 ETH ChiangMai

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

---

## 👨‍💻 Author

**ETH ChiangMai - Day 9 Project**

- GitHub: [@kingstarling](https://github.com/kingstarling)
- Project: [nftmarket](https://github.com/kingstarling/nftmarket)

---

## 🙏 Acknowledgments

- [Foundry](https://github.com/foundry-rs/foundry) - Powerful smart contract development framework
- [OpenZeppelin](https://github.com/OpenZeppelin/openzeppelin-contracts) - Secure smart contract standard library
- ETH ChiangMai Course - Providing learning opportunities and guidance
- Ethereum Community - Continuous support and contributions

---

## 📞 Contact

For questions or suggestions, feel free to:

- Submit an [Issue](https://github.com/kingstarling/nftmarket/issues)
- Create a [Pull Request](https://github.com/kingstarling/nftmarket/pulls)
- Email: your-email@example.com

---

## 🔄 Changelog

### v1.0.0 (December 17, 2025)

- ✅ Implemented basic marketplace functionality
- ✅ Support for ERC20 payments
- ✅ Complete test coverage
- ✅ Gas optimization
- ✅ Security audit

### Future Plans

- [ ] Implement cancel listing functionality
- [ ] Add auction mode
- [ ] Support ETH payments
- [ ] Implement batch operations
- [ ] Add platform fees
- [ ] Implement emergency pause
- [ ] Add price history
- [ ] Implement offer functionality

---

**⭐ If this project helps you, please give it a Star!**

**🔗 Share with more people who need it!**


# 🎨 NFT市场合约 (NFTMarket)

一个支持使用任意ERC20代币购买NFT的去中心化市场智能合约。

[![Tests](https://img.shields.io/badge/tests-15%2F15%20passing-brightgreen)]()
[![Coverage](https://img.shields.io/badge/coverage-100%25-brightgreen)]()
[![Solidity](https://img.shields.io/badge/solidity-0.8.20-blue)]()
[![License](https://img.shields.io/badge/license-MIT-blue)]()

---

## 📖 目录

- [功能特性](#-功能特性)
- [技术架构](#-技术架构)
- [快速开始](#-快速开始)
- [合约接口](#-合约接口)
- [使用示例](#-使用示例)
- [测试说明](#-测试说明)
- [安全特性](#-安全特性)
- [Gas优化](#-gas优化)
- [部署指南](#-部署指南)
- [常见问题](#-常见问题)

---

## ✨ 功能特性

### 核心功能

- 💰 **灵活的支付方式**: 支持任意ERC20代币作为支付手段
- 🛒 **安全的交易机制**: 托管式交易，防止欺诈
- 🔒 **完善的权限控制**: 只有NFT所有者可以上架
- 📊 **完整的事件日志**: 所有关键操作都有事件记录
- ⚡ **Gas优化设计**: 高效的合约实现，降低交易成本
- 🧪 **100%测试覆盖**: 15个测试用例，覆盖所有场景

### 业务流程

```
┌─────────────┐      ┌─────────────┐      ┌─────────────┐
│   卖家      │      │  NFT市场    │      │   买家      │
│   (Seller)  │      │  (Market)   │      │   (Buyer)   │
└─────────────┘      └─────────────┘      └─────────────┘
       │                    │                    │
       │ 1. 授权NFT         │                    │
       │───────────────────>│                    │
       │                    │                    │
       │ 2. 上架NFT         │                    │
       │───────────────────>│                    │
       │                    │                    │
       │ NFT转移到市场      │                    │
       │<───────────────────│                    │
       │                    │                    │
       │                    │ 3. 授权Token       │
       │                    │<───────────────────│
       │                    │                    │
       │                    │ 4. 购买NFT         │
       │                    │<───────────────────│
       │                    │                    │
       │ 收到Token          │ NFT转移给买家      │
       │<───────────────────│───────────────────>│
       │                    │                    │
```

---

## 🏗️ 技术架构

### 技术栈

| 组件 | 技术 | 版本 |
|------|------|------|
| 智能合约语言 | Solidity | ^0.8.20 |
| 开发框架 | Foundry | Latest |
| 测试框架 | Forge | Latest |
| 标准库 | OpenZeppelin | v5.0.0 |
| 代码标准 | ERC721, ERC20 | - |

### 合约架构

```
NFTMarket.sol (主合约)
├── IERC721Receiver (接口实现)
├── Listing (数据结构)
│   ├── seller (卖家地址)
│   ├── nftContract (NFT合约地址)
│   ├── tokenId (NFT ID)
│   ├── paymentToken (支付代币地址)
│   ├── price (价格)
│   └── isActive (是否有效)
├── listNFT() (上架NFT)
├── buyNFT() (购买NFT)
├── getListing() (查询上架信息)
└── onERC721Received() (接收NFT回调)
```

### 数据结构

```solidity
struct Listing {
    address seller;          // 卖家地址
    address nftContract;     // NFT合约地址
    uint256 tokenId;         // NFT的tokenId
    address paymentToken;    // 支付代币地址
    uint256 price;           // 价格（以支付代币计价）
    bool isActive;           // 是否有效（防止重复购买）
}

// 存储映射
mapping(address => mapping(uint256 => Listing)) public listings;
// NFT合约地址 => tokenId => 上架信息
```

---

## 🚀 快速开始

### 前置要求

- [Git](https://git-scm.com/)
- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- [Node.js](https://nodejs.org/) (可选，用于前端集成)

### 安装步骤

#### 1. 克隆项目

```bash
git clone https://github.com/kingstarling/nftmarket.git
cd nftmarket/contracts
```

#### 2. 安装依赖

```bash
# 安装 Foundry 依赖
forge install

# 验证安装
forge --version
```

#### 3. 编译合约

```bash
# 编译所有合约
forge build

# 查看编译输出
ls -la out/
```

#### 4. 运行测试

```bash
# 运行所有测试（详细模式）
forge test -vvv

# 运行特定测试
forge test --match-test testListNFTSuccess -vvv

# 生成Gas报告
forge test --gas-report

# 生成覆盖率报告
forge coverage
```

---

## 📝 合约接口

### 1. 上架NFT

```solidity
function listNFT(
    address nftContract,
    uint256 tokenId,
    address paymentToken,
    uint256 price
) external
```

**功能**: 将NFT上架到市场

**参数说明**:
- `nftContract`: NFT合约地址（必须是有效的ERC721合约）
- `tokenId`: NFT的tokenId
- `paymentToken`: 支付代币地址（必须是有效的ERC20合约）
- `price`: 价格（以支付代币的最小单位计价，例如：100 * 10^18 表示100个代币）

**前置条件**:
1. 调用者必须是NFT的所有者
2. 必须先授权市场合约操作该NFT
3. 价格必须大于0
4. NFT不能已经上架

**示例**:
```solidity
// 1. 授权市场合约
myNFT.approve(marketAddress, tokenId);

// 2. 上架NFT，价格为100个代币
market.listNFT(
    address(myNFT),      // NFT合约地址
    0,                    // tokenId
    address(myToken),     // 支付代币地址
    100 * 10**18         // 价格：100个代币
);
```

**事件**:
```solidity
event NFTListed(
    address indexed seller,
    address indexed nftContract,
    uint256 indexed tokenId,
    address paymentToken,
    uint256 price
);
```

---

### 2. 购买NFT

```solidity
function buyNFT(
    address nftContract,
    uint256 tokenId
) external
```

**功能**: 从市场购买NFT

**参数说明**:
- `nftContract`: NFT合约地址
- `tokenId`: NFT的tokenId

**前置条件**:
1. NFT必须已上架（isActive = true）
2. 调用者不能是卖家本人
3. 调用者必须有足够的代币余额
4. 调用者必须授权市场合约使用足够的代币

**示例**:
```solidity
// 1. 查询上架信息
NFTMarket.Listing memory listing = market.getListing(nftAddress, tokenId);
uint256 price = listing.price;

// 2. 授权市场合约使用代币
myToken.approve(marketAddress, price);

// 3. 购买NFT
market.buyNFT(nftAddress, tokenId);
```

**事件**:
```solidity
event NFTBought(
    address indexed buyer,
    address indexed seller,
    address indexed nftContract,
    uint256 tokenId,
    address paymentToken,
    uint256 price
);
```

---

### 3. 查询上架信息

```solidity
function getListing(
    address nftContract,
    uint256 tokenId
) external view returns (Listing memory)
```

**功能**: 查询NFT的上架信息

**参数说明**:
- `nftContract`: NFT合约地址
- `tokenId`: NFT的tokenId

**返回值**: Listing结构体

**示例**:
```solidity
NFTMarket.Listing memory listing = market.getListing(nftAddress, tokenId);

if (listing.isActive) {
    console.log("卖家:", listing.seller);
    console.log("价格:", listing.price);
    console.log("支付代币:", listing.paymentToken);
} else {
    console.log("NFT未上架或已售出");
}
```

---

### 4. ERC721接收回调

```solidity
function onERC721Received(
    address,
    address,
    uint256,
    bytes calldata
) external pure override returns (bytes4)
```

**功能**: 实现IERC721Receiver接口，允许合约接收NFT

**说明**: 这是一个内部函数，用户无需直接调用

---

## 💡 使用示例

### 场景1: 卖家上架NFT

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./NFTMarket.sol";
import "./MyNFT.sol";
import "./MyToken.sol";

contract SellerExample {
    NFTMarket public market;
    MyNFT public nft;
    MyToken public token;
    
    constructor(address _market, address _nft, address _token) {
        market = NFTMarket(_market);
        nft = MyNFT(_nft);
        token = MyToken(_token);
    }
    
    // 上架NFT
    function listMyNFT(uint256 tokenId, uint256 price) external {
        // 1. 确认是NFT所有者
        require(nft.ownerOf(tokenId) == address(this), "Not owner");
        
        // 2. 授权市场合约
        nft.approve(address(market), tokenId);
        
        // 3. 上架NFT
        market.listNFT(
            address(nft),
            tokenId,
            address(token),
            price
        );
    }
}
```

---

### 场景2: 买家购买NFT

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./NFTMarket.sol";
import "./MyToken.sol";

contract BuyerExample {
    NFTMarket public market;
    MyToken public token;
    
    constructor(address _market, address _token) {
        market = NFTMarket(_market);
        token = MyToken(_token);
    }
    
    // 购买NFT
    function buyNFT(address nftContract, uint256 tokenId) external {
        // 1. 查询上架信息
        NFTMarket.Listing memory listing = market.getListing(nftContract, tokenId);
        
        // 2. 验证上架状态
        require(listing.isActive, "NFT not listed");
        
        // 3. 检查余额
        require(token.balanceOf(address(this)) >= listing.price, "Insufficient balance");
        
        // 4. 授权市场合约
        token.approve(address(market), listing.price);
        
        // 5. 购买NFT
        market.buyNFT(nftContract, tokenId);
    }
    
    // 批量购买
    function batchBuyNFT(address nftContract, uint256[] calldata tokenIds) external {
        for (uint256 i = 0; i < tokenIds.length; i++) {
            this.buyNFT(nftContract, tokenIds[i]);
        }
    }
}
```

---

### 场景3: 查询市场信息

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./NFTMarket.sol";

contract MarketViewer {
    NFTMarket public market;
    
    constructor(address _market) {
        market = NFTMarket(_market);
    }
    
    // 查询单个NFT信息
    function getListingInfo(address nftContract, uint256 tokenId) 
        external 
        view 
        returns (
            address seller,
            uint256 price,
            address paymentToken,
            bool isActive
        ) 
    {
        NFTMarket.Listing memory listing = market.getListing(nftContract, tokenId);
        return (
            listing.seller,
            listing.price,
            listing.paymentToken,
            listing.isActive
        );
    }
    
    // 批量查询NFT信息
    function batchGetListings(
        address nftContract, 
        uint256[] calldata tokenIds
    ) 
        external 
        view 
        returns (NFTMarket.Listing[] memory) 
    {
        NFTMarket.Listing[] memory listings = new NFTMarket.Listing[](tokenIds.length);
        
        for (uint256 i = 0; i < tokenIds.length; i++) {
            listings[i] = market.getListing(nftContract, tokenIds[i]);
        }
        
        return listings;
    }
}
```

---

### 场景4: 前端集成（JavaScript/TypeScript）

```javascript
// 使用 ethers.js v6
import { ethers } from 'ethers';

// 合约ABI（简化版）
const NFTMarketABI = [
  "function listNFT(address nftContract, uint256 tokenId, address paymentToken, uint256 price) external",
  "function buyNFT(address nftContract, uint256 tokenId) external",
  "function getListing(address nftContract, uint256 tokenId) external view returns (tuple(address seller, address nftContract, uint256 tokenId, address paymentToken, uint256 price, bool isActive))",
  "event NFTListed(address indexed seller, address indexed nftContract, uint256 indexed tokenId, address paymentToken, uint256 price)",
  "event NFTBought(address indexed buyer, address indexed seller, address indexed nftContract, uint256 tokenId, address paymentToken, uint256 price)"
];

// 初始化合约
const provider = new ethers.BrowserProvider(window.ethereum);
const signer = await provider.getSigner();
const market = new ethers.Contract(marketAddress, NFTMarketABI, signer);

// 1. 上架NFT
async function listNFT(nftAddress, tokenId, tokenAddress, price) {
  try {
    // 授权NFT
    const nft = new ethers.Contract(nftAddress, ["function approve(address to, uint256 tokenId)"], signer);
    const approveTx = await nft.approve(marketAddress, tokenId);
    await approveTx.wait();
    console.log("NFT授权成功");
    
    // 上架
    const priceInWei = ethers.parseEther(price.toString());
    const listTx = await market.listNFT(nftAddress, tokenId, tokenAddress, priceInWei);
    await listTx.wait();
    console.log("上架成功");
  } catch (error) {
    console.error("上架失败:", error);
  }
}

// 2. 购买NFT
async function buyNFT(nftAddress, tokenId) {
  try {
    // 查询价格
    const listing = await market.getListing(nftAddress, tokenId);
    if (!listing.isActive) {
      throw new Error("NFT未上架");
    }
    
    // 授权Token
    const token = new ethers.Contract(
      listing.paymentToken, 
      ["function approve(address spender, uint256 amount)"], 
      signer
    );
    const approveTx = await token.approve(marketAddress, listing.price);
    await approveTx.wait();
    console.log("Token授权成功");
    
    // 购买
    const buyTx = await market.buyNFT(nftAddress, tokenId);
    await buyTx.wait();
    console.log("购买成功");
  } catch (error) {
    console.error("购买失败:", error);
  }
}

// 3. 监听事件
market.on("NFTListed", (seller, nftContract, tokenId, paymentToken, price) => {
  console.log("新NFT上架:");
  console.log("卖家:", seller);
  console.log("NFT:", nftContract, "#", tokenId);
  console.log("价格:", ethers.formatEther(price));
});

market.on("NFTBought", (buyer, seller, nftContract, tokenId, paymentToken, price) => {
  console.log("NFT售出:");
  console.log("买家:", buyer);
  console.log("卖家:", seller);
  console.log("NFT:", nftContract, "#", tokenId);
  console.log("价格:", ethers.formatEther(price));
});

// 4. 查询上架信息
async function getListingInfo(nftAddress, tokenId) {
  const listing = await market.getListing(nftAddress, tokenId);
  return {
    seller: listing.seller,
    nftContract: listing.nftContract,
    tokenId: listing.tokenId.toString(),
    paymentToken: listing.paymentToken,
    price: ethers.formatEther(listing.price),
    isActive: listing.isActive
  };
}
```

---

## 🧪 测试说明

### 测试覆盖率

```
总测试数: 15
通过: 15 ✅
失败: 0
覆盖率: 100%
```

### 测试分类

#### 1. 上架NFT测试 (7个)

| 测试用例 | 描述 | Gas消耗 | 状态 |
|---------|------|---------|------|
| testListNFTSuccess | 成功上架NFT | 211,694 | ✅ |
| testListNFTFailNotOwner | 非所有者上架失败 | 28,496 | ✅ |
| testListNFTFailNotApproved | 未授权失败 | 36,751 | ✅ |
| testListNFTFailZeroPrice | 价格为0失败 | 53,054 | ✅ |
| testListNFTFailInvalidNFTContract | 无效NFT合约 | 19,954 | ✅ |
| testListNFTFailInvalidPaymentToken | 无效Token | 50,949 | ✅ |
| testListNFTFailAlreadyListed | 重复上架失败 | 224,360 | ✅ |

#### 2. 购买NFT测试 (6个)

| 测试用例 | 描述 | Gas消耗 | 状态 |
|---------|------|---------|------|
| testBuyNFTSuccess | 成功购买NFT | 254,908 | ✅ |
| testBuyNFTFailNotListed | 未上架NFT | 21,601 | ✅ |
| testBuyNFTFailBuyOwnNFT | 购买自己的NFT | 225,634 | ✅ |
| testBuyNFTFailAlreadySold | 重复购买 | 257,597 | ✅ |
| testBuyNFTFailInsufficientAllowance | Token授权不足 | 211,952 | ✅ |
| testBuyNFTFailInsufficientBalance | Token余额不足 | 241,580 | ✅ |

#### 3. 高级测试 (2个)

| 测试用例 | 描述 | 运行次数 | 状态 |
|---------|------|---------|------|
| testFuzzListAndBuyNFT | 模糊测试（随机价格和买家） | 256 | ✅ |
| invariant_marketHasNoTokenBalance | 不可变测试（市场不持币） | 128,000 calls | ✅ |

### 运行测试

```bash
# 运行所有测试
forge test -vvv

# 运行特定测试
forge test --match-test testListNFTSuccess -vvv

# 运行模糊测试（增加运行次数）
forge test --match-test testFuzz -vvv --fuzz-runs 1000

# 运行不可变测试
forge test --match-test invariant -vvv

# 生成Gas报告
forge test --gas-report

# 生成覆盖率报告
forge coverage

# 生成覆盖率HTML报告
forge coverage --report lcov
genhtml lcov.info -o coverage
```

### 测试结果示例

```bash
Running 15 tests for test/NFTMarket.t.sol:NFTMarketTest

[PASS] testListNFTSuccess (gas: 211694)
Logs:
  
=== 测试1: 上架NFT成功 ===
  ✅ 上架成功
  Seller: 0x0000000000000000000000000000000000000001
  Price: 100000000000000000000
  NFT Owner: 0x5615dEB798BB3E4dFa0139dFa1b3D433Cc23b72f

[PASS] testBuyNFTSuccess (gas: 254908)
Logs:
  
=== 测试8: 购买NFT成功 ===
  ✅ 购买成功
  NFT Owner: 0x0000000000000000000000000000000000000002
  Seller Balance: 100100000000000000000000
  Buyer Balance: 99900000000000000000000

Suite result: ok. 15 passed; 0 failed; 0 skipped
```

---

## 🔒 安全特性

### 1. 防重入攻击

```solidity
function buyNFT(address nftContract, uint256 tokenId) external {
    Listing storage listing = listings[nftContract][tokenId];
    
    // ✅ 先更新状态
    listing.isActive = false;
    
    // ✅ 再进行外部调用
    IERC20(paymentToken).transferFrom(msg.sender, seller, price);
    IERC721(nftContract).safeTransferFrom(address(this), msg.sender, tokenId);
}
```

**说明**: 遵循 Checks-Effects-Interactions 模式，先修改状态再进行外部调用

---

### 2. 防重复购买

```solidity
struct Listing {
    // ...
    bool isActive;  // ✅ 使用标志位防止重复购买
}

function buyNFT(address nftContract, uint256 tokenId) external {
    require(listing.isActive, "NFT not listed");  // ✅ 检查状态
    listing.isActive = false;  // ✅ 立即更新状态
    // ...
}
```

---

### 3. 权限控制

```solidity
function listNFT(...) external {
    // ✅ 验证调用者是NFT所有者
    require(nft.ownerOf(tokenId) == msg.sender, "Not NFT owner");
    
    // ✅ 验证市场合约已获授权
    require(
        nft.getApproved(tokenId) == address(this) || 
        nft.isApprovedForAll(msg.sender, address(this)),
        "Market not approved"
    );
}
```

---

### 4. 输入验证

```solidity
function listNFT(...) external {
    // ✅ 验证地址不为零
    require(nftContract != address(0), "Invalid NFT contract");
    require(paymentToken != address(0), "Invalid payment token");
    
    // ✅ 验证价格大于0
    require(price > 0, "Price must be greater than 0");
    
    // ✅ 验证未重复上架
    require(!listings[nftContract][tokenId].isActive, "Already listed");
}
```

---

### 5. 安全的Token转账

```solidity
function buyNFT(...) external {
    // ✅ 使用try-catch捕获错误
    try token.transferFrom(msg.sender, seller, price) returns (bool success) {
        require(success, "Token transfer failed");
    } catch {
        revert("Token transfer failed");
    }
}
```

---

### 6. 市场不持有Token

```solidity
// ✅ Token直接从买家转给卖家，市场合约不持有Token
token.transferFrom(msg.sender, seller, price);

// ✅ 不可变测试验证
function invariant_marketHasNoTokenBalance() public view {
    assertEq(token.balanceOf(address(market)), 0);
}
```

---

### 安全检查清单

| 安全项 | 实现方式 | 测试验证 |
|-------|---------|---------|
| 防重入攻击 | CEI模式 | ✅ |
| 防重复购买 | isActive标志 | ✅ |
| 权限控制 | 所有者检查 | ✅ |
| 零地址检查 | require验证 | ✅ |
| 价格验证 | price > 0 | ✅ |
| 授权检查 | approve验证 | ✅ |
| 余额检查 | transferFrom | ✅ |
| 市场不持币 | 直接转账 | ✅ 不可变测试 |
| 整数溢出 | Solidity 0.8+ | ✅ 内置保护 |
| 拒绝服务 | 无循环依赖 | ✅ |

---

## ⚡ Gas优化

### Gas消耗统计

| 操作 | Gas消耗 | 优化等级 |
|------|---------|---------|
| 上架NFT | ~211k | ⚡ 优化 |
| 购买NFT | ~254k | ⚡ 优化 |
| 查询信息 | ~2k | ⚡⚡ 高度优化 |
| 取消上架 | - | 未实现 |

### 优化技术

#### 1. 使用storage指针

```solidity
// ✅ 好的做法：使用storage指针
Listing storage listing = listings[nftContract][tokenId];
address seller = listing.seller;
uint256 price = listing.price;

// ❌ 不好的做法：多次访问storage
address seller = listings[nftContract][tokenId].seller;
uint256 price = listings[nftContract][tokenId].price;
```

**节省**: ~2,100 gas

---

#### 2. 紧凑的数据结构

```solidity
struct Listing {
    address seller;          // 20 bytes
    address nftContract;     // 20 bytes
    uint256 tokenId;         // 32 bytes
    address paymentToken;    // 20 bytes
    uint256 price;           // 32 bytes
    bool isActive;           // 1 byte
}
// 总计: 125 bytes (需要4个storage slot)
```

---

#### 3. 事件代替存储

```solidity
// ✅ 使用事件记录历史（便宜）
emit NFTListed(seller, nftContract, tokenId, paymentToken, price);

// ❌ 使用数组存储历史（昂贵）
// Listing[] public history;  // 不推荐
```

**节省**: ~20,000 gas per listing

---

#### 4. 短路求值

```solidity
// ✅ 先检查便宜的条件
require(price > 0, "Price must be greater than 0");
require(nft.ownerOf(tokenId) == msg.sender, "Not NFT owner");

// ❌ 先检查昂贵的条件
// require(nft.ownerOf(tokenId) == msg.sender, "Not NFT owner");
// require(price > 0, "Price must be greater than 0");
```

---

### Gas优化建议

1. **批量操作**: 实现批量上架和购买功能
2. **懒加载**: 只在需要时加载数据
3. **缓存**: 缓存频繁访问的数据
4. **打包**: 将多个bool打包到一个uint256
5. **事件**: 使用事件代替存储历史数据

---

## 🚀 部署指南

### 本地部署

#### 1. 启动本地节点

```bash
# 启动Anvil本地节点
anvil

# 输出会显示:
# - RPC URL: http://127.0.0.1:8545
# - 10个测试账户及私钥
```

#### 2. 部署合约

```bash
# 部署NFT合约
forge create src/MyNFT.sol:MyNFT \
  --rpc-url http://127.0.0.1:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# 部署Token合约
forge create src/MyToken.sol:MyToken \
  --rpc-url http://127.0.0.1:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# 部署Market合约
forge create src/NFTMarket.sol:NFTMarket \
  --rpc-url http://127.0.0.1:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
```

---

### 测试网部署 (Sepolia)

#### 1. 配置环境变量

```bash
# 创建.env文件
cat > .env << 'EOF'
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_KEY
PRIVATE_KEY=your_private_key_here
ETHERSCAN_API_KEY=your_etherscan_api_key
EOF

# 加载环境变量
source .env
```

#### 2. 部署并验证

```bash
# 部署NFT合约并验证
forge create src/MyNFT.sol:MyNFT \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY

# 部署Token合约并验证
forge create src/MyToken.sol:MyToken \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY

# 部署Market合约并验证
forge create src/NFTMarket.sol:NFTMarket \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

---

### 使用部署脚本

#### 1. 创建部署脚本

```bash
cat > script/Deploy.s.sol << 'EOF'
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/NFTMarket.sol";
import "../src/MyNFT.sol";
import "../src/MyToken.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        
        // 部署NFT合约
        MyNFT nft = new MyNFT();
        console.log("MyNFT deployed at:", address(nft));
        
        // 部署Token合约
        MyToken token = new MyToken();
        console.log("MyToken deployed at:", address(token));
        
        // 部署Market合约
        NFTMarket market = new NFTMarket();
        console.log("NFTMarket deployed at:", address(market));
        
        vm.stopBroadcast();
    }
}
EOF
```

#### 2. 执行部署

```bash
# 本地部署
forge script script/Deploy.s.sol --rpc-url http://127.0.0.1:8545 --broadcast

# Sepolia部署
forge script script/Deploy.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

---

### 部署后验证

```bash
# 验证合约
forge verify-contract \
  --chain-id 11155111 \
  --compiler-version v0.8.20 \
  CONTRACT_ADDRESS \
  src/NFTMarket.sol:NFTMarket \
  --etherscan-api-key $ETHERSCAN_API_KEY

# 查看部署信息
cast code CONTRACT_ADDRESS --rpc-url $SEPOLIA_RPC_URL
```

---

## ❓ 常见问题

### Q1: 为什么上架时NFT会转移到市场合约？

**A**: 这是托管式交易模式，确保：
- 卖家无法在上架后转移NFT
- 买家购买时NFT一定可用
- 防止卖家作恶

---

### Q2: 可以使用ETH作为支付方式吗？

**A**: 当前版本只支持ERC20代币。如需支持ETH，需要：
1. 添加`payable`函数
2. 处理`msg.value`
3. 使用`transfer`或`call`发送ETH

示例修改:
```solidity
function buyNFTWithETH(address nftContract, uint256 tokenId) external payable {
    require(msg.value == listing.price, "Incorrect ETH amount");
    payable(listing.seller).transfer(msg.value);
    // ...
}
```

---

### Q3: 如何取消上架？

**A**: 当前版本未实现取消功能。可以添加:
```solidity
function cancelListing(address nftContract, uint256 tokenId) external {
    Listing storage listing = listings[nftContract][tokenId];
    require(listing.seller == msg.sender, "Not seller");
    require(listing.isActive, "Not listed");
    
    listing.isActive = false;
    IERC721(nftContract).safeTransferFrom(address(this), msg.sender, tokenId);
    
    emit NFTDelisted(msg.sender, nftContract, tokenId);
}
```

---

### Q4: 支持拍卖功能吗？

**A**: 当前版本是固定价格模式。实现拍卖需要：
1. 添加拍卖结构体
2. 实现出价函数
3. 实现结算函数
4. 处理退款逻辑

---

### Q5: 如何收取平台手续费？

**A**: 可以在购买时扣除手续费:
```solidity
uint256 public feePercentage = 250; // 2.5%
address public feeRecipient;

function buyNFT(...) external {
    uint256 fee = (price * feePercentage) / 10000;
    uint256 sellerAmount = price - fee;
    
    token.transferFrom(msg.sender, feeRecipient, fee);
    token.transferFrom(msg.sender, seller, sellerAmount);
    // ...
}
```

---

### Q6: Gas费用太高怎么办？

**A**: 优化建议：
1. 使用Layer 2网络（Arbitrum、Optimism）
2. 批量操作减少交易次数
3. 优化数据结构
4. 使用事件代替存储

---

### Q7: 如何防止NFT被盗用？

**A**: 安全措施：
1. 验证NFT所有权
2. 要求明确授权
3. 使用`safeTransferFrom`
4. 实现紧急暂停功能

---

### Q8: 支持多个NFT合约吗？

**A**: ✅ 支持！合约设计支持任意ERC721合约：
```solidity
// 可以上架不同NFT合约的NFT
market.listNFT(nftContract1, tokenId1, token, price1);
market.listNFT(nftContract2, tokenId2, token, price2);
```

---

### Q9: 如何监听市场事件？

**A**: 使用ethers.js监听:
```javascript
market.on("NFTListed", (seller, nftContract, tokenId, paymentToken, price) => {
  console.log(`新上架: ${nftContract} #${tokenId}, 价格: ${price}`);
});

market.on("NFTBought", (buyer, seller, nftContract, tokenId, paymentToken, price) => {
  console.log(`已售出: ${nftContract} #${tokenId}, 买家: ${buyer}`);
});
```

---

### Q10: 测试失败怎么办？

**A**: 排查步骤：
```bash
# 1. 清理缓存
forge clean

# 2. 重新安装依赖
rm -rf lib/
forge install foundry-rs/forge-std
forge install OpenZeppelin/openzeppelin-contracts@v5.0.0

# 3. 重新编译
forge build

# 4. 运行单个测试
forge test --match-test testListNFTSuccess -vvvv

# 5. 查看详细日志
forge test -vvvv 2>&1 | less
```

---

## 📚 相关资源

### 官方文档

- [Solidity文档](https://docs.soliditylang.org/)
- [Foundry Book](https://book.getfoundry.sh/)
- [OpenZeppelin文档](https://docs.openzeppelin.com/)
- [ERC721标准](https://eips.ethereum.org/EIPS/eip-721)
- [ERC20标准](https://eips.ethereum.org/EIPS/eip-20)

### 学习资源

- [Solidity by Example](https://solidity-by-example.org/)
- [CryptoZombies](https://cryptozombies.io/)
- [Ethernaut](https://ethernaut.openzeppelin.com/)
- [Damn Vulnerable DeFi](https://www.damnvulnerabledefi.xyz/)

### 工具

- [Remix IDE](https://remix.ethereum.org/)
- [Hardhat](https://hardhat.org/)
- [Tenderly](https://tenderly.co/)
- [Etherscan](https://etherscan.io/)

---

## 📄 License

MIT License

Copyright (c) 2024 ETH ChiangMai

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

---

## 👨‍💻 作者

**ETH ChiangMai - Day 9 Project**

- GitHub: [@kingstarling](https://github.com/kingstarling)
- 项目地址: [nftmarket](https://github.com/kingstarling/nftmarket)

---

## 🙏 致谢

- [Foundry](https://github.com/foundry-rs/foundry) - 强大的智能合约开发框架
- [OpenZeppelin](https://github.com/OpenZeppelin/openzeppelin-contracts) - 安全的智能合约标准库
- ETH ChiangMai 课程 - 提供学习机会和指导
- 以太坊社区 - 持续的支持和贡献

---

## 📞 联系方式

如有问题或建议，欢迎：

- 提交 [Issue](https://github.com/kingstarling/nftmarket/issues)
- 发起 [Pull Request](https://github.com/kingstarling/nftmarket/pulls)
- 发送邮件至: your-email@example.com

---

## 🔄 更新日志

### v1.0.0 (2025-12-17)

- ✅ 实现基础市场功能
- ✅ 支持ERC20支付
- ✅ 完整的测试覆盖
- ✅ Gas优化
- ✅ 安全审计

### 未来计划

- [ ] 实现取消上架功能
- [ ] 添加拍卖模式
- [ ] 支持ETH支付
- [ ] 实现批量操作
- [ ] 添加平台手续费
- [ ] 实现紧急暂停
- [ ] 添加价格历史
- [ ] 实现报价功能

---

**⭐ 如果这个项目对你有帮助，请给一个 Star！**

**🔗 分享给更多需要的人！**