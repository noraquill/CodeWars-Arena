# Code Wars Arena 🏆

A decentralized programming competition platform built on the Stacks blockchain using Clarity smart contracts. Create coding challenges, submit solutions, and compete for STX bounties with automated verification and trustless prize distribution.

## Overview

Code Wars Arena enables developers to:
- **Create challenges** with STX bounties locked in smart contracts
- **Submit solutions** with cryptographic proof of work
- **Verify winners** through challenge creators or platform administrators
- **Earn rewards** automatically distributed upon successful verification
- **Track statistics** including challenges created, solved, and total earnings

## Features

### 🎯 Challenge Creation
- Set custom bounties in STX tokens
- Include detailed descriptions and difficulty levels
- Store test case hashes for verification
- Automatic bounty locking in the contract

### 💡 Solution Submission
- Submit solution hashes (off-chain code storage)
- Multiple submissions per challenge
- Timestamped submission tracking
- Prevention of duplicate solutions

### ✅ Automated Verification
- Challenge creators verify submissions
- Platform fee (default 5%) automatically deducted
- Instant prize distribution to winners
- Transparent verification history

### 📊 User Statistics
- Challenges created counter
- Challenges solved counter
- Total earnings tracker
- Leaderboard-ready data structure

### 🔒 Security Features
- Owner-only administrative functions
- Challenge creator authorization
- Bounty locking and escrow
- Cancel and refund mechanism for unsolved challenges

## Smart Contract Functions

### Public Functions

#### `create-challenge`
Create a new coding challenge with a bounty.

```clarity
(create-challenge 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (difficulty (string-ascii 20))
  (test-cases-hash (buff 32))
  (bounty uint)
)
```

**Parameters:**
- `title` - Challenge title (max 100 characters)
- `description` - Detailed challenge description (max 500 characters)
- `difficulty` - Difficulty level (e.g., "easy", "medium", "hard")
- `test-cases-hash` - SHA256 hash of test cases for verification
- `bounty` - Amount of STX tokens to lock as prize

**Returns:** Challenge ID

**Example:**
```clarity
(contract-call? .code-wars-arena create-challenge 
  "Fibonacci Sequence" 
  "Write a function that returns the nth Fibonacci number"
  "medium"
  0x1234567890abcdef...
  u1000000) ;; 1 STX = 1,000,000 micro-STX
```

---

#### `submit-solution`
Submit a solution to an active challenge.

```clarity
(submit-solution 
  (challenge-id uint) 
  (solution-hash (buff 32))
)
```

**Parameters:**
- `challenge-id` - The ID of the challenge
- `solution-hash` - SHA256 hash of your solution code

**Returns:** Boolean success

**Example:**
```clarity
(contract-call? .code-wars-arena submit-solution 
  u0 
  0xabcdef1234567890...)
```

---

#### `verify-solution`
Verify a submitted solution (challenge creator or contract owner only).

```clarity
(verify-solution 
  (challenge-id uint) 
  (solver principal) 
  (is-correct bool)
)
```

**Parameters:**
- `challenge-id` - The ID of the challenge
- `solver` - The principal address of the solver
- `is-correct` - Whether the solution passes all tests

**Returns:** Boolean indicating if solution was accepted

**Effects:**
- If correct: Transfers bounty to solver (minus platform fee)
- Closes the challenge
- Updates user statistics

**Example:**
```clarity
(contract-call? .code-wars-arena verify-solution 
  u0 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  true)
```

---

#### `cancel-challenge`
Cancel an unsolved challenge and refund the bounty (creator only).

```clarity
(cancel-challenge (challenge-id uint))
```

**Parameters:**
- `challenge-id` - The ID of the challenge to cancel

**Returns:** Boolean success

**Conditions:**
- Only callable by challenge creator
- Challenge must be active
- Challenge must not have a winner

---

#### `set-platform-fee`
Update the platform fee percentage (contract owner only).

```clarity
(set-platform-fee (new-fee uint))
```

**Parameters:**
- `new-fee` - New fee percentage (max 20%)

**Returns:** Boolean success

---

### Read-Only Functions

#### `get-challenge`
Retrieve challenge details.

```clarity
(get-challenge (challenge-id uint))
```

**Returns:** Challenge data or none

---

#### `get-submission`
Retrieve submission details.

```clarity
(get-submission (challenge-id uint) (solver principal))
```

**Returns:** Submission data or none

---

#### `get-user-stats`
Retrieve user statistics.

```clarity
(get-user-stats (user principal))
```

**Returns:** User stats object with:
- `challenges-created`
- `challenges-solved`
- `total-earned`

---

#### `get-next-challenge-id`
Get the next available challenge ID.

```clarity
(get-next-challenge-id)
```

**Returns:** Next challenge ID (uint)

