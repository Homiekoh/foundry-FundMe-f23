# add shortcuts for commands
include .env

# Target to build the project
build:
	forge build

# Target to deploy and verify on Sepolia
deploy-sepolia:
	forge script script/DeployFundMe.s.sol:DeployFundMe \
	--rpc-url $(SEPOLIA_RPC_URL) \
	--account account1 \
	--broadcast \
	--verify \
	--etherscan-api-key $(ETHERSCAN_API_KEY) \
	-vvvv

#forge verify-contract 0x2e147ea3C520021C0Ba5EE741E8CEFCA2627197 src/Fundme.sol:FundMe --etherscan-api-key $#(ETHERSCAN_API_KEY) --rpc-url $(SEPOLIA_RPC) --watch

verify-contract:
	forge verify-contract 0x2e1478ea3C520021C0Ba5EE741E8CEFCA2627197 src/Fundme.sol:FundMe \
	--chain-id 11155111 \
	--etherscan-api-key $(ETHERSCAN_API_KEY) \
	--watch
