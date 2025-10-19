# UnionTreasury

A secure multi-signature wallet smart contract for labor union funds built on the Stacks blockchain using Clarity. UnionTreasury requires multiple union leader approvals for fund withdrawals and important treasury decisions, ensuring democratic governance and financial accountability.

## Overview

UnionTreasury provides a transparent and secure mechanism for managing union funds with built-in checks and balances. All spending proposals must receive approval from multiple designated union leaders before execution, preventing unilateral fund access and promoting collective decision-making.

## Features

- **Multi-Signature Approval System**: Configurable approval threshold requiring multiple leader signatures for fund withdrawals
- **Democratic Governance**: Only designated union leaders can create and approve spending proposals
- **Proposal-Based Spending**: All fund withdrawals must go through a formal proposal process with detailed descriptions
- **Auto-Approval for Proposers**: Proposal creators automatically approve their own proposals, streamlining the process
- **Time-Limited Proposals**: Proposals expire after approximately 1 week (1008 blocks) to maintain relevance
- **Transparent Vote Tracking**: Complete visibility into who has voted on each proposal
- **Flexible Leader Management**: Contract owner can add or remove union leaders as organizational needs change
- **Adjustable Thresholds**: Approval requirements can be modified to match organizational policies
- **Secure Fund Deposits**: Any address can deposit STX tokens to the treasury
- **Balance Verification**: Built-in checks ensure sufficient funds before proposal execution
- **Prevention of Double-Voting**: Leaders can only vote once per proposal
- **Execution Protection**: Proposals cannot be executed multiple times

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Token**: STX (Stacks native token)
- **Default Approval Threshold**: 3 leaders
- **Proposal Expiry**: 1008 blocks (approximately 1 week at 10 minutes per block)
- **Minimum Leaders**: 2 (to ensure multi-signature functionality)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (optional, for testing and deployment scripts)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd UnionTreasury
```

2. Navigate to the contract directory:
```bash
cd UnionTreasury_contract
```

3. Verify the installation:
```bash
clarinet --version
```

4. Check the contract:
```bash
clarinet check
```

## Usage Examples

### Depositing Funds

Any user can deposit STX tokens to the treasury:

```clarity
;; Deposit 1000 microSTX to the treasury
(contract-call? .UnionTreasury deposit u1000000)
```

### Creating a Spending Proposal

Only union leaders can create proposals:

```clarity
;; Create a proposal to send 500 STX to a recipient
(contract-call? .UnionTreasury create-proposal
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; recipient
    u500000000                                    ;; amount in microSTX
    "Union event catering expenses"               ;; description
)
```

### Approving a Proposal

Other union leaders approve the proposal:

```clarity
;; Leader approves proposal with ID 0
(contract-call? .UnionTreasury approve-proposal u0)
```

### Executing an Approved Proposal

Once the approval threshold is met, anyone can execute:

```clarity
;; Execute proposal with ID 0
(contract-call? .UnionTreasury execute-proposal u0)
```

### Checking Proposal Status

```clarity
;; Get details of proposal 0
(contract-call? .UnionTreasury get-proposal u0)

