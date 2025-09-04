# SimpleERC1155 Project Makefile
# 
# Before using this Makefile, create a .env file with your configuration:
# SEPOLIA_RPC_URL=your_sepolia_rpc_url_here
# SEPOLIA_PRIVATE_KEY=your_private_key_here
# CONTRACT_ADDRESS=your_deployed_contract_address_here

# Load environment variables from .env file if it exists
ifneq (,$(wildcard .env))
    include .env
    export
endif

# Default values (users can override via .env file)
ANVIL_RPC ?= http://localhost:8545
SEPOLIA_RPC_URL ?= https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
SEPOLIA_PRIVATE_KEY ?= your_private_key_here
CONTRACT_ADDRESS ?= your_contract_address_here

# Default Anvil private key (for local testing only)
ANVIL_KEY ?= 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# Start local blockchain
anvil:
	anvil

# Deploy to Sepolia
deploy-sepolia:
	@if [ "$(SEPOLIA_PRIVATE_KEY)" = "your_private_key_here" ]; then \
		echo "Error: Please set SEPOLIA_PRIVATE_KEY in your .env file"; \
		exit 1; \
	fi
	@if [ "$(SEPOLIA_RPC_URL)" = "https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY" ]; then \
		echo "Error: Please set SEPOLIA_RPC_URL in your .env file"; \
		exit 1; \
	fi
	forge script script/DeploySimpleERC1155.s.sol:DeploySimpleERC1155 \
		--rpc-url $(SEPOLIA_RPC_URL) \
		--private-key $(SEPOLIA_PRIVATE_KEY) \
		--broadcast

# Deploy to Anvil
deploy-anvil:
	forge script scripts/DeploySimpleERC1155.s.sol:DeploySimpleERC1155 \
		--rpc-url $(ANVIL_RPC) \
		--interactive \
		--broadcast

# Initialize contract
initialize-contract:
	@if [ "$(CONTRACT_ADDRESS)" = "your_contract_address_here" ]; then \
		echo "Error: Please set CONTRACT_ADDRESS in your .env file"; \
		exit 1; \
	fi
	cast send $(CONTRACT_ADDRESS) "initialize(string)" "https://example.com/tokens/" \
		--rpc-url $(ANVIL_RPC) \
		--private-key $(ANVIL_KEY)

# Test contract functions
test-contract:
	@if [ "$(CONTRACT_ADDRESS)" = "your_contract_address_here" ]; then \
		echo "Error: Please set CONTRACT_ADDRESS in your .env file"; \
		exit 1; \
	fi
	cast call $(CONTRACT_ADDRESS) "owner()" --rpc-url $(ANVIL_RPC)
	cast call $(CONTRACT_ADDRESS) "balanceOf(address,uint256)" 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 0 --rpc-url $(ANVIL_RPC)

# Check owner
check-owner:
	@if [ "$(CONTRACT_ADDRESS)" = "your_contract_address_here" ]; then \
		echo "Error: Please set CONTRACT_ADDRESS in your .env file"; \
		exit 1; \
	fi
	cast call $(CONTRACT_ADDRESS) "owner()" --rpc-url $(ANVIL_RPC)

# Check balance on Anvil
check-balance:
	@if [ "$(CONTRACT_ADDRESS)" = "your_contract_address_here" ]; then \
		echo "Error: Please set CONTRACT_ADDRESS in your .env file"; \
		exit 1; \
	fi
	cast call $(CONTRACT_ADDRESS) \
		"balanceOf(address,uint256)" 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 0 \
		--rpc-url $(ANVIL_RPC)

# Mint token on Anvil
mint-anvil:
	@if [ "$(CONTRACT_ADDRESS)" = "your_contract_address_here" ]; then \
		echo "Error: Please set CONTRACT_ADDRESS in your .env file"; \
		exit 1; \
	fi
	cast send $(CONTRACT_ADDRESS) "mintToken(address,uint256,uint256,bytes)" \
		0x70997970C51812dc3A010C7d01b50e0d17dc79C8 0 100 0x \
		--rpc-url $(ANVIL_RPC) \
		--private-key $(ANVIL_KEY)

# Pause contract on Anvil
pause-anvil:
	@if [ "$(CONTRACT_ADDRESS)" = "your_contract_address_here" ]; then \
		echo "Error: Please set CONTRACT_ADDRESS in your .env file"; \
		exit 1; \
	fi
	cast send $(CONTRACT_ADDRESS) "pauseContract()" \
		--rpc-url $(ANVIL_RPC) \
		--private-key $(ANVIL_KEY) \
		-vvvvvv

