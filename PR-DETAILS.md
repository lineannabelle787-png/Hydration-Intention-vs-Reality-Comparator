## Overview

This PR introduces a comprehensive hydration tracking system for the Stacks blockchain, implementing two interconnected smart contracts that monitor and analyze human hydration behaviors through a humorous yet practical lens.

## Motivation

Modern life presents a paradox: we set ambitious hydration goals but consistently forget to drink water. Meanwhile, our houseplants often receive more consistent watering than we do. This system addresses both problems by providing blockchain-based tracking and accountability for human hydration habits.

## Changes

### New Smart Contracts

#### 1. cup-proximity-activation-model.clar (323 lines)

A sophisticated contract that correlates drinking frequency with environmental factors:

**Core Features:**
- User registration with customizable daily hydration goals (500ml - 10L)
- Real-time water consumption logging with timestamp tracking
- Proximity-based analysis linking water bottle distance to consumption rates
- Meme density correlation (environmental distraction tracking)
- Daily achievement tracking and intention vs reality gap calculation
- Comprehensive statistics and reporting functions

**Data Structures:**
- `user-profiles`: Stores individual hydration data and preferences
- `consumption-log`: Detailed record of each drinking event
- `proximity-history`: Distance tracking between users and water sources
- `daily-stats`: Performance metrics aggregated by day

**Key Functions:**
- `register-user`: Initialize user account with hydration goals
- `log-consumption`: Record water intake events (max 2L per entry)
- `update-proximity`: Track water bottle distance (max 100m)
- `get-intention-gap`: Calculate goal vs actual consumption difference
- `get-hydration-stats`: Retrieve comprehensive performance metrics

#### 2. plant-vs-human-thirst-confusion-resolver.clar (416 lines)

Ensures humans maintain hydration parity with their plants:

**Core Features:**
- Dual registry system for humans and plants
- Watering event tracking for both entity types
- Confusion detection when plants receive 3x more water than humans
- Automated reminder system for under-hydrated humans
- Comparative analysis and balance scoring
- Period-based statistics (7-day cycles)

**Data Structures:**
- `human-registry`: Individual human hydration profiles
- `plant-registry`: Plant watering records by owner and name
- `watering-events`: Unified log of all watering activities
- `confusion-log`: Records of detected hydration imbalances
- `comparative-stats`: Human vs plant water consumption analysis

**Key Functions:**
- `register-human`: Create human tracking profile
- `register-plant`: Add plant to monitoring system
- `water-human`: Log human water consumption
- `water-plant`: Record plant watering event
- `check-confusion-status`: Detect hydration imbalances
- `get-comparative-report`: Generate comparison analytics

### Configuration Updates

**Clarinet.toml:**
- Added both contract definitions with proper configuration
- Configured for Devnet, Testnet, and Mainnet deployment

**package.json:**
- TypeScript testing framework integration
- Vitest configuration for contract testing

## Technical Implementation

### Safety Features

- Input validation on all public functions
- Safe arithmetic operations to prevent overflow
- Proper error handling with descriptive error codes
- Access control for privileged operations (contract owner only)

### Error Codes

**cup-proximity-activation-model:**
- `u100`: Owner-only operation attempted by non-owner
- `u101`: User not registered
- `u102`: User already registered
- `u103`: Invalid amount (out of acceptable range)
- `u104`: Invalid proximity (exceeds maximum distance)
- `u105`: Requested data not found

**plant-vs-human-thirst-confusion-resolver:**
- `u200`: Owner-only operation attempted by non-owner
- `u201`: Record not found
- `u202`: Entity already exists
- `u203`: Invalid water amount
- `u204`: Invalid plant name format
- `u205`: Confusion not detected
- `u206`: No plants registered
- `u207`: Human not registered

### Data Integrity

- All block heights use `stacks-block-height` for consistency
- Counters initialized to zero for new users
- Default values provided for optional data retrieval
- Map-based storage for efficient lookups

## Testing

Both contracts have been validated using `clarinet check`:
- ✔ Syntax validation passed
- ✔ Type checking passed
- ⚠ Minor warnings for untrusted input (expected for user-provided strings)

### Test Coverage

Test files generated for both contracts:
- `tests/cup-proximity-activation-model.test.ts`
- `tests/plant-vs-human-thirst-confusion-resolver.test.ts`

## Usage Examples

### Setting Up Hydration Tracking

```clarity
;; Register as a user with 2L daily goal
(contract-call? .cup-proximity-activation-model register-user u2000)

;; Log drinking 250ml
(contract-call? .cup-proximity-activation-model log-consumption u250)

;; Update water bottle distance (50cm away)
(contract-call? .cup-proximity-activation-model update-proximity u50)
```

### Plant vs Human Tracking

```clarity
;; Register as human
(contract-call? .plant-vs-human-thirst-confusion-resolver register-human)

;; Add a plant
(contract-call? .plant-vs-human-thirst-confusion-resolver register-plant "Fern" "Boston-Fern")

;; Water yourself
(contract-call? .plant-vs-human-thirst-confusion-resolver water-human u300)

;; Water your plant
(contract-call? .plant-vs-human-thirst-confusion-resolver water-plant "Fern" u200)

;; Check if you're neglecting yourself
(contract-call? .plant-vs-human-thirst-confusion-resolver check-confusion-status tx-sender)
```

## Performance Considerations

- Efficient map-based storage with O(1) lookups
- Minimal on-chain computation
- Optimized data structures to reduce transaction costs
- Read-only functions for data retrieval (no gas cost)

## Security Considerations

- No cross-contract calls (isolated operation)
- No trait dependencies (reduced attack surface)
- Input sanitization on all user inputs
- Range validation for numeric inputs
- Length validation for string inputs

## Future Enhancements

Potential improvements for future iterations:
- NFT rewards for consistent hydration
- Social features (hydration challenges, leaderboards)
- Integration with IoT smart water bottles
- Mobile app integration via API
- Advanced analytics and ML-based recommendations
- Multi-user plant care sharing

## Breaking Changes

None - this is the initial implementation.

## Documentation

Comprehensive documentation provided in:
- `README.md`: Project overview, setup instructions, and usage guide
- Inline code comments: Function-level documentation
- This PR description: Technical implementation details

## Deployment Plan

1. **Devnet Testing**: Deploy to local Clarinet console for validation
2. **Testnet Deployment**: Public testnet deployment for community testing
3. **Mainnet Deployment**: Production deployment after testnet validation

## Checklist

- [x] Contracts implement all required functionality
- [x] Both contracts exceed 150 lines
- [x] Code is syntactically valid (clarinet check passes)
- [x] Error handling implemented
- [x] Input validation on all public functions
- [x] Read-only functions for data access
- [x] No cross-contract dependencies
- [x] Documentation complete
- [x] Test files generated

## Related Issues

This PR addresses the fundamental problem of hydration tracking on the blockchain, providing a decentralized solution for personal health monitoring.

## Additional Notes

The contracts use a humorous framing (meme density, plant confusion) to make hydration tracking engaging and approachable, while maintaining robust technical implementation suitable for production use.

## Review Focus Areas

- Contract logic correctness
- Error handling completeness
- Gas optimization opportunities
- Security considerations
- Code clarity and maintainability
