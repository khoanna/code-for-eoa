# EIP-7702: Smart Account Implementation

A Solidity implementation of [EIP-7702](https://eips.ethereum.org/EIPS/eip-7702) that enables EOAs (Externally Owned Accounts) to delegate execution to smart account code, providing account abstraction capabilities without requiring traditional smart contract wallets.

## Overview

EIP-7702 introduces a new transaction type that allows EOAs to temporarily delegate code execution to a smart contract implementation. This repository provides a reference implementation of a smart account (`SmartAccount7702`) that can be delegated to by an EOA.

### Key Features

- **EOA Delegation**: EOAs can delegate their execution to smart contract code using EIP-7702
- **Batch Execution**: Execute multiple transactions in a single batch call
- **Owner Authorization**: All operations require authorization from the delegated EOA
- **Delegated Storage**: Uses a separate storage contract to avoid conflicts
- **Re-entrancy Safe**: Safely handles batch calls without re-entrancy vulnerabilities

## Project Structure

```
src/
├── EIP7702.sol      # SmartAccount7702 implementation
└── Storage.sol      # Delegated storage layout
test/
└── Account.t.sol    # Comprehensive test suite
script/
└── Account.s.sol    # Deployment script
```

## Smart Contract Architecture

### SmartAccount7702
The main smart contract that provides the following functionality:

- **`initialize(address _owner)`**: One-time initialization setting the delegated EOA as owner
- **`execute(Call[] calldata calls)`**: Execute a batch of calls from the EOA
- **`owner()`**: View the current owner (delegated EOA)

### Storage Layout
Utilizes a separate storage contract (`AccountStorage`) for storage access, preventing conflicts with existing EOA state.

## Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) (Forge, Cast, Anvil)
- Node.js (v18+)
- An Ethereum Sepolia testnet RPC URL (for deployment)

## Installation

```bash
git clone <repository-url>
cd EIP-7702
forge install
npm install
```

## Usage

### Build

Compile the smart contracts:

```shell
forge build
```

### Test

Run the test suite:

```shell
forge test
```

### Format

Format the code:

```shell
forge fmt
```

### Gas Snapshots

Generate gas usage reports:

```shell
forge snapshot
```

### Deploy

Deploy to Sepolia testnet:

```shell
forge script script/Account.s.sol --rpc-url sepolia --broadcast
```

Ensure you have set the required environment variables:
- `SEPOLIA_RPC_URL`: Your Sepolia RPC endpoint
- `ETHERSCAN_API_KEY`: For contract verification (optional)

## Testing

The test suite covers:
- Initialization with correct ownership
- Authorization checks for unauthorized callers
- Batch transaction execution
- Error handling and reverting conditions

Run tests with verbose output:

```shell
forge test -vv
```

## Technical Details

### How EIP-7702 Works

1. An EOA signs a special authorization transaction that delegates code to a smart contract
2. When the EOA is called, the delegated smart contract code is executed
3. The smart account can perform complex operations on behalf of the EOA
4. After the transaction, the delegation can be cleared

### Safety Mechanisms

- **Owner Verification**: All critical operations check that the caller is the owner (delegated EOA)
- **One-time Initialization**: The account can only be initialized once
- **Call Failure Handling**: Reverts with detailed error information if any call in the batch fails

## Resources

- [EIP-7702 Specification](https://eips.ethereum.org/EIPS/eip-7702)
- [Foundry Documentation](https://book.getfoundry.sh/)
- [Solidity Documentation](https://docs.soliditylang.org/)

## License

MIT
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```
