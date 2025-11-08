# Hydration Intention vs Reality Comparator

## Overview

The **Hydration Intention vs Reality Comparator** is a blockchain-based smart contract system built with Clarity for the Stacks blockchain. This project tracks the tragic arc from ambitious hydration goals ("gallon a day") to the harsh reality of forgetting your water bottle for hours.

## Description

Tracks the tragic arc from 'gallon a day' to 'sipped once, forgot for hours'. This system provides a humorous yet practical approach to monitoring hydration habits through decentralized smart contracts.

## Smart Contracts

### 1. cup-proximity-activation-model

This contract correlates drinking frequency with distance to water bottle and meme density. It tracks:

- **User hydration intentions**: Daily water intake goals set by users
- **Actual consumption tracking**: Real-time logging of water consumption events
- **Proximity metrics**: Distance measurements between users and their water containers
- **Meme density correlation**: Environmental meme exposure impact on hydration behavior
- **Statistical analysis**: Comparative analysis between intention and reality

**Key Features:**
- Set and update daily hydration goals
- Log water consumption events with timestamps
- Track water bottle proximity in real-time
- Calculate intention vs reality gaps
- Generate hydration performance metrics

### 2. plant-vs-human-thirst-confusion-resolver

This contract ensures the fern isn't the only one getting watered this week. It manages:

- **Dual tracking system**: Monitors both plant and human hydration needs
- **Confusion detection**: Identifies when plants receive more water than humans
- **Reminder system**: Sends alerts when human hydration falls below plant care frequency
- **Priority management**: Balances watering schedules between flora and humans
- **Historical records**: Maintains logs of all watering events

**Key Features:**
- Register plants and humans in the system
- Log watering events for both entities
- Compare hydration frequencies
- Detect and resolve confusion scenarios
- Generate comparative reports

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet unit tests with Vitest

## Project Structure

```
Hydration-Intention-vs-Reality-Comparator/
├── contracts/
│   ├── cup-proximity-activation-model.clar
│   └── plant-vs-human-thirst-confusion-resolver.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Hydration-Intention-vs-Reality-Comparator
```

2. Install dependencies:
```bash
npm install
```

### Development

1. Check contract syntax:
```bash
clarinet check
```

2. Run tests:
```bash
clarinet test
```

3. Start Clarinet console:
```bash
clarinet console
```

## Usage

### Setting Hydration Goals

Users can set their daily hydration intentions through the cup-proximity-activation-model contract:

```clarity
(contract-call? .cup-proximity-activation-model set-daily-goal u2000)
```

### Logging Water Consumption

Track actual water intake:

```clarity
(contract-call? .cup-proximity-activation-model log-consumption u250)
```

### Registering Plants and Humans

Use the plant-vs-human-thirst-confusion-resolver contract:

```clarity
(contract-call? .plant-vs-human-thirst-confusion-resolver register-human)
(contract-call? .plant-vs-human-thirst-confusion-resolver register-plant "Fern")
```

### Tracking Watering Events

```clarity
(contract-call? .plant-vs-human-thirst-confusion-resolver water-plant "Fern" u500)
(contract-call? .plant-vs-human-thirst-confusion-resolver water-human u300)
```

## Contract Functions

### cup-proximity-activation-model

- `set-daily-goal`: Set personal hydration target
- `log-consumption`: Record water intake
- `update-proximity`: Update water bottle distance
- `get-intention-gap`: Calculate goal vs actual difference
- `get-hydration-stats`: Retrieve performance metrics

### plant-vs-human-thirst-confusion-resolver

- `register-human`: Add human to tracking system
- `register-plant`: Add plant to monitoring
- `water-human`: Log human water consumption
- `water-plant`: Log plant watering event
- `check-confusion-status`: Detect watering imbalances
- `get-comparative-report`: Generate comparison data

## Testing

Run the comprehensive test suite:

```bash
clarinet test
```

Tests cover:
- Contract deployment
- Function execution
- Edge cases
- Error handling
- State management

## Deployment

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:

```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`
2. Deploy to mainnet:

```bash
clarinet deploy --mainnet
```

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## Security Considerations

- All contracts use safe math operations
- Input validation on all public functions
- Access control for sensitive operations
- No cross-contract dependencies to minimize attack surface

## Future Enhancements

- Integration with IoT water bottles
- Mobile app for real-time tracking
- Gamification with NFT rewards
- Social features for hydration challenges
- AI-powered hydration recommendations

## License

MIT License - See LICENSE file for details

## Contact

For questions or support, please open an issue on GitHub.

## Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Hiro Systems for Clarinet development tools
- The Clarity language community

---

**Remember**: Your plants shouldn't be better hydrated than you are! 🌱💧
