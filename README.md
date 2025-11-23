# Parenteral Nutrition Compounding

A blockchain-based clinical nutrition platform that manages Total Parenteral Nutrition (TPN) formulation calculations, sterile solution preparation, and comprehensive nutritional support for critically ill patients through transparent and auditable smart contracts.

## Overview

This system provides a decentralized solution for managing TPN compounding operations, ensuring accurate formulation calculations, sterile preparation protocols, calculation verification, detailed documentation, and patient safety throughout the nutritional support process.

## Features

### TPN Formulation Calculation
- Calculate macronutrient requirements (proteins, carbohydrates, lipids)
- Determine micronutrient and electrolyte needs
- Adjust for patient-specific metabolic conditions
- Generate complete formulation specifications

### Sterile Solution Preparation
- Track preparation protocols and aseptic techniques
- Document preparation environment conditions
- Record compounding pharmacist credentials
- Maintain preparation timestamps and batch numbers

### Calculation Verification
- Independent pharmacist verification system
- Double-check all calculations before preparation
- Flag discrepancies and out-of-range values
- Ensure formulation safety and accuracy

### Preparation Documentation
- Comprehensive preparation records
- Ingredient batch tracking and expiration dates
- Equipment sterilization verification
- Quality control checkpoints

### Nutritional Support Tracking
- Monitor patient outcomes and tolerance
- Track administration schedules and rates
- Document adverse events and adjustments
- Long-term nutritional support history

## Smart Contract Architecture

### Core Functions
- `create-patient-profile`: Register patient nutritional needs
- `calculate-tpn-formulation`: Generate TPN formulas
- `verify-calculation`: Independent verification process
- `prepare-solution`: Document sterile preparation
- `record-administration`: Track TPN administration
- `document-outcome`: Record patient outcomes
- `flag-adverse-event`: Report complications
- `adjust-formulation`: Modify based on patient response

### Data Structures
- Patient profiles with metabolic parameters
- TPN formulations with complete ingredient lists
- Verification records with pharmacist signatures
- Preparation logs with sterile technique documentation
- Administration records with infusion parameters
- Outcome tracking with tolerance assessments

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js and npm
- Stacks wallet for testing
- Understanding of clinical nutrition principles

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Parenteral-nutrition-compounding

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Run Clarinet console
clarinet console

# Deploy to testnet
clarinet deploy --testnet
```

## Usage Examples

### Create Patient Profile
```clarity
(contract-call? .tpn-compounder create-patient-profile 
    patient-id 
    weight 
    metabolic-rate 
    conditions)
```

### Calculate TPN Formulation
```clarity
(contract-call? .tpn-compounder calculate-tpn-formulation 
    patient-id 
    duration 
    caloric-needs 
    protein-requirements)
```

### Verify Calculation
```clarity
(contract-call? .tpn-compounder verify-calculation 
    formulation-id 
    verifying-pharmacist 
    verification-status)
```

## Security Considerations

- Pharmacist credential verification required
- Independent calculation verification mandatory
- Time-stamped audit trails for all actions
- Immutable preparation records
- Patient privacy protection
- Multi-signature approval for high-risk formulations

## Clinical Safety Features

- Automated range checking for all ingredients
- Alerts for incompatible combinations
- Osmolarity calculations and warnings
- Stability verification for formulations
- Expiration tracking for prepared solutions
- Administration rate safety checks

## Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test -- tpn-compounder.test.ts

# Check contract syntax
clarinet check
```

## Project Structure

```
Parenteral-nutrition-compounding/
├── contracts/
│   └── tpn-compounder.clar
├── tests/
│   └── tpn-compounder.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Regulatory Compliance

- Follows USP <797> sterile compounding standards
- Compliant with clinical nutrition guidelines
- Maintains records per regulatory requirements
- Supports quality assurance audits

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## License

MIT License

## Contact

For questions or support, please open an issue in the repository.

## Disclaimer

This system is for demonstration purposes. Any production deployment must comply with healthcare regulations and undergo appropriate validation and certification.

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.
