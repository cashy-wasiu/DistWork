# DistWork

A Clarity smart contract for managing a synthetic index representing distributed work infrastructure, collaboration tools, and remote workforce technologies on the Stacks blockchain.

## Overview

DistWork is a decentralized index contract that tracks and manages a weighted basket of components representing various distributed work technologies and platforms. The contract enables transparent price tracking, governance-based rebalancing, and historical value recording for the distributed work technology sector.

## Features

- **Component Management**: Add and manage up to 50 different distributed work technology components
- **Weighted Index**: Each component has a configurable weight (in basis points) for accurate index representation
- **Price Tracking**: Real-time price updates for individual components in micro-STX
- **Historical Values**: Record and retrieve index values at specific block heights
- **Access Control**: Owner-based governance with delegated manager authorization
- **Rebalancing**: Trigger rebalancing events and update component weights
- **Pause Mechanism**: Emergency pause functionality to halt price updates
- **Symbol Lookup**: Efficient component lookup by symbol or ID

## Technical Specifications

### Blockchain Details

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: DistWork

### Constants

- **Max Components**: 50
- **Weight System**: Basis points (1% = 100, 100% = 10000)
- **Price Unit**: Micro-STX

### Data Structures

#### Components Map
Stores component information with the following fields:
- `name`: Component name (string-ascii 50)
- `symbol`: Component symbol (string-ascii 10)
- `weight`: Weight in basis points (uint)
- `price`: Price in micro-STX (uint)
- `active`: Active status (bool)

#### Index Values Map
Historical index values recorded at specific block heights:
- `block-height`: Block number (uint)
- `total-value`: Calculated index value (uint)

#### Authorized Managers Map
Tracks principals authorized to update prices:
- `manager`: Principal address
- `authorized`: Authorization status (bool)

### Error Codes

- `u100`: Owner-only operation
- `u101`: Component not found
- `u102`: Component already exists
- `u103`: Invalid weight (exceeds 10000 basis points)
- `u104`: Invalid price (must be greater than 0)
- `u105`: Unauthorized access
- `u106`: Index is paused
- `u107`: Maximum components limit reached

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed on your system
- Node.js (for testing and deployment scripts)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DistWork
```

2. Navigate to the contract directory:
```bash
cd DistWork_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Adding a Component

Add a new distributed work technology component to the index:

```clarity
(contract-call? .DistWork add-component
  "Slack"
  "SLACK"
  u1500  ;; 15% weight
  u50000000) ;; 50 STX price
```

### Updating Component Price

Update the price of a component (requires owner or authorized manager):

```clarity
(contract-call? .DistWork update-component-price
  u1  ;; component-id
  u55000000) ;; new price: 55 STX
```

### Recording Index Value

Record the current index value at the current block height:

```clarity
(contract-call? .DistWork record-index-value)
```

### Querying Component Information

Get details about a specific component:

```clarity
(contract-call? .DistWork get-component u1)
```

Get component ID by symbol:

```clarity
(contract-call? .DistWork get-component-id-by-symbol "SLACK")
```

### Calculating Index Value

Get the current calculated index value:

```clarity
(contract-call? .DistWork get-index-value)
```

Get historical index value at a specific block:

```clarity
(contract-call? .DistWork get-index-value-at-block u12345)
```

## Contract Functions Documentation

### Public Functions

#### add-component
```clarity
(add-component (name (string-ascii 50)) (symbol (string-ascii 10)) (weight uint) (price uint))
```
Adds a new component to the index. Only callable by contract owner.

**Parameters:**
- `name`: Component name
- `symbol`: Component ticker symbol
- `weight`: Weight in basis points (0-10000)
- `price`: Price in micro-STX (must be > 0)

**Returns:** `(ok uint)` with the new component ID

---

#### update-component-weight
```clarity
(update-component-weight (component-id uint) (new-weight uint))
```
Updates the weight of an existing component. Only callable by contract owner.

**Parameters:**
- `component-id`: ID of the component to update
- `new-weight`: New weight in basis points (0-10000)

**Returns:** `(ok bool)`

---

#### update-component-price
```clarity
(update-component-price (component-id uint) (new-price uint))
```
Updates the price of a component. Callable by owner or authorized managers when index is not paused.

**Parameters:**
- `component-id`: ID of the component to update
- `new-price`: New price in micro-STX (must be > 0)

**Returns:** `(ok bool)`

---

#### toggle-component-status
```clarity
(toggle-component-status (component-id uint))
```
Toggles the active status of a component. Only callable by contract owner.

**Parameters:**
- `component-id`: ID of the component to toggle

**Returns:** `(ok bool)` with the new status

---

#### record-index-value
```clarity
(record-index-value)
```
Records the current index value at the current block height. Callable by owner or authorized managers.

**Returns:** `(ok uint)` with the calculated total value

---

#### authorize-manager
```clarity
(authorize-manager (manager principal))
```
Authorizes a principal to update component prices. Only callable by contract owner.

