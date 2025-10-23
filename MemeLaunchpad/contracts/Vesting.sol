// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./interfaces/IERC20Minimal.sol";

contract Vesting {
    IERC20Minimal public token;
    address public beneficiary;
    uint256 public start;
    uint256 public duration;
    uint256 public released;

    constructor(address _token, address _beneficiary, uint256 _start, uint256 _duration) {
        token = IERC20Minimal(_token);
        beneficiary = _beneficiary;
        start = _start;
        duration = _duration;
    }

    function releasable() public view returns (uint256) {
        uint256 total = 0; // not track total in this minimal example
        if(block.timestamp < start) return 0;
        uint256 elapsed = block.timestamp - start;
        if(elapsed >= duration) return total - released;
        return (total * elapsed / duration) - released;
    }

    function release() external {
        uint256 amount = releasable();
        released += amount;
        token.transferFrom(address(this), beneficiary, amount);
    }
}
