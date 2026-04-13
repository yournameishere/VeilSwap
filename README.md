# VeilSwap — Zero-Knowledge Private AMM on Aleo

> A privacy-first decentralized exchange: swap tokens, add liquidity, and wrap native credits — with amounts and balances shielded by zero-knowledge proofs while staying fully verifiable on-chain.

| | |
|:---|:---|
| **Live app** | [aleoswap.vercel.app](https://aleoswap.vercel.app) |
| **Stack** | Leo 4.0 smart contract · Next.js 14 · React 18 · TypeScript |
| **Network** | Aleo testnet (configurable) |

---

## What is VeilSwap?

**VeilSwap** is an automated market maker (AMM) deployed on **Aleo**. Unlike typical DEXs where balances and trade sizes are visible in public ledger state, VeilSwap is built for **programmable privacy**: users can hold and move value using **private records** (encrypted to the owner) and still interact with **public pool reserves** and mappings where the protocol requires it.

In short: it behaves like a DEX you already know (pairs, liquidity, swaps), but privacy is a first-class feature of the chain and the contract design.

---

## What does it do?

| Area | Capability |
|:---|:---|
| **Swap** | Trade between tokens using AMM pricing; supports public↔public, private↔public, and private↔private style flows via dedicated transitions. |
| **Liquidity** | Create pairs, add/remove liquidity — including private variants that align with shielded balances. |
| **Tokens** | Create tokens, manage admin/faucet settings, transfers, and approvals (ERC-like patterns on Aleo). |
| **Wrap / unwrap** | Bridge-style flow between native **Aleo credits** and the app’s token model (`wrap_public_credits`, `unwrap` with pending unwrap state). |
| **Admin** | Initialize global state, change program admin. |

The on-chain program exposes **30 functions** across these categories (see [Contract functions](#contract-functions-30-total) below).

---

## How it works (high level)

1. **Wallet** — You connect an Aleo-compatible wallet (e.g. [Shield Wallet](https://shieldwallet.io)). The wallet holds keys and signs transactions / produces proofs where needed.
2. **Frontend** — The Next.js app reads **public state** from Aleo’s RPC (mappings such as `balances`, `tokens`, `pairs`) and builds swap/LP/wrap UI. Transaction submission goes through the wallet.
3. **Smart contract** — The **Leo** program stores:
   - **Mappings** for global, queryable state (balances keyed by hash, token metadata, pair reserves, wrap queue, etc.).
   - **Private records** (e.g. `PrivateToken`) for shielded balances the chain can prove valid without revealing amounts to everyone.
4. **ZK** — Aleo’s execution model uses **zero-knowledge proofs** so transitions can enforce rules (conservation, ownership, correct AMM math) without exposing all inputs publicly.

```mermaid
flowchart LR
  subgraph User
    W[Wallet]
    B[Browser]
  end
  subgraph Off_chain
    FE[Next.js frontend]
    RPC[Aleo RPC / explorer API]
  end
  subgraph On_chain
    P[veilswapv2.aleo]
    C[credits.aleo]
  end
  B --> FE
  FE --> RPC
  FE --> W
  W --> P
  P --> C
  RPC --> P
```

---

## Architecture

| Layer | Role |
|:---|:---|
| **`src/main.leo`** | Single Aleo program: structs, mappings, records, and all transitions (swap, LP, tokens, wrap, admin). |
| **`frontend/`** | Next.js app: pages, glass-style UI components (`SwapCard`, `PoolCard`, `TokenCard`, `WrapCard`, `Layout`, `HeroStats`), hooks (`useWallet`, notifications, transactions). |
| **`frontend/src/lib/aleo.ts`** | Network config (`programId`, RPC URL), wallet connect, balance/token/pair reads via REST mappings, tx helpers. |
| **`program.json`** | Leo program name and build metadata — **must stay in sync** with deploy name and `aleo.ts` `programId`. |

**Data you’ll see split:**

- **Public mappings** — Good for UI: reserves, token info, hashed balance keys.
- **Private records** — Held in the wallet; used for private transfers and private swap paths without advertising exact balances on-chain.

---

## Prerequisites

- **Node.js** (LTS) and npm — for the frontend.
- **Leo 4.0** — to build and deploy the contract from `aleoswap/`.
- **Aleo testnet credits** — from the official faucet for deploys and txs.
- **Shield Wallet** (or compatible Aleo wallet) — for the live app.

---

## Contract

**Current deployed program:** `veilswapv2.aleo` (testnet)

### Deployment

**IMPORTANT: Each deployment requires a unique program name.**

1. Fund your account with ~150 credits (for program names ≥10 chars, namespace cost is 100 credits).
2. Rename the program in:
   - `src/main.leo` → `program veilswapv3.aleo {` (or your chosen name)
   - `program.json` → `"program": "veilswapv3.aleo"`
   - `frontend/src/lib/aleo.ts` → all `programId` fields
3. Build and deploy:

```bash
# From the aleoswap/ directory
leo build

# Deploy to testnet (get credits from Aleo testnet faucet first)
PRIVATE_KEY='your_private_key_here' leo deploy \
  --network testnet \
  --endpoint https://api.explorer.provable.com/v1 \
  --broadcast -y
```

Or set the `.env` file (copy from `.env.example` if available) and use:

```bash
source .env && leo deploy --network $NETWORK --endpoint $ENDPOINT --broadcast -y
```

### Contract functions (30 total)

| Category | Functions |
|:---|:---|
| **Admin** | `init`, `change_admin` |
| **Token** | `create_token`, `set_token_faucet`, `change_token_admin`, `token_faucet` |
| **Transfer** | `transfer`, `approve`, `transfer_from` |
| **Private** | `transfer_to_private`, `transfer_to_public`, `transfer_privately`, `join` |
| **Liquidity** | `create_pair`, `create_pair_privately`, `add_liquidity`, `add_liquidity_privately`, `remove_liquidity`, `remove_liquidity_privately` |
| **Swap** | `swap_exact_tokens_for_tokens`, `swap_exact_private_for_public`, `swap_exact_private_for_private`, `swap_tokens_for_exact_tokens`, `swap_private_for_exact_public`, `swap_private_for_exact_private` |
| **Bridge** | `wrap_public_credits`, `unwrap` |

---

## Frontend

```bash
cd frontend
npm install
npm run dev
```

The dev server runs on **[http://localhost:3001](http://localhost:3001)** (see `package.json`). The app talks to the deployed program via the Aleo testnet RPC and your browser wallet.

---

## Project structure

```
aleoswap/
├── src/
│   └── main.leo              # Smart contract (Leo 4.0)
├── program.json               # Program config — CHANGE name before deploying
├── .env                       # Private key + network config (DO NOT COMMIT)
├── frontend/
│   ├── src/
│   │   ├── components/       # SwapCard, PoolCard, TokenCard, WrapCard, Layout, …
│   │   ├── hooks/            # useWallet, useNotifications, useTransactions
│   │   ├── lib/              # aleo.ts — RPC + wallet integration
│   │   └── pages/            # Next.js pages
│   └── public/
└── README.md
```

---

## Leo 4.0 notes

Key syntax changes from Leo 3.x:

- All functions use `fn` (no more `transition` / `function` / `inline`).
- State mutations (`Mapping::*`) must be inside `final {}` blocks.
- `self.caller` must be bound to a variable **before** the `final` block.
- External paths use `::` (e.g. `credits.aleo::transfer_public`).
- Private records use the `private` keyword, not `.private` annotations.

---

## Fees (testnet)

| Cost component | Amount |
|:---|:---|
| Namespace (program name) | 100–10,000 credits |
| Transaction storage | ~42 credits |
| Program synthesis | ~2.5 credits |
| Per-function execution | 0.002–0.021 credits |

---

## License / disclaimer

This software interacts with **testnet** infrastructure and experimental privacy features. Use at your own risk; audit before mainnet or production use.
