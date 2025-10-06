// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import { console2 } from "forge-std/console2.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract Multisend {
    // Events
    event SuccessfulETHTransfer(address _sender, address payable[] _receivers, uint256[] _amounts);
    event SuccessfulTokenTransfer(address indexed _sender, address[] indexed _receivers, uint256[] _amounts, address _token);

    // Fallback function to receive ETH
    receive() external payable {}

    // sendETH function
    function sendETH(address payable[] calldata _receivers, uint256[] calldata _amounts) public payable {
        require(_receivers.length == _amounts.length, "Multisend: Mismatched array lengths");
        require(msg.value == getTotalAmount(_amounts), "Multisend: Total ETH sent does not match sum of amounts");

        for (uint256 i = 0; i < _receivers.length; i++) {
            (bool success, ) = _receivers[i].call{value: _amounts[i]}("");
            require(success, "Multisend: ETH transfer failed");
        }

        emit SuccessfulETHTransfer(msg.sender, _receivers, _amounts);
    }

    // sendTokens function
    function sendTokens(address[] calldata _receivers, uint256[] calldata _amounts, address _token) public {
        require(_receivers.length == _amounts.length, "Multisend: Mismatched array lengths");

        IERC20 tokenContract = IERC20(_token);

        for (uint256 i = 0; i < _receivers.length; i++) {
            require(tokenContract.transferFrom(msg.sender, _receivers[i], _amounts[i]), "Multisend: Token transfer failed");
        }

        emit SuccessfulTokenTransfer(msg.sender, _receivers, _amounts, _token);
    }

    // Helper function to calculate total amount for ETH transfers
    function getTotalAmount(uint256[] calldata _amounts) internal pure returns (uint256) {
        uint256 total = 0;
        for (uint256 i = 0; i < _amounts.length; i++) {
            total += _amounts[i];
        }
        return total;
    }
}