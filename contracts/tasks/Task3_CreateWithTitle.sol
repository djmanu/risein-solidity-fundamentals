// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

// Task 3: the create function also takes the title as a parameter
// and creates the proposal accordingly.
contract ProposalContractTask3 {
    uint256 private counter;

    struct Proposal {
        string title;             // Short title of the proposal (Task 2)
        string description;       // Description of the proposal
        uint256 approve;          // Number of approve votes
        uint256 reject;           // Number of reject votes
        uint256 pass;             // Number of pass votes
        uint256 total_vote_to_end; // When the total votes reach this limit, the proposal ends
        bool current_state;       // Whether the proposal currently passes or fails
        bool is_active;           // Whether others can still vote on the proposal
    }

    mapping(uint256 => Proposal) proposal_history; // Recordings of previous proposals

    // NEW (Task 3): `_title` parameter, stored as the first field of the struct
    function create(
        string calldata _title,
        string calldata _description,
        uint256 _total_vote_to_end
    ) external {
        counter += 1;
        proposal_history[counter] = Proposal(_title, _description, 0, 0, 0, _total_vote_to_end, false, true);
    }
}
