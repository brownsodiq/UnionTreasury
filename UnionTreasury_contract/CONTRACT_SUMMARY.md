# UnionTreasury Smart Contract

## Overview
A multi-signature wallet smart contract for managing labor union funds on the Stacks blockchain, requiring multiple union leader approvals for withdrawals and key decisions.

## Key Features

### 1. Multi-Signature Security
- Configurable approval threshold (default: 3 approvals required)
- Only designated union leaders can vote on proposals
- Prevents single-point-of-failure for fund management

### 2. Proposal System
- Leaders create proposals for fund withdrawals
- Each proposal includes:
  - Recipient address
  - Amount to withdraw
  - Description (up to 256 characters)
  - Automatic tracking of approvals
  - Expiry time (1 week / ~1008 blocks)

### 3. Leader Management
- Contract owner can add/remove union leaders
- Minimum 2 leaders required to prevent lockout
- Leader count tracking

### 4. Fund Management
- Secure STX deposits to treasury
- Withdrawals only through approved proposals
- Balance checking to prevent overdrafts

## Public Functions

### Administrative Functions
- `add-leader(new-leader: principal)` - Add a new union leader (owner only)
- `remove-leader(leader: principal)` - Remove a union leader (owner only)
- `set-approval-threshold(new-threshold: uint)` - Update required approvals (owner only)

### Treasury Functions
- `deposit(amount: uint)` - Deposit STX to the treasury (anyone can deposit)
- `create-proposal(recipient, amount, description)` - Create withdrawal proposal (leaders only)
- `approve-proposal(proposal-id)` - Vote to approve a proposal (leaders only)
- `execute-proposal(proposal-id)` - Execute approved proposal (anyone can execute)

### Read-Only Functions
- `is-leader(address)` - Check if address is a leader
- `get-proposal(proposal-id)` - Get proposal details
- `has-voted(proposal-id, voter)` - Check if leader voted on proposal
- `get-approval-threshold()` - Get current approval threshold
- `get-leader-count()` - Get total number of leaders
- `get-next-proposal-id()` - Get next proposal ID
- `get-balance()` - Get contract STX balance

## Security Features

1. **Access Control**: Only leaders can create and vote on proposals
2. **Double-Vote Prevention**: Leaders cannot vote twice on same proposal
3. **Execution Safeguards**: Proposals can only be executed once
4. **Time Limits**: Proposals expire after ~1 week
5. **Balance Checks**: Cannot execute proposals exceeding treasury balance
6. **Minimum Leaders**: At least 2 leaders required to prevent lockout

## Error Codes

- `u100` - Owner only operation
- `u101` - Not a leader
- `u102` - Already a leader
- `u103` - Invalid proposal
- `u104` - Already voted
- `u105` - Proposal expired
- `u106` - Insufficient approvals
- `u107` - Proposal already executed
- `u108` - Insufficient funds
- `u109` - Invalid amount
- `u110` - Minimum leaders required
- `u111` - Invalid threshold

## Typical Workflow

1. Contract owner adds union leaders using `add-leader()`
2. Members deposit funds using `deposit()`
3. Leader creates proposal using `create-proposal()` (auto-approves)
4. Other leaders vote using `approve-proposal()`
5. Once threshold met, anyone executes via `execute-proposal()`
6. Funds transferred to specified recipient

## Contract Status
✅ **Contract successfully compiled and validated**

Warnings present are expected and relate to user input validation (recipient address and description fields), which is intentional design for flexibility.
