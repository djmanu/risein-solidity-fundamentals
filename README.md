# Rise In – Solidity Fundamentals

Homework tasks and final project of the [Rise In Solidity Fundamentals](https://www.risein.com/courses/solidity-fundamentals) course.

## Contents

| File | Task |
| --- | --- |
| [`contracts/tasks/Task1_Counter.sol`](contracts/tasks/Task1_Counter.sol) | **Task 1** – Counter contract with a new query function `get_description()` |
| [`contracts/tasks/Task2_ProposalStruct.sol`](contracts/tasks/Task2_ProposalStruct.sol) | **Task 2** – `Proposal` struct extended with a `title` field |
| [`contracts/tasks/Task3_CreateWithTitle.sol`](contracts/tasks/Task3_CreateWithTitle.sol) | **Task 3** – `create()` takes the title as a parameter |
| [`contracts/tasks/Task4_CustomStateLogic.sol`](contracts/tasks/Task4_CustomStateLogic.sol) | **Task 4** – own logic for the current state of a proposal |
| [`contracts/ProposalContract.sol`](contracts/ProposalContract.sol) | **Final project** – complete, tested `ProposalContract` |
| [`test/ProposalContract.test.js`](test/ProposalContract.test.js) | Hardhat tests |

## ProposalContract

The owner creates a proposal with a **title**, a **description** and a vote limit (`total_vote_to_end`).
Every other address can vote once per proposal:

| `choice` | meaning |
| --- | --- |
| `0` | pass (abstain) |
| `1` | approve |
| `2` | reject |

The proposal closes automatically once the vote limit is reached, or when the owner calls `terminateProposal()`.

### Own state logic (Task 4)

The course version counts pass votes as half a reject vote (`approve > reject + ceil(pass / 2)`).
This version uses a **60 % supermajority with a 50 % quorum** instead:

- **Pass votes are abstentions**: they count towards participation, not for or against.
- **Quorum**: at least 50 % of `total_vote_to_end` must have voted before a proposal can succeed.
- **Supermajority**: approve votes must be at least 60 % of the decisive votes (`approve + reject`).
- A proposal without a single approve vote always fails.

### Further changes compared to the course version

- `vote()` reverts on invalid choices instead of silently recording the voter.
- `create()` reverts while another proposal is still active, and for a vote limit of 0.
- `terminateProposal()` also resets the voter list, so voters can vote on the next proposal.
- Clearer revert messages (e.g. "Address has already voted").

## Deployment

The final contract is deployed on the **Ethereum Sepolia** testnet:

- Contract address: `0x5e691296177a3437ef0c2b57534b0FC4eA82225d`
- Etherscan: https://sepolia.etherscan.io/address/0x5e691296177a3437ef0c2b57534b0FC4eA82225d
- Deployed with Remix IDE (Solidity 0.8.18) from the course wallet `0x2CbCC8E70Bd75F82F2Ae277573f0a9b9c5D0A24f`

## Run locally

```bash
npm install
npx hardhat test
```

Compiler: Solidity `0.8.18`.