---

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Function can only be called by contract owner |
| u101 | `err-not-found` | Challenge or submission not found |
| u102 | `err-unauthorized` | Caller is not authorized for this action |
| u103 | `err-already-exists` | Resource already exists |
| u104 | `err-insufficient-funds` | Insufficient STX balance |
| u105 | `err-challenge-closed` | Challenge is no longer active |
| u106 | `err-already-solved` | Challenge already has a winner |
| u107 | (unnamed) | Platform fee exceeds maximum (20%) |

---

## Installation & Deployment

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet with STX tokens

### Setup

1. **Clone or create a new Clarinet project:**
```bash
clarinet new code-wars-arena
cd code-wars-arena
```

2. **Add the contract:**
```bash
# Copy the contract to contracts/CodeWars-Arena.clar
```

3. **Check the contract:**
```bash
clarinet check
```

4. **Run tests:**
```bash
clarinet test
```

5. **Deploy to testnet:**
```bash
clarinet deploy --testnet
```

6. **Deploy to mainnet:**
```bash
clarinet deploy --mainnet
```

---

## Usage Flow

### For Challenge Creators

1. **Create a challenge** with a bounty
2. **Publish test cases** off-chain (website, IPFS, etc.)
3. **Review submissions** as they come in
4. **Verify solutions** against your test cases
5. **Accept winners** - bounty automatically transfers

### For Solvers

1. **Browse active challenges**
2. **Write your solution** in any language
3. **Hash your solution** (SHA256)
4. **Submit solution hash** to the contract
5. **Wait for verification** from challenge creator
6. **Receive bounty** if solution is correct

---

## Architecture

### On-Chain
- Challenge metadata
- Bounty escrow
- Solution hashes
- Verification results
- User statistics
- Prize distribution

### Off-Chain (Recommended)
- Full solution code
- Test cases
- Test runners
- Frontend interface
- IPFS/Arweave for permanent storage

---

## Platform Economics

### Fee Structure
- **Default platform fee:** 5% of bounty
- **Winner receives:** 95% of bounty
- **Platform receives:** 5% for maintenance and development

### Example
- Challenge bounty: 10 STX
- Platform fee: 0.5 STX
- Winner receives: 9.5 STX

---

## Security Considerations

### Best Practices

1. **Test Case Privacy:** Store test case hashes on-chain, full tests off-chain
2. **Solution Privacy:** Submit hashes initially, reveal full code only after verification
3. **Bounty Safety:** Funds are locked in contract escrow, safe from creator withdrawal
4. **Verification Trust:** Only challenge creator or contract owner can verify
5. **Cancel Protection:** Creators can only cancel if no winner exists

### Known Limitations

- **Verification Centralization:** Relies on challenge creator honesty
- **Off-Chain Dependencies:** Full code storage and testing happen off-chain
- **Gas Costs:** Users pay transaction fees for submissions

### Future Improvements

- Multi-signature verification for high-value challenges
- Reputation system for creators and solvers
- Automated test runner integration
- Challenge categories and tags
- Time-based challenge expiration

---

## Example Workflow

```clarity
;; 1. Alice creates a challenge with 10 STX bounty
(contract-call? .code-wars-arena create-challenge
  "Two Sum Problem"
  "Find two numbers that add up to a target"
  "easy"
  0x1a2b3c4d...
  u10000000)
;; Returns: (ok u0) - Challenge ID 0

;; 2. Bob submits a solution
(contract-call? .code-wars-arena submit-solution
  u0
  0x9f8e7d6c...)
;; Returns: (ok true)

;; 3. Alice verifies Bob's solution is correct
(contract-call? .code-wars-arena verify-solution
  u0
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  true)
;; Returns: (ok true)
;; Bob automatically receives 9.5 STX (95% of bounty)
;; Platform receives 0.5 STX (5% fee)

;; 4. Check Bob's stats
(contract-call? .code-wars-arena get-user-stats
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: {challenges-created: u0, challenges-solved: u1, total-earned: u9500000}
```

---

## Testing

Create comprehensive tests in `tests/CodeWars-Arena_test.ts`:

```typescript
import { describe, it, expect } from 'vitest';

describe('Code Wars Arena', () => {
  it('should create a challenge', async () => {
    // Test challenge creation
  });

  it('should submit a solution', async () => {
    // Test solution submission
  });

  it('should verify and award winner', async () => {
    // Test verification and prize distribution
  });

  it('should prevent unauthorized verification', async () => {
    // Test security
  });
});
```

---

## Contributing

Contributions are welcome! Areas for improvement:

- Enhanced verification mechanisms
- Frontend interface development
- Additional test coverage
- Gas optimization
- Feature enhancements

---

## Acknowledgments

Built with:
- [Clarity](https://clarity-lang.org/) - Smart contract language
- [Stacks Blockchain](https://www.stacks.co/) - Bitcoin-secured blockchain
- [Clarinet](https://github.com/hirosystems/clarinet) - Development tool