;; Check if a leader has voted
(contract-call? .UnionTreasury has-voted u0 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### `add-leader (new-leader principal)`
Adds a new union leader to the system.
- **Permissions**: Contract owner only
- **Parameters**:
  - `new-leader`: Principal address of the new leader
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-owner-only (u100)`: Caller is not the contract owner
  - `err-already-leader (u102)`: Address is already a leader

#### `remove-leader (leader principal)`
Removes a union leader from the system.
- **Permissions**: Contract owner only
- **Parameters**:
  - `leader`: Principal address of the leader to remove
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-owner-only (u100)`: Caller is not the contract owner
  - `err-not-leader (u101)`: Address is not a leader
  - `err-minimum-leaders (u110)`: Cannot reduce leaders below minimum (2)

#### `set-approval-threshold (new-threshold uint)`
Updates the number of approvals required for proposal execution.
- **Permissions**: Contract owner only
- **Parameters**:
  - `new-threshold`: New approval threshold (must be > 0 and <= leader count)
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-owner-only (u100)`: Caller is not the contract owner
  - `err-invalid-threshold (u111)`: Threshold is invalid

#### `deposit (amount uint)`
Deposits STX tokens into the treasury.
- **Permissions**: Anyone
- **Parameters**:
  - `amount`: Amount of microSTX to deposit
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-invalid-amount (u109)`: Amount must be greater than 0

#### `create-proposal (recipient principal) (amount uint) (description (string-ascii 256))`
Creates a new spending proposal. The proposer automatically approves it.
- **Permissions**: Union leaders only
- **Parameters**:
  - `recipient`: Address to receive the funds
  - `amount`: Amount of microSTX to send
  - `description`: Description of the proposal (max 256 characters)
- **Returns**: `(ok proposal-id)` on success
- **Errors**:
  - `err-not-leader (u101)`: Caller is not a union leader
  - `err-invalid-amount (u109)`: Amount must be greater than 0

#### `approve-proposal (proposal-id uint)`
Approves a spending proposal.
- **Permissions**: Union leaders only
- **Parameters**:
  - `proposal-id`: ID of the proposal to approve
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-not-leader (u101)`: Caller is not a union leader
  - `err-invalid-proposal (u103)`: Proposal does not exist
  - `err-already-voted (u104)`: Leader has already voted on this proposal
  - `err-proposal-already-executed (u107)`: Proposal has already been executed
  - `err-proposal-expired (u105)`: Proposal has expired

#### `execute-proposal (proposal-id uint)`
Executes an approved proposal, transferring funds to the recipient.
- **Permissions**: Anyone (if proposal meets requirements)
- **Parameters**:
  - `proposal-id`: ID of the proposal to execute
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-invalid-proposal (u103)`: Proposal does not exist
  - `err-proposal-already-executed (u107)`: Proposal has already been executed
  - `err-insufficient-approvals (u106)`: Not enough leaders have approved
  - `err-proposal-expired (u105)`: Proposal has expired
  - `err-insufficient-funds (u108)`: Treasury has insufficient balance

### Read-Only Functions

#### `is-leader (address principal)`
Checks if an address is a union leader.
- **Returns**: `true` if the address is a leader, `false` otherwise

#### `get-proposal (proposal-id uint)`
Retrieves the details of a proposal.
- **Returns**: Proposal object or `none` if not found
  - `proposer`: Address that created the proposal
  - `recipient`: Address to receive funds
  - `amount`: Amount in microSTX
  - `description`: Proposal description
  - `approval-count`: Number of approvals received
  - `executed`: Whether the proposal has been executed
  - `created-at`: Block height when created

#### `has-voted (proposal-id uint) (voter principal)`
Checks if a leader has voted on a specific proposal.
- **Returns**: `true` if the leader has voted, `false` otherwise

#### `get-approval-threshold`
Gets the current approval threshold.
- **Returns**: `(ok threshold)` - Current number of approvals required

#### `get-leader-count`
Gets the total number of union leaders.
- **Returns**: `(ok count)` - Total number of leaders

#### `get-next-proposal-id`
Gets the ID that will be assigned to the next proposal.
- **Returns**: `(ok id)` - Next proposal ID

#### `get-balance`
Gets the current STX balance of the treasury.
- **Returns**: `(ok balance)` - Treasury balance in microSTX

## Deployment Guide

### Local Deployment (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .UnionTreasury get-balance)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

5. Verify the contract on the Stacks explorer

## Security Notes

### Best Practices

1. **Leader Management**: Carefully vet all union leaders before adding them. Leaders have significant control over treasury funds.

2. **Approval Threshold**: Set an appropriate approval threshold based on your union's size and governance structure. A higher threshold provides more security but may slow decision-making.

3. **Minimum Leaders**: The contract enforces a minimum of 2 leaders to maintain multi-signature functionality. Never reduce below this threshold.

4. **Proposal Descriptions**: Always provide clear, detailed descriptions for proposals to ensure transparency and accountability.

5. **Time Sensitivity**: Proposals expire after 1008 blocks (~1 week). Ensure timely review and approval of important proposals.

6. **Balance Monitoring**: Regularly check the treasury balance to ensure sufficient funds for approved proposals.

7. **Owner Privileges**: The contract owner has elevated privileges (adding/removing leaders, changing threshold). Secure the owner's private key with extreme care.

### Security Considerations

- **Immutable Once Deployed**: Smart contracts on Stacks cannot be modified after deployment. Thoroughly test before mainnet deployment.

- **No Proposal Cancellation**: Once created, proposals cannot be cancelled, only allowed to expire.

- **Execution by Anyone**: Any address can execute an approved proposal. This is intentional for transparency but means approved proposals will be executed.

- **Single Transfer Per Proposal**: Each proposal can only be executed once, preventing double-spending.

- **Block Time Variability**: Proposal expiry is based on block height. Actual time may vary based on network conditions.

### Audit Recommendations

Before deploying to mainnet with significant funds:
- Conduct a professional security audit
- Perform comprehensive testing on testnet
- Review all edge cases and error conditions
- Test with various approval threshold configurations
- Verify proper access controls for all functions

## Error Codes Reference

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation requires contract owner privileges |
| u101 | err-not-leader | Operation requires union leader privileges |
| u102 | err-already-leader | Address is already a union leader |
| u103 | err-invalid-proposal | Proposal ID does not exist |
| u104 | err-already-voted | Leader has already voted on this proposal |
| u105 | err-proposal-expired | Proposal has exceeded the expiry time limit |
| u106 | err-insufficient-approvals | Not enough leaders have approved the proposal |
| u107 | err-proposal-already-executed | Proposal has already been executed |
| u108 | err-insufficient-funds | Treasury has insufficient balance for the proposal |
| u109 | err-invalid-amount | Amount must be greater than zero |
| u110 | err-minimum-leaders | Cannot reduce leaders below minimum required |
| u111 | err-invalid-threshold | Approval threshold is invalid |

## Contributing

Contributions are welcome! Please follow these guidelines:
- Write clear, well-documented code
- Add tests for new functionality
- Follow Clarity best practices
- Update documentation as needed

## License

This project is provided as-is for use by labor unions and similar organizations requiring multi-signature treasury management.

## Support

For questions, issues, or feature requests, please open an issue in the project repository.

## Acknowledgments

Built with Clarity on the Stacks blockchain, leveraging the security and transparency of Bitcoin-anchored smart contracts.
