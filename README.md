# Utility Bill Analyzer

A blockchain-based smart contract system for analyzing utility bills and providing cost-saving recommendations. Built with Clarity on the Stacks blockchain.

## Overview

The Utility Bill Analyzer helps users track their energy consumption, analyze utility bills, and receive personalized recommendations for reducing costs. This decentralized application ensures data privacy while leveraging blockchain transparency for trusted recommendations.

## Features

### Bill Parser Contract
- **Upload and Parse Bills**: Store utility bill data on-chain with structured information
- **Extract Usage Data**: Parse consumption metrics (kWh, therms, gallons) from bills
- **Cost Tracking**: Record billing periods, amounts, and payment status
- **Historical Data**: Maintain a complete history of utility bills per user

### Savings Advisor Contract
- **Usage Comparison**: Compare individual consumption against regional averages
- **Efficiency Recommendations**: Generate personalized suggestions for reducing energy use
- **Savings Tracking**: Monitor cost reductions over time
- **Upgrade Suggestions**: Recommend efficiency improvements (insulation, appliances, solar, etc.)
- **ROI Analysis**: Calculate potential savings from efficiency upgrades

## Architecture

The system consists of two main smart contracts:

1. **bill-parser.clar**: Handles bill storage, parsing, and data extraction
2. **savings-advisor.clar**: Provides analysis, comparisons, and recommendations

## Smart Contract Features

- **Data Privacy**: User-controlled access to bill data
- **Immutable Records**: Permanent history of consumption and savings
- **No Cross-Contract Dependencies**: Simple, independent contract design
- **Gas Efficient**: Optimized for minimal transaction costs
- **Type Safe**: Leverages Clarity's strong typing system

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v3.4.0 or higher
- [Node.js](https://nodejs.org/) v18 or higher
- [Git](https://git-scm.com/)

### Installation

```bash
# Clone the repository
git clone https://github.com/edetedo92-arch/Utility-Bill-Analyzer.git
cd Utility-Bill-Analyzer

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:coverage
```

### Deployment

```bash
# Deploy to Devnet
clarinet integrate

# Deploy to Testnet
clarinet deploy --testnet

# Deploy to Mainnet
clarinet deploy --mainnet
```

## Usage

### Uploading a Bill

```clarity
(contract-call? .bill-parser upload-bill 
  u202310 ;; billing period (YYYYMM)
  u15000 ;; amount in cents
  u850 ;; usage in kWh
  "electricity"
)
```

### Getting Savings Recommendations

```clarity
(contract-call? .savings-advisor get-recommendations tx-sender)
```

### Comparing Usage

```clarity
(contract-call? .savings-advisor compare-to-average tx-sender u850)
```

## Data Structures

### Bill Record
- `bill-id`: Unique identifier
- `user`: Principal address
- `period`: Billing period (YYYYMM)
- `amount`: Cost in cents
- `usage`: Consumption metric
- `utility-type`: Type of utility (electricity, gas, water)
- `paid`: Payment status
- `timestamp`: Block height

### Recommendation Record
- `user`: Principal address
- `recommendation-type`: Category of suggestion
- `estimated-savings`: Projected monthly savings
- `implementation-cost`: Upfront cost
- `payback-period`: Months to break even
- `priority`: Urgency (high, medium, low)

## Development

### Project Structure

```
Utility-Bill-Analyzer/
├── contracts/
│   ├── bill-parser.clar
│   └── savings-advisor.clar
├── tests/
│   ├── bill-parser.test.ts
│   └── savings-advisor.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Adding a New Contract

```bash
clarinet contract new <contract-name>
```

### Checking Syntax

```bash
clarinet check
```

## Security Considerations

- All bill data is user-owned and access-controlled
- No external dependencies or oracle requirements
- Immutable records prevent data tampering
- Principal-based authentication for all operations

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License.

## Roadmap

- [ ] Add support for multiple utility types (water, gas, solar)
- [ ] Implement machine learning models for better predictions
- [ ] Create web interface for easy bill uploads
- [ ] Add notifications for unusual consumption patterns
- [ ] Integrate with utility provider APIs
- [ ] Build mobile app for bill scanning

## Support

For issues, questions, or contributions, please open an issue on GitHub.

## Acknowledgments

- Built with [Clarinet](https://github.com/hirosystems/clarinet)
- Powered by [Stacks Blockchain](https://www.stacks.co/)
- Developed for the sustainable energy initiative

---

**Made with ♻️ for a more energy-efficient future**
