// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./interfaces/IERC20Minimal.sol";

/// @title MemeLaunchpad - simple presale + vesting helper
contract MemeLaunchpad {
    address public owner;
    IERC20Minimal public token;
    uint256 public priceWei; // price per token (wei per token unit with decimals of token)
    uint256 public hardCap;
    uint256 public softCap;
    uint256 public raised;
    uint256 public startTime;
    uint256 public endTime;
    bool public finalized;

    mapping(address => uint256) public contributions;
    address[] public contributors;

    event Bought(address indexed buyer, uint256 amount, uint256 value);
    event Finalized(uint256 raised, bool success);

    modifier onlyOwner() {
        require(msg.sender == owner, "owner");
        _;
    }

    constructor(address _token, uint256 _priceWei, uint256 _start, uint256 _end, uint256 _hardCap, uint256 _softCap) {
        owner = msg.sender;
        token = IERC20Minimal(_token);
        priceWei = _priceWei;
        startTime = _start;
        endTime = _end;
        hardCap = _hardCap;
        softCap = _softCap;
    }

    receive() external payable {
        buy();
    }

    function buy() public payable {
        require(block.timestamp >= startTime && block.timestamp <= endTime, "not active");
        require(msg.value > 0, "zero");
        require(raised + msg.value <= hardCap, "hardcap");
        uint256 tokens = (msg.value * (10 ** token.decimals())) / priceWei;
        // record contribution
        if(contributions[msg.sender] == 0) contributors.push(msg.sender);
        contributions[msg.sender] += msg.value;
        raised += msg.value;
        emit Bought(msg.sender, tokens, msg.value);
    }

    // owner finalizes: if success distribute tokens proportionally, else enable refunds
    function finalize() external onlyOwner {
        require(!finalized, "done");
        finalized = true;
        bool success = raised >= softCap;
        if(success) {
            // transfer tokens from owner to this contract must have been approved earlier
            for(uint256 i=0;i<contributors.length;i++) {
                address user = contributors[i];
                uint256 paid = contributions[user];
                uint256 tokens = (paid * (10 ** token.decimals())) / priceWei;
                token.transferFrom(owner, user, tokens);
            }
        }
        emit Finalized(raised, success);
    }

    // refund if not finalized or failed
    function refund() external {
        require(finalized, "not finalized");
        require(raised < softCap, "must have failed");
        uint256 paid = contributions[msg.sender];
        require(paid > 0, "no contribution");
        contributions[msg.sender] = 0;
        payable(msg.sender).transfer(paid);
    }
}
