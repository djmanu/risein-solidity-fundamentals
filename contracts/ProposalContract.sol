// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/// @title ProposalContract (Rise In - Solidity Fundamentals, final project)
/// @notice The owner creates proposals (title + description + vote limit);
///         every other address can vote once per proposal with
///         0 = pass, 1 = approve, 2 = reject. A proposal ends automatically
///         when `total_vote_to_end` votes are reached, or when the owner
///         terminates it.
/// @dev Differences to the course version:
///      - Proposal has a `title` (Task 2) and `create` takes it (Task 3)
///      - Own state logic: 60 % supermajority + 50 % quorum (Task 4)
///      - Invalid vote choices revert instead of being silently recorded
contract ProposalContract {
    // ****************** Data ***********************

    // Owner
    address owner;

    uint256 private counter;

    uint256 private constant APPROVAL_PERCENT = 60; // required share of approve votes
    uint256 private constant QUORUM_PERCENT = 50;   // required participation

    struct Proposal {
        string title;              // Short title of the proposal
        string description;        // Description of the proposal
        uint256 approve;           // Number of approve votes
        uint256 reject;            // Number of reject votes
        uint256 pass;              // Number of pass votes
        uint256 total_vote_to_end; // When the total votes reach this limit, the proposal ends
        bool current_state;        // Whether the proposal currently passes (true) or fails (false)
        bool is_active;            // Whether others can still vote on the proposal
    }

    mapping(uint256 => Proposal) proposal_history; // Recordings of previous proposals

    address[] private voted_addresses;

    // constructor
    constructor() {
        owner = msg.sender;
        voted_addresses.push(msg.sender);
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only the owner can do this");
        _;
    }

    modifier active() {
        require(proposal_history[counter].is_active == true, "The proposal is not active");
        _;
    }

    modifier newVoter(address _address) {
        require(!isVoted(_address), "Address has already voted");
        _;
    }

    // ****************** Execute Functions ***********************

    function setOwner(address new_owner) external onlyOwner {
        owner = new_owner;
    }

    function create(
        string calldata _title,
        string calldata _description,
        uint256 _total_vote_to_end
    ) external onlyOwner {
        require(_total_vote_to_end > 0, "Vote limit must be greater than zero");
        require(!proposal_history[counter].is_active, "Finish the current proposal first");

        counter += 1;
        proposal_history[counter] = Proposal(_title, _description, 0, 0, 0, _total_vote_to_end, false, true);
    }

    function vote(uint8 choice) external active newVoter(msg.sender) {
        require(choice <= 2, "Choice must be 0 (pass), 1 (approve) or 2 (reject)");

        Proposal storage proposal = proposal_history[counter];
        uint256 total_vote = proposal.approve + proposal.reject + proposal.pass;

        voted_addresses.push(msg.sender);

        if (choice == 1) {
            proposal.approve += 1;
        } else if (choice == 2) {
            proposal.reject += 1;
        } else {
            proposal.pass += 1;
        }
        proposal.current_state = calculateCurrentState();

        if (proposal.total_vote_to_end - total_vote == 1) {
            proposal.is_active = false;
            voted_addresses = [owner];
        }
    }

    function terminateProposal() external onlyOwner active {
        proposal_history[counter].is_active = false;
        voted_addresses = [owner];
    }

    /// @dev Own logic (Task 4), replacing "approve > reject + ceil(pass/2)":
    ///      - pass votes are abstentions; they only count for participation
    ///      - quorum: at least 50 % of total_vote_to_end must have voted
    ///      - approve must be >= 60 % of the decisive votes (approve + reject)
    ///      - without any approve vote the proposal fails
    function calculateCurrentState() private view returns (bool) {
        Proposal storage proposal = proposal_history[counter];

        uint256 decisive = proposal.approve + proposal.reject;
        uint256 participated = decisive + proposal.pass;

        if (participated * 100 < proposal.total_vote_to_end * QUORUM_PERCENT) {
            return false;
        }

        if (proposal.approve == 0) {
            return false;
        }

        return proposal.approve * 100 >= decisive * APPROVAL_PERCENT;
    }

    // ****************** Query Functions ***********************

    function isVoted(address _address) public view returns (bool) {
        for (uint i = 0; i < voted_addresses.length; i++) {
            if (voted_addresses[i] == _address) {
                return true;
            }
        }
        return false;
    }

    function getCurrentProposal() external view returns (Proposal memory) {
        return proposal_history[counter];
    }

    function getProposal(uint256 number) external view returns (Proposal memory) {
        return proposal_history[number];
    }
}