# Unpause contract on Anvil
unpause-anvil:
	@if [ "$(CONTRACT_ADDRESS)" = "your_contract_address_here" ]; then \
		echo "Error: Please set CONTRACT_ADDRESS in your .env file"; \
		exit 1; \
	fi
	cast send $(CONTRACT_ADDRESS) "unpauseContract()" \
		--rpc-url $(ANVIL_RPC) \
		--private-key $(ANVIL_KEY)

# Check balance on Sepolia
check-balance-sepolia:
	@if [ "$(CONTRACT_ADDRESS)" = "your_contract_address_here" ]; then \
		echo "Error: Please set CONTRACT_ADDRESS in your .env file"; \
		exit 1; \
	fi
	@if [ "$(SEPOLIA_PRIVATE_KEY)" = "your_private_key_here" ]; then \
		echo "Error: Please set SEPOLIA_PRIVATE_KEY in your .env file"; \
		exit 1; \
	fi
	@if [ "$(SEPOLIA_RPC_URL)" = "https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY" ]; then \
		echo "Error: Please set SEPOLIA_RPC_URL in your .env file"; \
		exit 1; \
	fi
	cast call $(CONTRACT_ADDRESS) "balanceOf(address,uint256)" \
		$(SEPOLIA_PRIVATE_KEY) 0 \
		--rpc-url $(SEPOLIA_RPC_URL)

# Mint token on Sepolia
mint-sepolia:
	@if [ "$(CONTRACT_ADDRESS)" = "your_contract_address_here" ]; then \
		echo "Error: Please set CONTRACT_ADDRESS in your .env file"; \
		exit 1; \
	fi
	@if [ "$(SEPOLIA_PRIVATE_KEY)" = "your_private_key_here" ]; then \
		echo "Error: Please set SEPOLIA_PRIVATE_KEY in your .env file"; \
		exit 1; \
	fi
	@if [ "$(SEPOLIA_RPC_URL)" = "https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY" ]; then \
		echo "Error: Please set SEPOLIA_RPC_URL in your .env file"; \
		exit 1; \
	fi
	cast send $(CONTRACT_ADDRESS) "mintToken(address,uint256,uint256,bytes)" \
		$(SEPOLIA_PRIVATE_KEY) 0 100 0x \
		--rpc-url $(SEPOLIA_RPC_URL) \
		--private-key $(SEPOLIA_PRIVATE_KEY) \
		-vvvvv

# Run tests
test:
	forge test -vv

# Build contract
build:
	forge build

# Clean build artifacts
clean:
	forge clean

# Setup environment file
setup-env:
	@if [ ! -f .env ]; then \
		echo "Creating .env file..."; \
		echo "# SimpleERC1155 Configuration" > .env; \
		echo "SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY" >> .env; \
		echo "SEPOLIA_PRIVATE_KEY=your_private_key_here" >> .env; \
		echo "CONTRACT_ADDRESS=your_contract_address_here" >> .env; \
		echo ".env file created. Please edit it with your values."; \
	else \
		echo ".env file already exists."; \
	fi

# Help command
help:
	@echo "SimpleERC1155 Project - Available commands:"
	@echo ""
	@echo "Setup:"
	@echo "  make setup-env     - Create .env file with template values"
	@echo ""
	@echo "Local Development:"
	@echo "  make anvil         - Start local blockchain"
	@echo "  make deploy-anvil  - Deploy to Anvil"
	@echo "  make build         - Build contract"
	@echo "  make test          - Run tests"
	@echo "  make clean         - Clean build artifacts"
	@echo ""
	@echo "Contract Interaction (Anvil):"
	@echo "  make initialize-contract - Initialize contract"
	@echo "  make test-contract      - Test contract functions"
	@echo "  make check-owner        - Check contract owner"
	@echo "  make check-balance      - Check token balance"
	@echo "  make mint-anvil         - Mint tokens"
	@echo "  make pause-anvil        - Pause contract"
	@echo "  make unpause-anvil      - Unpause contract"
	@echo ""
	@echo "Sepolia Network:"
	@echo "  make deploy-sepolia     - Deploy to Sepolia"
	@echo "  make check-balance-sepolia - Check balance on Sepolia"
	@echo "  make mint-sepolia       - Mint tokens on Sepolia"
	@echo ""
	@echo "Note: Set up your .env file with your configuration values first!"



	