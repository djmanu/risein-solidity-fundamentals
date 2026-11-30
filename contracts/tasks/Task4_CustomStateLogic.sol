// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

// Task 4: replace the course's state calculation with an own logic.
//
// Course logic: pass votes count as half a reject vote (rounded up);
//               succeeded if approve > reject + ceil(pass / 2).
//
// Own logic ("60 % supermajority with quorum"):
//   * pass votes are abstentions: they do not count for or against,
//     but they do count towards participation.
//   * Quorum: at least half of `total_vote_to_end` must have voted
//     (approve + reject + pass) before a proposal can be successful.
//   * Supermajority: approve votes must be at least 60 % of the
//     decisive votes (approve + reject). A proposal without any
//     approve votes always fails.
contract ProposalContractTask4 {
    uint256 private counter;

    struct Proposal {
        string title;
        string description;
        uint256 approve;
        uint256 reject;
        uint256 pass;
        uint256 total_vote_to_end;
        bool current_state;
        bool is_active;
    }

    mapping(uint256 => Proposal) proposal_history;

    uint256 private constant APPROVAL_PERCENT = 60; // required share of approve votes
    uint256 private constant QUORUM_PERCENT = 50;   // required participation

    // NEW (Task 4): own logic for the current state of the proposal
    function calculateCurrentState() private view returns (bool) {
        Proposal storage proposal = proposal_history[counter];

        uint256 decisive = proposal.approve + proposal.reject;
        uint256 participated = decisive + proposal.pass;

        // Quorum not reached yet -> not (yet) successful
        if (participated * 100 < proposal.total_vote_to_end * QUORUM_PERCENT) {
            return false;
        }

        // Nobody approved -> fails
        if (proposal.approve == 0) {
            return false;
        }

        // approve / (approve + reject) >= 60 %, computed without division
        return proposal.approve * 100 >= decisive * APPROVAL_PERCENT;
    }
}
