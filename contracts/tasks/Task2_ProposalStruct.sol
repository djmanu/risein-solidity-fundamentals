// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

// Task 2: extend the Proposal struct with a short `title` (string),
// so proposals can be found without reading the long description.
contract ProposalContractTask2 {
    struct Proposal {
        string title;             // NEW (Task 2): short title of the proposal
        string description;       // Description of the proposal
        uint256 approve;          // Number of approve votes
        uint256 reject;           // Number of reject votes
        uint256 pass;             // Number of pass votes
        uint256 total_vote_to_end; // When the total votes reach this limit, the proposal ends
        bool current_state;       // Whether the proposal currently passes or fails
        bool is_active;           // Whether others can still vote on the proposal
    }

    mapping(uint256 => Proposal) proposal_history; // Recordings of previous proposals
}
