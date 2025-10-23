// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

library PresaleHelpers {
    function calcTokensForWei(uint256 weiAmount, uint256 priceWei, uint8 decimals) internal pure returns (uint256) {
        return (weiAmount * (10 ** decimals)) / priceWei;
    }
}
