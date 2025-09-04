#!/bin/bash

echo "🚀 SimpleERC1155 Project Setup"
echo "================================"
echo ""

# Check if .env already exists
if [ -f .env ]; then
    echo "⚠️  .env file already exists!"
    echo "Please edit it manually or remove it to recreate."
    exit 1
fi

# Create .env file
echo "📝 Creating .env file..."
cat > .env << EOF
# SimpleERC1155 Configuration
# Fill in your values below

# Sepolia Network Configuration
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
SEPOLIA_PRIVATE_KEY=your_private_key_here

# Contract Configuration
CONTRACT_ADDRESS=your_deployed_contract_address_here

# Optional: Override default Anvil RPC (for local development)
# ANVIL_RPC=http://localhost:8545
EOF

echo "✅ .env file created successfully!"
echo ""
echo "🔧 Next steps:"
echo "1. Edit .env file with your actual values:"
echo "   - SEPOLIA_RPC_URL: Your Sepolia RPC endpoint"
echo "   - SEPOLIA_PRIVATE_KEY: Your wallet's private key"
echo "   - CONTRACT_ADDRESS: Leave as placeholder until deployed"
echo ""
echo "2. Install dependencies:"
echo "   forge install"
echo ""
echo "3. Build and test:"
echo "   make build"
echo "   make test"
echo ""
echo "4. Start local development:"
echo "   make anvil"
echo ""
echo "⚠️  Remember: Never commit your .env file!"
echo "   It's already added to .gitignore for safety."
