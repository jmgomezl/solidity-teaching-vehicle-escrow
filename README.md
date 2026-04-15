# Vehicle Escrow

A Solidity smart-contract escrow system for buying and selling vehicles (motorcycles, cars, trucks and heavy machinery) on-chain, paid in a Colombian-Peso-pegged ERC-20 token (`COP`).

Built with [Hardhat 3](https://hardhat.org/), TypeScript, `mocha` and `ethers`.

## Overview

The project ships two contracts:

- **`COPToken.sol`** — an ERC-20 token with 6 decimals representing Colombian Pesos. Used as the unit of account for escrow deposits.
- **`VehicleEscrow.sol`** — the escrow contract. Each escrow records the buyer, seller, vehicle identifiers (plate, VIN, chassis, engine number), price, vehicle type and state. Funds are held by the contract until the buyer confirms delivery or requests a refund.

### Escrow lifecycle

```
Created ──► Funded ──► Confirmed ──► Released
                  └──► Refunded
```

1. **Create** — the buyer registers the escrow with the seller's address, vehicle details and price.
2. **Fund** — the buyer approves the `COP` token and deposits the price into the escrow.
3. **Confirm** — once the vehicle is received, the buyer confirms delivery.
4. **Release** — funds are transferred to the seller.
5. **Refund** — if the vehicle is not delivered, the buyer can recover the funds while the escrow is still in the `Funded` state.

Each escrow has a 7-day expiration window (`ESCROW_DURATION`).

## Project layout

```
contracts/          Solidity sources (COPToken, VehicleEscrow)
test/               Mocha + ethers integration tests
scripts/            Deployment and utility scripts
ignition/modules/   Hardhat Ignition deployment modules
hardhat.config.ts   Hardhat configuration
```

## Requirements

- Node.js 20+
- npm

## Setup

```shell
npm install
```

Create a `.env` file at the project root for deployments:

```dotenv
SEPOLIA_RPC_URL=https://...
SEPOLIA_PRIVATE_KEY=0x...
GANACHE_PRIVATE_KEY=0x...
```

You can also set these as Hardhat configuration variables using the keystore plugin:

```shell
npx hardhat keystore set SEPOLIA_PRIVATE_KEY
npx hardhat keystore set SEPOLIA_RPC_URL
```

## Usage

### Compile

```shell
npx hardhat compile
```

### Run tests

```shell
npx hardhat test
```

Run only Solidity or only Mocha tests:

```shell
npx hardhat test solidity
npx hardhat test mocha
```

### Deploy

Local simulated chain:

```shell
npx hardhat ignition deploy ignition/modules/Counter.ts
```

Sepolia testnet:

```shell
npx hardhat ignition deploy --network sepolia ignition/modules/Counter.ts
```

Local Ganache (at `http://127.0.0.1:7545`):

```shell
npx hardhat run scripts/deploy.ts --network ganache
```

## License

Released under the [MIT License](LICENSE).
