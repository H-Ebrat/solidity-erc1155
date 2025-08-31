# SimpleERC1155 Project Makefile

# Network URLs
ANVIL_RPC := http://localhost:8545
SEPOLIA_RPC := https://eth-sepolia.g.alchemy.com/v2/Tog90lcvHQHF2h7G423zs

# Private Keys
ANVIL_KEY := 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# Contract Management
CONTRACT := 0x5FbDB2315678afecb367f032d93F642f64180aa3

# Start local blockchain
anvil:
	anvil


# Deploy to Sepolia
deploy-sepolia:
	# Just run with correct path
# Just run with correct path
	forge script script/DeploySimpleERC1155.s.sol:DeploySimpleERC1155 --rpc-url https://eth-sepolia.g.alchemy.com/v2/Tog90lcvHQHF2h7G423zs --private-key $SEPOLIA_PRIVATE_KEY --broadcast# Deploy to Anvil

# Deploy to Anvil
deploy-anvil:
	forge script scripts/DeploySimpleERC1155.s.sol:DeploySimpleERC1155 \
  --rpc-url https://eth-sepolia.g.alchemy.com/v2/Tog90lcvHQHF2h7G423zs \
  --interactive \
  --broadcast
# Initialize contract
initialize-contract:
	cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "initialize(string)" "https://example.com/tokens/" \
		--rpc-url http://localhost:8545 \
		--private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# Test contract
test-contract:
	cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "owner()" --rpc-url http://localhost:8545
	cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "balanceOf(address,uint256)" 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 0 --rpc-url $(ANVIL_RPC)

# Check owner
check-owner:
	cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "owner()" --rpc-url http://localhost:8545

# Check balance
check-balance:
	cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 \
  "balanceOf(address,uint256)" 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 0 \
  --rpc-url http://localhost:8545



# check-mint:
check-mint:
	cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "mintToken(address,uint256,uint256,bytes)" 0x70997970C51812dc3A010C7d01b50e0d17dc79C8 0 100 0x --rpc-url http://localhost:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# Check-pause
check-pause:
	cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "pauseContract()" --rpc-url http://localhost:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 -vvvvvv


# Check-unpause
check-unpause:
		cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "unpauseContract()" --rpc-url http://localhost:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80



# Run tests
test:
	forge test -vv

# Build contract
build:
	forge build

# Clean build artifacts
clean:
	forge clean

# Help command
help:
	@echo "Available commands:"
	@echo "  make anvil         - Start local blockchain"
	@echo "  make deploy-anvil  - Deploy to Anvil"
	@echo "  make init-contract - Initialize contract"
	@echo "  make test-contract - Test contract functions"
	@echo "  make test         - Run tests"
	@echo "  make build        - Build contract"
	@echo "  make clean        - Clean build artifacts"