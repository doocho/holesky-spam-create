## Foundry

**Foundry is a blazing fast, portable and modular toolkit for Ethereum application development written in Rust.**

Foundry consists of:

- **Forge**: Ethereum testing framework (like Truffle, Hardhat and DappTools).
- **Cast**: Swiss army knife for interacting with EVM smart contracts, sending transactions and getting chain data.
- **Anvil**: Local Ethereum node, akin to Ganache, Hardhat Network.
- **Chisel**: Fast, utilitarian, and verbose solidity REPL.

## Documentation

https://book.getfoundry.sh/

## Usage

### Build

```shell
$ forge build
```

### Test

```shell
$ forge test
```

### Format

```shell
$ forge fmt
```

### Gas Snapshots

```shell
$ forge snapshot
```

### Anvil

```shell
$ anvil
```

### Deploy

```shell
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

## Holesky mass CREATE2 (EIP-1167) runbook

### Env

Set the following environment variables in your shell (or a `.env` you load manually):

```
HOLESKY_RPC_URL=<https://holesky.your-provider.example>
PRIVATE_KEY=<0x... private key with funds on Holesky>
ETHERSCAN_API_KEY=<optional>
```

Chain ID: `17000`

### Build

```shell
forge build
```

### Deploy implementation and factory (Holesky)

```shell
forge script script/01_DeployFactory.s.sol \
  --rpc-url $HOLESKY_RPC_URL \
  --broadcast \
  --private-key $PRIVATE_KEY \
  --chain-id 17000
```

This prints `MinimalImpl` and `CloneFactory` addresses.

### Batch deploy 10,000 minimal proxies via CREATE2

Choose a batch size. 100 per tx ~3–4M gas. 10,000 => ~100 tx.

```shell
forge script script/02_SpamCreate2.s.sol \
  --sig "run(address,uint256,uint256,uint256)" \
  <FACTORY_ADDRESS> 0 10000 100 \
  --rpc-url $HOLESKY_RPC_URL \
  --broadcast \
  --private-key $PRIVATE_KEY \
  --chain-id 17000
```

### Verify / sanity check

- Listen to `ProxyDeployed(address proxy, bytes32 salt)` logs
- Spot check code presence: `cast code <proxy>` should be non-empty
- Precompute addresses if needed via `predict(bytes32 salt)` on the factory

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
