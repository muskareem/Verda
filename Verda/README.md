# Verda Smart Contract

**An environmental impact-based token system for green initiatives on the Stacks blockchain**

## Overview

Verda is a decentralized environmental impact tracking and reward system built on the Stacks blockchain. It enables organizations and individuals to mint eco-credits based on their verified environmental impact ratings, creating a transparent and incentivized ecosystem for sustainability initiatives.

## Features

- **Impact-Based Token Minting**: Earn EcoVault Credits (EVC) based on verified environmental impact ratings
- **Tiered Reward System**: Higher impact ratings yield more eco-credits
- **Auditor Certification**: Certified sustainability auditors can assess and update impact ratings
- **Carbon Credit Retirement**: Burn tokens to represent permanent carbon offsetting
- **Transparent Tracking**: Complete history of environmental profiles and carbon offsets
- **Guardian Controls**: Administrative functions for system management

## Token Details

- **Name**: EcoVault Credits
- **Symbol**: EVC
- **Decimals**: 6
- **Type**: SIP-010 Fungible Token
- **Blockchain**: Stacks

## Architecture

### Core Components

1. **Environmental Activists**: Users registered in the system with impact ratings
2. **Sustainability Auditors**: Certified entities that can assess environmental impact
3. **Ecosystem Guardian**: Administrative role with system-wide controls
4. **Eco-Credits**: Fungible tokens representing environmental impact value

### Data Structures

```clarity
;; Environmental Profile
{
  impact-rating: uint,        // Score from 0-100
  total-projects: uint,       // Number of projects assessed
  successful-initiatives: uint, // Number of successful projects
  last-assessment: uint       // Block height of last update
}
```

## Getting Started

### Prerequisites

- Stacks blockchain development environment
- Clarity smart contract knowledge
- Understanding of SIP-010 token standard

### Deployment

1. Deploy the contract to Stacks blockchain
2. The deployer becomes the initial Ecosystem Guardian
3. Configure initial parameters (impact threshold, base rewards)
4. Register initial sustainability auditors

## Usage Guide

### For Environmental Activists

#### 1. Registration
Environmental activists must be registered by the Ecosystem Guardian:

```clarity
(register-eco-activist 'SP1ACTIVIST-ADDRESS u75)
```

#### 2. Claiming Rewards
Once registered with sufficient impact rating:

```clarity
(claim-eco-rewards)
```

**Reward Tiers:**
- Impact Rating ≥ 90: 3x base reward
- Impact Rating ≥ 70: 2x base reward  
- Impact Rating ≥ 50: 1x base reward
- Impact Rating < 50: Cannot claim rewards

#### 3. Transferring Credits
```clarity
(transfer-credits u1000 'SP1SENDER 'SP1RECIPIENT none)
```

#### 4. Retiring Credits (Carbon Offsetting)
```clarity
(retire-credits u500) ;; Burns 500 EVC tokens permanently
```

### For Sustainability Auditors

#### 1. Assessment Updates
Certified auditors can update impact ratings:

```clarity
(assess-environmental-impact 'SP1ACTIVIST u85 true)
```

Parameters:
- `activist`: Principal address to assess
- `new-rating`: Updated impact score (0-100)
- `project-successful`: Boolean indicating project success

### For Ecosystem Guardian

#### 1. Auditor Management
```clarity
;; Certify new auditor
(certify-auditor 'SP1AUDITOR-ADDRESS)

;; Revoke auditor status
(revoke-auditor-status 'SP1AUDITOR-ADDRESS)
```

#### 2. System Configuration
```clarity
;; Update minimum impact threshold for rewards
(set-impact-threshold u60)

;; Update base reward amount
(set-base-rewards u150)
```

## API Reference

### Public Functions

| Function | Description | Access |
|----------|-------------|---------|
| `register-eco-activist` | Register new environmental activist | Guardian Only |
| `certify-auditor` | Certify sustainability auditor | Guardian Only |
| `revoke-auditor-status` | Remove auditor certification | Guardian Only |
| `assess-environmental-impact` | Update impact rating and project stats | Auditors Only |
| `claim-eco-rewards` | Mint eco-credits based on impact rating | Registered Users |
| `transfer-credits` | Transfer EVC tokens | Token Holders |
| `retire-credits` | Burn tokens for carbon offsetting | Token Holders |
| `set-impact-threshold` | Update minimum rating for rewards | Guardian Only |
| `set-base-rewards` | Update base reward amount | Guardian Only |

### Read-Only Functions

| Function | Returns |
|----------|---------|
| `get-impact-rating` | User's current impact rating |
| `get-environmental-profile` | Complete environmental profile |
| `get-offset-history` | Carbon offset history |
| `get-credit-balance` | EVC token balance |
| `get-total-credits-issued` | Total EVC tokens in circulation |
| `get-impact-threshold` | Current minimum impact rating |
| `get-base-rewards` | Current base reward amount |
| `is-certified-auditor` | Check auditor certification status |

### Token Standard Functions

| Function | Returns |
|----------|---------|
| `get-name` | "EcoVault Credits" |
| `get-symbol` | "EVC" |
| `get-decimals` | 6 |
| `get-token-uri` | Token metadata URI |

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u200 | `ERR-GUARDIAN-ONLY` | Function requires guardian privileges |
| u201 | `ERR-LOW-IMPACT-SCORE` | Impact rating below minimum threshold |
| u202 | `ERR-REWARDS-CLAIMED` | Rewards already claimed for this period |
| u203 | `ERR-INVALID-CARBON-OFFSET` | Invalid parameter value |
| u204 | `ERR-ACTIVIST-NOT-REGISTERED` | User not registered in system |
| u205 | `ERR-SUSTAINABILITY-THRESHOLD-UNMET` | Impact rating below reward threshold |

## Security Considerations

- **Guardian Role**: Single point of control - consider multi-sig implementation
- **Auditor Trust**: System relies on certified auditors for accurate assessments
- **Reward Claims**: One-time claim mechanism prevents double-spending
- **Input Validation**: All numeric inputs are validated against reasonable bounds

## Development Roadmap

### Phase 1: Core Functionality ✅
- [x] Basic token implementation
- [x] Impact-based reward system
- [x] Auditor certification system

### Phase 2: Enhanced Features
- [ ] Multi-signature guardian controls
- [ ] Time-based reward periods
- [ ] Project-specific impact tracking
- [ ] Integration with carbon offset registries

### Phase 3: Ecosystem Growth
- [ ] Web3 frontend interface
- [ ] Mobile application
- [ ] Third-party auditor partnerships
- [ ] Cross-chain compatibility

## Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature-name`
3. Commit changes: `git commit -am 'Add feature'`
4. Push to branch: `git push origin feature-name`
5. Submit pull request

## Testing

### Unit Tests
```bash
# Run Clarity unit tests
clarinet test
```

### Integration Tests
```bash
# Test contract deployment and interaction
clarinet integrate