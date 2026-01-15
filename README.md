A blockchain-based platform for recording, verifying, and tracking livestock vaccinations to ensure transparency and trust between sellers and buyers in the agricultural marketplace.

## Overview

This smart contract system provides an immutable record-keeping solution for animal health documentation. Veterinarians, farm owners, and livestock buyers can access verified vaccination histories, ensuring compliance with health standards and building confidence in livestock transactions.

## Key Features

### Veterinarian Management
- Register licensed veterinarians with credentials
- Maintain authorized practitioner registry
- Enable credential verification for vaccine administration

### Animal Registration
- Unique identification system for livestock
- Owner assignment and tracking
- Species and breed documentation
- Birth date recording

### Vaccination Records
- Comprehensive vaccine administration logging
- Timestamp verification
- Batch number tracking
- Next dose scheduling
- Historical vaccination timeline

### Verification System
- Proof of vaccination for buyers
- Query capabilities by animal ID
- Veterinarian validation
- Expiration tracking

### Ownership Transfer
- Update animal ownership records
- Maintain vaccination history through transfers
- Enable new owner verification access

## Smart Contract Functions

### Administrative Functions
- `register-veterinarian` - Add licensed vets to the system
- `remove-veterinarian` - Revoke veterinarian access
- `register-animal` - Add livestock to tracking system
- `transfer-animal-ownership` - Update ownership records

### Veterinarian Functions
- `administer-vaccine` - Record new vaccination
- `schedule-booster` - Set next dose reminders

### Query Functions
- `get-animal-info` - Retrieve livestock details
- `get-vaccination-record` - Access specific vaccine record
- `get-animal-vaccination-count` - Total doses administered
- `is-veterinarian-authorized` - Check vet credentials
- `check-vaccination-status` - Verify current protection status

## Use Cases

1. **Livestock Sales**: Buyers verify vaccination history before purchase
2. **Export Compliance**: Prove required vaccinations for international transport
3. **Health Audits**: Regulatory bodies verify farm compliance
4. **Insurance Claims**: Provide vaccination proof for livestock insurance
5. **Breeding Programs**: Track genetic lines with health histories

## Technical Architecture

Built on the Stacks blockchain using Clarity smart contracts, ensuring:
- Immutable record storage
- Transparent verification
- Decentralized trust
- Low-cost transactions
- Global accessibility

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js environment
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
cd livestock-vaccine-tracker

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Data Privacy

- Animal IDs use abstract identifiers
- Owner information stored as principal addresses
- Veterinarian credentials verified on-chain
- Historical records remain immutable

## Future Enhancements

- Multi-vaccine scheduling optimization
- Geographic disease outbreak tracking
- Integration with physical RFID tags
- Mobile app for field recording
- Automated regulatory reporting

## License

MIT License - See LICENSE file for details

## Support

For questions or issues, please open a GitHub issue or contact the development team.
