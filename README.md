# Multi-Token ERC1155 Smart Contract

A professional implementation of an ERC1155 multi-token smart contract with advanced features including voucher-based minting, batch operations, and role-based access control.

## Features

- **Multi-Token Support**: Gold (ID: 0), Silver (ID: 1), Bronze (ID: 2) tokens
- **Voucher System**: Secure off-chain signature verification for token minting
- **Batch Operations**: Efficient batch minting and burning capabilities
- **Access Control**: Role-based permissions with authorized signers
- **Pausable**: Emergency pause/unpause functionality
- **Comprehensive Testing**: Full test coverage with Foundry
- **Gas Optimized**: Efficient contract design for cost-effective operations

## Contract Overview

The `SimpleERC1155` contract extends OpenZeppelin's ERC1155 implementation with:

- **Initial Supply**: 1000 tokens of each type minted to deployer
- **Voucher Redemption**: Off-chain signed vouchers for secure token distribution
- **Signer Management**: Add/remove authorized signers for voucher validation
- **Metadata Support**: Configurable base URI for token metadata
- **Event Logging**: Comprehensive event emission for transparency

## Quick Start

### Prerequisites

- [Foundry](https://getfoundry.sh/) installed
- Node.js and npm (for dependencies)

### Installation

```bash
# Clone the repository
git clone <your-repo-url>
cd multitokenMarket

# Install dependencies
forge install
```

### Development

```bash
# Build contracts
forge build

# Run tests
forge test

# Run tests with coverage
forge coverage

# Format code
forge fmt

# Generate gas report
forge snapshot
```

### Deployment

1. **Set up environment variables**:
   Create a `.env` file:
   ```bash
   SEPOLIA_RPC_URL=your_sepolia_rpc_url
   PRIVATE_KEY=your_private_key
   ETHERSCAN_API_KEY=your_etherscan_api_key
   ```

2. **Deploy to Sepolia**:
   ```bash
   # Using the deployment script
   ./deploy.sh
   
   # Or manually
   forge script script/DeploySimpleERC1155.s.sol:DeploySImpleERC1155 \
     --rpc-url $SEPOLIA_RPC_URL \
     --private-key $PRIVATE_KEY \
     --broadcast \
     --verify
   ```

## Testing

The project includes comprehensive tests covering:

- Token minting and burning
- Voucher redemption system
- Signer management
- Batch operations
- Access control
- Edge cases and error conditions

Run tests with:
```bash
forge test
```

## Security

- ✅ OpenZeppelin audited contracts
- ✅ Comprehensive access controls
- ✅ Pausable functionality for emergencies
- ✅ Signature verification for vouchers
- ✅ Input validation and error handling
- ✅ Extensive test coverage

## License

MIT License - see [LICENSE](LICENSE) file for details.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## Documentation

For detailed documentation, see the [Foundry Book](https://book.getfoundry.sh/).
