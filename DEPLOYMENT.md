# Deployment Guide

## Prerequisites

1. Install Foundry if you haven't already:
```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

2. Set up your environment variables:
```bash
cp .env.example .env
# Edit .env with your actual values
```

## Deployment Steps

### 1. Mine and Deploy the Hook

The deployment script will automatically mine the correct hook address with the required flags and deploy it.

```bash
# For local testing (Anvil)
forge script script/DeployDynamicFeesHook.s.sol --rpc-url http://localhost:8545 --broadcast -vvvv

# For testnet (e.g., Sepolia)
forge script script/DeployDynamicFeesHook.s.sol --rpc-url $RPC_URL --broadcast --verify -vvvv

# For mainnet
forge script script/DeployDynamicFeesHook.s.sol --rpc-url $RPC_URL --broadcast --verify --slow -vvvv
```

### 2. Required Hook Flags

The DynamicFeesHook requires the following flags to be encoded in its address:
- `BEFORE_INITIALIZE_FLAG` - To enforce dynamic fee requirement
- `BEFORE_SWAP_FLAG` - To calculate and apply dynamic fees
- `AFTER_SWAP_FLAG` - To update the moving average gas price

The HookMiner will automatically find a salt that produces an address with these flags.

### 3. Environment Variables

- `POOL_MANAGER_ADDRESS` - The address of the Uniswap V4 PoolManager contract
- `PRIVATE_KEY` - Your private key for deployment (keep this secure!)
- `RPC_URL` - RPC endpoint for your target chain

### 4. Verify Deployment

After deployment, the script will output:
- The deployed hook address
- The salt used for CREATE2 deployment
- The initial moving average gas price

## Testing Before Deployment

Run the test suite to ensure everything works correctly:

```bash
forge test -vvv
```

## Hook Address Mining

The script uses CREATE2 and HookMiner to find a valid hook address. This process:
1. Iterates through different salt values
2. Computes the resulting address for each salt
3. Checks if the address has the correct flags in its lower 14 bits
4. Returns when a valid address is found

This ensures the hook address meets Uniswap V4's requirements without manual address calculation.

## Security Notes

- Never commit your `.env` file with real private keys
- Always test on a testnet before mainnet deployment
- Verify the deployed contract on Etherscan for transparency
- Review all console output during deployment for accuracy
