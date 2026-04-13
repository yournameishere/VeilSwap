# VeilSwap — Zero-Knowledge Private AMM on Aleo

**VeilSwap** is a fully on-chain, privacy-first automated market maker (AMM) built on the Aleo blockchain. It uses zero-knowledge proofs to keep swap amounts, balances, and transaction data private — while still being fully verifiable on-chain.

Built with **Leo 4.0** and a React/Next.js frontend.

## Contract

**Current deployed program:** `veilswapv2.aleo` (testnet)

### Deployment

**IMPORTANT: Each deployment requires a unique program name.**

1. Fund your account with ~150 credits (for program names ≥10 chars, namespace cost is 100 credits)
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

## Contract Functions (30 total)

| Category | Functions |
|---|---|
| **Admin** | `init`, `change_admin` |
| **Token** | `create_token`, `set_token_faucet`, `change_token_admin`, `token_faucet` |
| **Transfer** | `transfer`, `approve`, `transfer_from` |
| **Private** | `transfer_to_private`, `transfer_to_public`, `transfer_privately`, `join` |
| **Liquidity** | `create_pair`, `create_pair_privately`, `add_liquidity`, `add_liquidity_privately`, `remove_liquidity`, `remove_liquidity_privately` |
| **Swap** | `swap_exact_tokens_for_tokens`, `swap_exact_private_for_public`, `swap_exact_private_for_private`, `swap_tokens_for_exact_tokens`, `swap_private_for_exact_public`, `swap_private_for_exact_private` |
| **Bridge** | `wrap_public_credits`, `unwrap` |

## Frontend

```bash
cd frontend
npm install
npm run dev
```

The frontend connects to the deployed contract via the Aleo testnet RPC.

## Project Structure

```
aleoswap/
├── src/
│   └── main.leo              # Smart contract (Leo 4.0)
├── program.json               # Program config — CHANGE name before deploying
├── .env                      # Private key + network config (DO NOT COMMIT)
├── frontend/
│   ├── src/
│   │   ├── components/     # SwapCard, PoolCard, TokenCard, WrapCard, Layout
│   │   ├── hooks/           # useWallet, useNotifications, useTransactions
│   │   ├── lib/             # aleo.ts — Aleo blockchain SDK
│   │   └── pages/           # Next.js pages
│   └── public/
└── README.md
```

## Leo 4.0 Notes

Key syntax changes from Leo 3.x:
- All functions use `fn` (no more `transition`/`function`/`inline`)
- State mutations (`Mapping::*`) must be inside `final {}` blocks
- `self.caller` must be bound to a variable BEFORE the `final` block
- External paths use `::` (e.g., `credits.aleo::transfer_public`)
- Private records use `private` keyword, not `.private` annotations

## Fees (Testnet)

| Cost Component | Amount |
|---|---|
| Namespace (program name) | 100–10,000 credits |
| Transaction storage | ~42 credits |
| Program synthesis | ~2.5 credits |
| Per-function execution | 0.002–0.021 credits |
