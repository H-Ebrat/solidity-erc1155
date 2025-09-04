#!/bin/bash

# Load environment variables
source .env

# Check if required environment variables are set
if [ -z "$SEPOLIA_RPC_URL" ]; then
    echo "Error: SEPOLIA_RPC_URL is not set in .env file"
    exit 1
fi

if [ -z "$SEPOLIA_PRIVATE_KEY" ]; then
    echo "Error: SEPOLIA_PRIVATE_KEY is not set in .env file"
    exit 1
fi

echo "🚀 Deploying SimpleERC1155 to Sepolia..."

# Build the project
echo "📦 Building contracts..."
forge build

# Deploy using the script
echo "🔧 Deploying contract..."
forge script script/DeploySimpleERC1155.s.sol:DeploySimpleERC1155 \
    --rpc-url $SEPOLIA_RPC_URL \
    --private-key $SEPOLIA_PRIVATE_KEY \
    --broadcast

echo "✅ Deployment completed!"
echo "📋 Check the broadcast folder for deployment details"




