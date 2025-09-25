// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
import "./priceConvertor.sol";

error NotOwner();

contract FundMe {
    uint256 public constant MINIMUMAMOUNT = 50 * 1e18;

    address[] public funders;
    mapping(address => uint256) public addressToAmountFunded;

    using PriceConvertor for uint256;

    address public immutable i_owner;

    constructor() {
        i_owner = msg.sender;
    } 

    function fund() public payable{
        require(msg.value.getConversionRate() >= MINIMUMAMOUNT, "Didn't send enough!");
        funders.push(msg.sender);
        addressToAmountFunded[msg.sender] = msg.value;
    }

    function withdraw() public onlyOwner {
        // 去掉该句require(owner == msg.sender, "Sender is not owner!");
        for(uint256 index=0; index < funders.length; index++) {
            address funder = funders[index];
            addressToAmountFunded[funder] = 0;
        }
        funders = new address[](0);

        (bool callSuccess,) = payable(msg.sender).call{value: address(this).balance}("");
        require(callSuccess, "Call failed!");
    }

    modifier onlyOwner {
        // require(i_owner == msg.sender, "Sender is not owner!");
        if(i_owner != msg.sender) {
            revert NotOwner();
        }
        _; //下划线代表余下代码
    }

    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }
}