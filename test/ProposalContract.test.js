const { expect } = require("chai");
const { ethers } = require("hardhat");

const PASS = 0, APPROVE = 1, REJECT = 2;

describe("ProposalContract (final project)", function () {
  let contract, owner, voters;

  beforeEach(async function () {
    [owner, ...voters] = await ethers.getSigners();
    contract = await ethers.deployContract("ProposalContract");
  });

  it("creates a proposal with title, description and vote limit", async function () {
    await contract.create("Pizza Friday", "Order pizza for the team every Friday", 5);
    const p = await contract.getCurrentProposal();
    expect(p.title).to.equal("Pizza Friday");
    expect(p.description).to.equal("Order pizza for the team every Friday");
    expect(p.total_vote_to_end).to.equal(5n);
    expect(p.is_active).to.equal(true);
    expect(p.current_state).to.equal(false);
  });

  it("only lets the owner create proposals", async function () {
    await expect(contract.connect(voters[0]).create("t", "d", 3))
      .to.be.revertedWith("Only the owner can do this");
  });

  it("rejects a second proposal while one is active", async function () {
    await contract.create("A", "first", 3);
    await expect(contract.create("B", "second", 3))
      .to.be.revertedWith("Finish the current proposal first");
  });

  it("lets every address vote only once and the owner not at all", async function () {
    await contract.create("t", "d", 5);
    await contract.connect(voters[0]).vote(APPROVE);
    await expect(contract.connect(voters[0]).vote(REJECT)).to.be.revertedWith("Address has already voted");
    await expect(contract.vote(APPROVE)).to.be.revertedWith("Address has already voted");
  });

  it("reverts on an invalid choice", async function () {
    await contract.create("t", "d", 5);
    await expect(contract.connect(voters[0]).vote(3)).to.be.reverted;
  });

  it("is not successful before the 50 % quorum is reached", async function () {
    await contract.create("t", "d", 10);
    for (let i = 0; i < 4; i++) await contract.connect(voters[i]).vote(APPROVE);
    expect((await contract.getCurrentProposal()).current_state).to.equal(false); // 4/10 voted
    await contract.connect(voters[4]).vote(APPROVE);
    expect((await contract.getCurrentProposal()).current_state).to.equal(true);  // 5/10 voted
  });

  it("needs a 60 % supermajority of approve vs. reject (pass = abstain)", async function () {
    await contract.create("t", "d", 6);
    // 3 approve, 2 reject -> 60 % -> succeeded
    for (let i = 0; i < 3; i++) await contract.connect(voters[i]).vote(APPROVE);
    for (let i = 3; i < 5; i++) await contract.connect(voters[i]).vote(REJECT);
    expect((await contract.getCurrentProposal()).current_state).to.equal(true);
    // + 1 pass does not change the ratio
    await contract.connect(voters[5]).vote(PASS);
    const p = await contract.getCurrentProposal();
    expect(p.current_state).to.equal(true);
    expect(p.is_active).to.equal(false); // vote limit reached
  });

  it("fails below 60 % and fails with only pass votes", async function () {
    await contract.create("t", "d", 5);
    await contract.connect(voters[0]).vote(APPROVE);
    await contract.connect(voters[1]).vote(REJECT);
    await contract.connect(voters[2]).vote(PASS); // 50 % approve -> fail
    expect((await contract.getCurrentProposal()).current_state).to.equal(false);

    await contract.connect(voters[3]).vote(PASS);
    await contract.connect(voters[4]).vote(PASS);
    expect((await contract.getCurrentProposal()).is_active).to.equal(false);

    await contract.create("only pass", "d", 2);
    await contract.connect(voters[0]).vote(PASS);
    await contract.connect(voters[1]).vote(PASS);
    expect((await contract.getProposal(2)).current_state).to.equal(false);
  });

  it("ends the proposal at the vote limit and resets the voter list", async function () {
    await contract.create("t", "d", 2);
    await contract.connect(voters[0]).vote(APPROVE);
    await contract.connect(voters[1]).vote(APPROVE);
    expect((await contract.getCurrentProposal()).is_active).to.equal(false);
    await expect(contract.connect(voters[2]).vote(APPROVE)).to.be.revertedWith("The proposal is not active");
    expect(await contract.isVoted(voters[0].address)).to.equal(false);

    await contract.create("second", "d", 2);
    await contract.connect(voters[0]).vote(REJECT); // same voter may vote on the new proposal
    expect((await contract.getProposal(2)).reject).to.equal(1n);
    expect((await contract.getProposal(1)).approve).to.equal(2n);
  });

  it("lets the owner terminate and transfer ownership", async function () {
    await contract.create("t", "d", 5);
    await expect(contract.connect(voters[0]).terminateProposal()).to.be.revertedWith("Only the owner can do this");
    await contract.terminateProposal();
    expect((await contract.getCurrentProposal()).is_active).to.equal(false);

    await contract.setOwner(voters[0].address);
    await expect(contract.create("t", "d", 3)).to.be.revertedWith("Only the owner can do this");
    await contract.connect(voters[0]).create("new owner", "d", 3);
    expect((await contract.getCurrentProposal()).title).to.equal("new owner");
  });
});

describe("Task 1 - CounterContract", function () {
  it("returns the description and still counts", async function () {
    const [, other] = await ethers.getSigners();
    const c = await ethers.deployContract("CounterContract", [10, "My first counter"]);
    expect(await c.get_description()).to.equal("My first counter");
    await c.increment_counter();
    expect(await c.get_counter_value()).to.equal(11n);
    await c.decrement_counter();
    expect(await c.get_counter_value()).to.equal(10n);
    await expect(c.connect(other).increment_counter()).to.be.reverted;
  });
});

describe("Task 3 - create with title", function () {
  it("deploys and accepts a title", async function () {
    const c = await ethers.deployContract("ProposalContractTask3");
    await expect(c.create("Title", "Description", 3)).not.to.be.reverted;
  });
});