**Parameters:**
- `manager`: Principal address to authorize

**Returns:** `(ok bool)`

---

#### revoke-manager
```clarity
(revoke-manager (manager principal))
```
Revokes manager authorization. Only callable by contract owner.

**Parameters:**
- `manager`: Principal address to revoke

**Returns:** `(ok bool)`

---

#### set-index-paused
```clarity
(set-index-paused (paused bool))
```
Pauses or unpauses the index. Only callable by contract owner.

**Parameters:**
- `paused`: Boolean to set pause state

**Returns:** `(ok bool)`

---

#### trigger-rebalance
```clarity
(trigger-rebalance)
```
Triggers a rebalance event and records the current block height. Only callable by contract owner.

**Returns:** `(ok bool)`

---

### Read-Only Functions

#### get-component
```clarity
(get-component (component-id uint))
```
Retrieves component details by ID.

**Returns:** `(ok (optional {...}))` with component data

---

#### get-component-id-by-symbol
```clarity
(get-component-id-by-symbol (symbol (string-ascii 10)))
```
Retrieves component ID by symbol.

**Returns:** `(ok (optional {...}))` with component ID

---

#### get-total-components
```clarity
(get-total-components)
```
Returns the total number of components in the index.

**Returns:** `(ok uint)`

---

#### get-index-name
```clarity
(get-index-name)
```
Returns the index name.

**Returns:** `(ok (string-ascii 50))`

---

#### get-index-symbol
```clarity
(get-index-symbol)
```
Returns the index symbol.

**Returns:** `(ok (string-ascii 10))`

---

#### get-index-paused
```clarity
(get-index-paused)
```
Returns whether the index is currently paused.

**Returns:** `(ok bool)`

---

#### get-last-rebalance-block
```clarity
(get-last-rebalance-block)
```
Returns the block height of the last rebalance event.

**Returns:** `(ok uint)`

---

#### get-index-value-at-block
```clarity
(get-index-value-at-block (block uint))
```
Retrieves recorded index value at a specific block height.

**Returns:** `(ok (optional {...}))` with total value

---

#### is-authorized-manager
```clarity
(is-authorized-manager (manager principal))
```
Checks if a principal is an authorized manager.

**Returns:** `bool`

---

#### calculate-index-value
```clarity
(calculate-index-value)
```
Returns the most recently recorded index value.

**Returns:** `(ok (optional {...}))`

---

#### get-contract-owner
```clarity
(get-contract-owner)
```
Returns the contract owner principal.

**Returns:** `(ok principal)`

---

#### get-index-value
```clarity
(get-index-value)
```
Calculates and returns the current index value based on all active components.

**Returns:** `(ok uint)`

---

## Deployment Guide

### Local Development (Clarinet)

1. Start a local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .DistWork get-index-name)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet contracts check-deployment --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify the contract on a Stacks explorer

### Post-Deployment Steps

After deployment, the contract owner should:

1. Add initial components to the index
2. Set appropriate weights for each component
3. Authorize trusted price feed managers
4. Record the initial index value
5. Set up automated price update mechanisms

## Security Notes

### Access Control

- **Contract Owner**: Has full control over component management, rebalancing, and manager authorization
- **Authorized Managers**: Can update component prices and record index values when the index is not paused
- **Public Users**: Can only read data from the contract

### Best Practices

1. **Owner Key Security**: The contract owner key controls all governance functions. Use a hardware wallet or multisig for production deployments.

2. **Manager Authorization**: Only authorize trusted principals as managers for price updates. Regularly audit authorized managers.

3. **Price Update Validation**: Always validate price data from external sources before updating on-chain.

4. **Weight Validation**: Ensure component weights are properly balanced and sum appropriately for the index strategy.

5. **Pause Mechanism**: Use the pause functionality during emergencies or when suspicious activity is detected.

6. **Component Limits**: The contract supports a maximum of 50 components. Plan index composition carefully.

7. **Historical Data**: Index values are recorded at specific blocks. Ensure regular recording for accurate historical tracking.

### Known Considerations

- Price updates require active management; consider implementing automated price oracle integrations
- The index value calculation iterates through all possible component IDs (1-50); inactive components are skipped but iteration occurs
- Component removal is not supported; components can only be deactivated using `toggle-component-status`
- Rebalancing requires manual weight updates for each component

### Audit Recommendations

Before mainnet deployment, consider:

- Professional smart contract audit
- Comprehensive test coverage for all functions
- Integration testing with price feed systems
- Gas cost analysis for index value calculations
- Stress testing with maximum component scenarios

## License

This project is licensed under the terms specified in the LICENSE file.

## Contributing

Contributions are welcome! Please submit pull requests or open issues for bugs and feature requests.

## Support

For questions or support, please open an issue in the project repository.

---

**Version:** 1.0.0
**Last Updated:** 2024
**Contract Address:** Deploy to obtain address
