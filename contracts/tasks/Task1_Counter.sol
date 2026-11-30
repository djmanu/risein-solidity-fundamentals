// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

// Task 1: add a query function that returns the counter's description.
// Everything else stays the same as in the course's Counter contract.
contract CounterContract {
    // Owner of the contract (the deployer)
    address owner;

    // Holds the counter's number and description
    struct Counter {
        uint number;
        string description;
    }

    Counter counter;

    // Only the owner may change the counter
    modifier onlyOwner() {
        require(msg.sender == owner, "Only the owner can increment or decrement the counter");
        _;
    }

    // Runs once on deployment: stores the owner and the initial counter state
    constructor(uint initial_value, string memory description) {
        owner = msg.sender;
        counter = Counter(initial_value, description);
    }

    // ---------- Execute functions (change state, cost gas) ----------

    function increment_counter() external onlyOwner {
        counter.number += 1;
    }

    function decrement_counter() external onlyOwner {
        counter.number -= 1;
    }

    // ---------- Query functions (view, no gas when called off-chain) ----------

    function get_counter_value() external view returns (uint) {
        return counter.number;
    }

    // NEW (Task 1): returns the description field of the counter struct
    function get_description() external view returns (string memory) {
        return counter.description;
    }
}
