// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// minimal erc20 interface
interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);

    function balanceOf(address account) external view returns (uint256);
}

contract TokenVesting {
    // who will receive the tokens
    address public beneficiary;

    // ERC20 token address
    address public token;

    // vesting schedule
    uint256 public start;
    uint256 public duration;
    uint256 public totalAmount;
    uint256 public released;

    constructor(
        address _beneficiary,
        address _token,
        uint256 _start,
        uint256 _duration,
        uint256 _totalAmount
    ) {
        require(_beneficiary != address(0), "Invalid beneficiary address");
        require(_token != address(0), "Invalid token address");
        require(_duration > 0, "Duration must be greater than 0");
        require(_totalAmount > 0, "Total amount must be greater than 0");

        beneficiary = _beneficiary;
        token = _token;
        start = _start;
        duration = _duration;
        totalAmount = _totalAmount;
    }

    // calculate the amount of tokens that have vested
    function vestedAmount() public view returns (uint256) {
        if (block.timestamp < start) {
            return 0;
        } else if (block.timestamp >= start + duration) {
            return totalAmount;
        } else {
            return (totalAmount * (block.timestamp - start)) / duration;
        }
    }

    // release vested tokens to the beneficiary or claim unlocked tokens
    function release() external {
        uint256 vested = vestedAmount();
        uint256 unreleased = vested - released;
        require(unreleased > 0, "No tokens to release");

        released += unreleased;
        require(
            IERC20(token).transfer(beneficiary, unreleased),
            "Token transfer failed"
        );
    }
}
