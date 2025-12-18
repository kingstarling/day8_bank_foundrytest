// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.7;

contract Bank {
    
    // 管理员地址
    address public owner;
    
    // 记录每个地址的存款金额
    mapping(address => uint256) public balances;
    
    // 存款前3名
    address[3] public top3;
    
    // 构造函数：部署时设置管理员
    constructor() {
        owner = msg.sender;
    }
    
    // 存款函数
    function deposit() public payable {
        require(msg.value > 0, "Must send ETH");
        
        // 记录存款
        balances[msg.sender] += msg.value;
        
        // 更新前3名
        updateTop3(msg.sender);
    }
    
    // 更新前3名
    function updateTop3(address user) private {
        // 检查能否进入前3名
        for (uint256 i = 0; i < 3; i++) {
            // 如果位置是空的，或者用户存款更多
            if (top3[i] == address(0) || balances[user] > balances[top3[i]]) {
                // 后面的往后挪
                if (i < 2) {
                    top3[2] = top3[1];
                    if (i < 1) {
                        top3[1] = top3[0];
                    }
                }
                // 插入当前用户
                top3[i] = user;
                break;
            }
        }
    }
    
    // 管理员提款
    function withdraw() public {
        require(msg.sender == owner, "Only owner");
        
        uint256 amount = address(this).balance;
        (bool success, ) = owner.call{value: amount}("");
        require(success, "Transfer failed");
    }
    
    // 接收直接转账
    receive() external payable {
        deposit();
    }
}

