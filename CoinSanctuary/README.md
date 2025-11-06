# CoinSanctuary

A Clarity smart contract for the Stacks blockchain that enables secure digital wealth preservation through individual user sanctuaries.

## Overview

CoinSanctuary provides a decentralized system for users to establish personal "sanctuaries" where they can securely deposit and withdraw STX tokens. Each sanctuary maintains detailed records of all transactions and user profiles, offering transparency and control over preserved wealth.

## Features

- **Personal Sanctuaries**: Each user can establish their own sanctuary with a custom title and description
- **Wealth Preservation**: Deposit STX tokens into your sanctuary for safekeeping
- **Flexible Withdrawals**: Withdraw your preserved wealth at any time
- **Transaction History**: Track cumulative deposits and withdrawals
- **Profile Management**: Update sanctuary profile information
- **Guardian Controls**: Administrative functions for emergency situations
- **Global Statistics**: View total preserved wealth and active sanctuaries

## Contract Architecture

### Constants

- `sanctuary-guardian`: The contract deployer with administrative privileges
- Error codes (u100-u106) for various failure scenarios

### Data Structures

#### Sanctuaries Map
Stores core sanctuary data for each user:
- `reserves`: Current STX balance in the sanctuary
- `cumulative-preserved`: Total STX ever deposited
- `cumulative-released`: Total STX ever withdrawn
- `established-at`: Block height when sanctuary was created
- `last-transaction`: Block height of most recent transaction

#### Sanctuary Profiles Map
Stores user-defined metadata:
- `title`: Sanctuary name (up to 50 ASCII characters)
- `memo`: Description or notes (up to 200 ASCII characters)

### Global Variables

- `active-sanctuaries`: Total number of established sanctuaries
- `total-preserved`: Sum of all STX currently held in all sanctuaries
- `operations-frozen`: Emergency pause flag for all operations

## Public Functions

### User Functions

#### `establish-sanctuary`
```clarity
(establish-sanctuary (title (string-ascii 50)) (memo (string-ascii 200)))
```
Creates a new sanctuary for the caller with custom profile information.

**Parameters:**
- `title`: Name for your sanctuary
- `memo`: Description or purpose of the sanctuary

**Returns:** `(ok true)` on success

**Requirements:**
- Operations must not be frozen
- Caller must not already have a sanctuary

---

#### `preserve-wealth`
```clarity
(preserve-wealth (quantity uint))
```
Deposits STX tokens into your sanctuary.

**Parameters:**
- `quantity`: Amount of STX to deposit (in microSTX)

**Returns:** `(ok quantity)` with the amount deposited

**Requirements:**
- Operations must not be frozen
- Sanctuary must exist for caller
- Quantity must be greater than 0
- Caller must have sufficient STX balance

---

#### `release-wealth`
```clarity
(release-wealth (quantity uint))
```
Withdraws STX tokens from your sanctuary.

**Parameters:**
- `quantity`: Amount of STX to withdraw (in microSTX)

**Returns:** `(ok quantity)` with the amount withdrawn

**Requirements:**
- Operations must not be frozen
- Sanctuary must exist for caller
- Quantity must be greater than 0
- Sanctuary must have sufficient reserves

---

#### `modify-sanctuary-profile`
```clarity
(modify-sanctuary-profile (title (string-ascii 50)) (memo (string-ascii 200)))
```
Updates your sanctuary's profile information.

**Parameters:**
- `title`: New sanctuary name
- `memo`: New description

**Returns:** `(ok true)` on success

**Requirements:**
- Sanctuary must exist for caller

### Administrative Functions

#### `toggle-operations-freeze`
```clarity
(toggle-operations-freeze)
```
Toggles the global operations freeze state. When frozen, no deposits, withdrawals, or sanctuary creations are allowed.

**Returns:** `(ok bool)` with the new freeze state

**Requirements:**
- Caller must be the sanctuary guardian

---

