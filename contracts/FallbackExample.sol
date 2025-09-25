// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;
contract FallbackExample {
    uint public num;
    receive() external payable {
        num = 1;
    }
    fallback() external payable {
        num = 2;
    }
}