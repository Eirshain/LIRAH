// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract Lirah is ERC20, Ownable {
    mapping(address => bool) public isLimitExempt;
    mapping(address => bool) public isAllowedPair;
    bool public tradingOpen = false;

    constructor() ERC20("LIRAH", "LIRAH") Ownable(msg.sender) {
        _mint(msg.sender, 2_000_000_000 * 10 ** decimals()); // 2B supply
        isLimitExempt[msg.sender] = true; // deployer exempt from restrictions
    }

    /// @notice Opens trading for everyone
    function openTrading() external onlyOwner {
        tradingOpen = true;
    }

    /// @notice Sets an address as an allowed liquidity pair (e.g., PancakeSwap pair)
    function setAllowedPair(address pair, bool allowed) external onlyOwner {
        isAllowedPair[pair] = allowed;
    }

    /// @notice Updates trading status and exempt status for a specific address
    function updateLimits(bool enableTrading, address exemptAddr, bool exemptStatus) external onlyOwner {
        tradingOpen = enableTrading;
        isLimitExempt[exemptAddr] = exemptStatus;
    }

    /// @dev Override ERC20 transfer logic to block trades before tradingOpen is true
    function _update(address from, address to, uint256 amount) internal override {
        if (
            from == address(0) || // minting
            isLimitExempt[from] || 
            isLimitExempt[to]
        ) {
            super._update(from, to, amount);
            return;
        }

        require(tradingOpen, "Trading not open yet");

        // Ensure at least one side is an allowed pair if restrictions are in place
        if (!isAllowedPair[from] && !isAllowedPair[to]) {
            revert("Only allowed pairs or exempt addresses can trade before full opening");
        }

        super._update(from, to, amount);
    }
}