#### `guardian-extraction`
```clarity
(guardian-extraction (quantity uint) (beneficiary principal))
```
Allows the guardian to extract STX from the contract to a specified address.

**Parameters:**
- `quantity`: Amount of STX to extract
- `beneficiary`: Recipient address

**Returns:** `(ok quantity)` with the amount extracted

**Requirements:**
- Caller must be the sanctuary guardian
- Quantity must be greater than 0

## Read-Only Functions

### `get-sanctuary`
```clarity
(get-sanctuary (keeper principal))
```
Retrieves complete sanctuary data for a given principal.

**Returns:** `(optional {...})` with sanctuary details or none

---

### `get-sanctuary-reserves`
```clarity
(get-sanctuary-reserves (keeper principal))
```
Gets the current STX balance in a sanctuary.

**Returns:** `(ok uint)` with reserve amount or error

---

### `get-sanctuary-profile`
```clarity
(get-sanctuary-profile (keeper principal))
```
Retrieves profile information for a sanctuary.

**Returns:** `(optional {...})` with profile data or none

---

### `get-active-sanctuaries`
```clarity
(get-active-sanctuaries)
```
Returns the total number of established sanctuaries.

**Returns:** `(ok uint)`

---

### `get-total-preserved`
```clarity
(get-total-preserved)
```
Returns the total STX currently held across all sanctuaries.

**Returns:** `(ok uint)`

---

### `are-operations-frozen`
```clarity
(are-operations-frozen)
```
Checks if operations are currently frozen.

**Returns:** `(ok bool)`

---

### `get-sanctuary-guardian`
```clarity
(get-sanctuary-guardian)
```
Returns the address of the sanctuary guardian.

**Returns:** `(ok principal)`

## Error Codes

| Code | Name | Description |
|------|------|-------------|
| u100 | `err-guardian-only` | Operation requires guardian privileges |
| u101 | `err-inadequate-reserves` | Insufficient balance for withdrawal |
| u102 | `err-invalid-quantity` | Quantity must be greater than zero |
| u103 | `err-sanctuary-absent` | Sanctuary does not exist for this address |
| u104 | `err-transaction-failed` | STX transfer failed |
| u105 | `err-sanctuary-exists` | Sanctuary already exists for this address |
| u106 | `err-forbidden` | Operations are currently frozen |

## Usage Examples

### Establishing a Sanctuary
```clarity
(contract-call? .coinsanctuary establish-sanctuary 
    "My Savings Vault" 
    "Long-term wealth preservation for future goals")
```

### Depositing STX
```clarity
;; Deposit 100 STX (100000000 microSTX)
(contract-call? .coinsanctuary preserve-wealth u100000000)
```

### Withdrawing STX
```clarity
;; Withdraw 50 STX (50000000 microSTX)
(contract-call? .coinsanctuary release-wealth u50000000)
```

### Checking Your Balance
```clarity
(contract-call? .coinsanctuary get-sanctuary-reserves tx-sender)
```

## Security Considerations

### User Security
- Users maintain full control of their sanctuaries
- Only the sanctuary owner can deposit or withdraw from their sanctuary
- All transactions are recorded on-chain for transparency

### Administrative Powers
- The guardian can freeze operations in emergency situations
- The guardian can extract funds from the contract (use with caution)
- Guardian is set at deployment and cannot be changed

### Best Practices
1. Always verify transaction quantities before confirming
2. Keep track of your cumulative deposits and withdrawals
3. Regularly check your sanctuary reserves
4. Be aware that the guardian has extraction capabilities

## Development

### Prerequisites
- Clarity CLI or Clarinet for testing and deployment
- Stacks wallet for interaction

### Testing
Test all functions thoroughly before deployment:
1. Sanctuary creation
2. Multiple deposits and withdrawals
3. Profile updates
4. Edge cases (zero amounts, insufficient funds)
5. Guardian functions

### Deployment
1. Deploy contract to Stacks blockchain
2. Note the contract address and guardian address
3. Verify all functions work as expected on testnet
4. Deploy to mainnet when ready