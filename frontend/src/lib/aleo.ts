// VeilSwap — Aleo blockchain integration
// Replace PROGRAM_ID with your deployed program ID

import type { TokenInfo, Pair, Balance, AleoNetwork, Transaction, PrivateRecord } from '@/types';

export const NETWORKS: Record<string, AleoNetwork> = {
  testnet: {
    name: 'testnet',
    rpcUrl: 'https://api.explorer.provable.com/v1',
    programId: 'veilswapv2.aleo',
  },
  mainnet: {
    name: 'mainnet',
    rpcUrl: 'https://api.explorer.provable.com/v1',
    programId: 'veilswapv2.aleo',
  },
};

let currentNetwork = NETWORKS.testnet;

export function setNetwork(network: 'testnet' | 'mainnet') {
  currentNetwork = NETWORKS[network];
}

export function getNetwork(): AleoNetwork {
  return currentNetwork;
}

// Check if wallet extension is available
export function isWalletAvailable(): boolean {
  if (typeof window === 'undefined') return false;
  return !!(window as any).shieldWallet || !!(window as any).aleo;
}

// Connect to Aleo wallet
export async function connectWallet(): Promise<string | null> {
  if (typeof window === 'undefined') return null;
  const wallet = (window as any).shieldWallet || (window as any).aleo;
  if (!wallet) {
    alert('Please install Shield Wallet to use VeilSwap: https://shieldwallet.io');
    return null;
  }
  try {
    const accounts = await wallet.connect();
    if (accounts && accounts.length > 0) return accounts[0];
    return null;
  } catch (err) {
    console.error('Wallet connection failed:', err);
    return null;
  }
}

export async function disconnectWallet(): Promise<void> {
  const wallet = (window as any).shieldWallet || (window as any).aleo;
  if (wallet) await wallet.disconnect();
}

export async function getCurrentAccount(): Promise<string | null> {
  const wallet = (window as any).shieldWallet || (window as any).aleo;
  if (!wallet) return null;
  try {
    const accounts = await wallet.getAccounts();
    return accounts?.[0] || null;
  } catch { return null; }
}

// Get Aleo credits balance
export async function getBalance(address: string): Promise<bigint> {
  try {
    const response = await fetch(
      `${currentNetwork.rpcUrl}/v1/testnet3/program/credits.aleo/mapping/account/${address}`
    );
    if (response.ok) {
      const data = await response.json();
      return BigInt(data);
    }
  } catch (err) { console.error('Balance fetch failed:', err); }
  return 0n;
}

// Get token balance from VeilSwap program
export async function getProgramBalance(address: string, tokenId: string): Promise<bigint> {
  try {
    const balanceKey = hashBalanceKey(tokenId, address);
    const response = await fetch(
      `${currentNetwork.rpcUrl}/v1/testnet3/program/${currentNetwork.programId}/mapping/balances/${balanceKey}`
    );
    if (response.ok) {
      const data = await response.json();
      return BigInt(data);
    }
  } catch (err) { console.error('Program balance fetch failed:', err); }
  return 0n;
}

// Get token info from chain
export async function getTokenInfo(tokenId: string): Promise<TokenInfo | null> {
  try {
    const response = await fetch(
      `${currentNetwork.rpcUrl}/v1/testnet3/program/${currentNetwork.programId}/mapping/tokens/${tokenId}`
    );
    if (response.ok) {
      const data = await response.json();
      return {
        name: data.name,
        symbol: data.symbol,
        decimals: parseInt(data.decimals),
        total_supply: BigInt(data.total_supply),
        admin: data.admin,
      };
    }
  } catch (err) { console.error('Token info fetch failed:', err); }
  return null;
}

// Get pair reserves
export async function getPairReserves(tokenA: string, tokenB: string): Promise<Pair | null> {
  try {
    const pairId = hashPairId(tokenA, tokenB);
    const response = await fetch(
      `${currentNetwork.rpcUrl}/v1/testnet3/program/${currentNetwork.programId}/mapping/pairs/${pairId}`
    );
    if (response.ok) {
      const data = await response.json();
      return {
        reserve_a: BigInt(data.reserve_a),
        reserve_b: BigInt(data.reserve_b),
      };
    }
  } catch (err) { console.error('Pair fetch failed:', err); }
  return null;
}

// Calculate swap output using constant product formula
export function calculateSwapOutput(
  amountIn: bigint,
  reserveIn: bigint,
  reserveOut: bigint,
  feeNumerator: bigint = 997n,
  feeDenominator: bigint = 1000n
): bigint {
  if (reserveIn === 0n || reserveOut === 0n) return 0n;
  const amountInWithFee = amountIn * feeNumerator;
  const numerator = amountInWithFee * reserveOut;
  const denominator = reserveIn * feeDenominator + amountInWithFee;
  return numerator / denominator;
}

// Execute swap
export async function executeSwap(
  tokenIn: string,
  tokenOut: string,
  amountIn: bigint,
  amountOutMin: bigint,
  recipient: string
): Promise<string | null> {
  const wallet = (window as any).shieldWallet || (window as any).aleo;
  if (!wallet) throw new Error('Wallet not connected');

  try {
    const tx = await wallet.buildTransaction({
      program: currentNetwork.programId,
      function: 'swap_exact_tokens_for_tokens',
      inputs: [tokenIn, tokenOut, amountIn.toString(), amountOutMin.toString(), recipient],
      fee: 10_000_000n,
    });
    const result = await wallet.executeTransaction(tx);
    return result?.id || null;
  } catch (err) {
    console.error('Swap failed:', err);
    throw err;
  }
}

// Add liquidity
export async function addLiquidity(
  tokenA: string, tokenB: string,
  amountA: bigint, amountB: bigint,
  minA: bigint, minB: bigint,
  recipient: string
): Promise<string | null> {
  const wallet = (window as any).shieldWallet || (window as any).aleo;
  if (!wallet) throw new Error('Wallet not connected');
  try {
    const tx = await wallet.buildTransaction({
      program: currentNetwork.programId,
      function: 'add_liquidity',
      inputs: [tokenA, tokenB, amountA.toString(), amountB.toString(), minA.toString(), minB.toString(), recipient],
      fee: 10_000_000n,
    });
    const result = await wallet.executeTransaction(tx);
    return result?.id || null;
  } catch (err) { console.error('Add liquidity failed:', err); throw err; }
}

// Remove liquidity
export async function removeLiquidity(
  tokenA: string, tokenB: string,
  liquidity: bigint,
  minA: bigint, minB: bigint,
  recipient: string
): Promise<string | null> {
  const wallet = (window as any).shieldWallet || (window as any).aleo;
  if (!wallet) throw new Error('Wallet not connected');
  try {
    const tx = await wallet.buildTransaction({
      program: currentNetwork.programId,
      function: 'remove_liquidity',
      inputs: [tokenA, tokenB, liquidity.toString(), minA.toString(), minB.toString(), recipient],
      fee: 10_000_000n,
    });
    const result = await wallet.executeTransaction(tx);
    return result?.id || null;
  } catch (err) { console.error('Remove liquidity failed:', err); throw err; }
}

// Create a trading pair
export async function createPair(
  tokenA: string, tokenB: string,
  amountA: bigint, amountB: bigint,
  recipient: string
): Promise<string | null> {
  const wallet = (window as any).shieldWallet || (window as any).aleo;
  if (!wallet) throw new Error('Wallet not connected');
  try {
    const tx = await wallet.buildTransaction({
      program: currentNetwork.programId,
      function: 'create_pair',
      inputs: [tokenA, tokenB, amountA.toString(), amountB.toString(), recipient],
      fee: 15_000_000n,
    });
    const result = await wallet.executeTransaction(tx);
    return result?.id || null;
  } catch (err) { console.error('Create pair failed:', err); throw err; }
}

// Create a new token
export async function createToken(
  name: string, symbol: string,
  decimals: number,
  totalSupply: bigint,
  admin: string
): Promise<string | null> {
  const wallet = (window as any).shieldWallet || (window as any).aleo;
  if (!wallet) throw new Error('Wallet not connected');
  try {
    const tx = await wallet.buildTransaction({
      program: currentNetwork.programId,
      function: 'create_token',
      inputs: [{ name, symbol, decimals: `${decimals}u8`, total_supply: `${totalSupply}u128`, admin }],
      fee: 15_000_000n,
    });
    const result = await wallet.executeTransaction(tx);
    return result?.id || null;
  } catch (err) { console.error('Create token failed:', err); throw err; }
}

// Wrap Aleo credits to VELO
export async function wrapCredits(
  amount: bigint,
  recipient: string,
  holder: string
): Promise<string | null> {
  const wallet = (window as any).shieldWallet || (window as any).aleo;
  if (!wallet) throw new Error('Wallet not connected');
  try {
    const tx = await wallet.buildTransaction({
      program: currentNetwork.programId,
      function: 'wrap_public_credits',
      inputs: [recipient, amount.toString(), holder],
      fee: 10_000_000n,
    });
    const result = await wallet.executeTransaction(tx);
    return result?.id || null;
  } catch (err) { console.error('Wrap failed:', err); throw err; }
}

// Unwrap VELO to Aleo credits
export async function unwrapWaleo(
  amount: bigint,
  recipient: string,
  intoPrivate: boolean
): Promise<string | null> {
  const wallet = (window as any).shieldWallet || (window as any).aleo;
  if (!wallet) throw new Error('Wallet not connected');
  try {
    const tx = await wallet.buildTransaction({
      program: currentNetwork.programId,
      function: 'unwrap',
      inputs: [recipient, amount.toString(), intoPrivate.toString()],
      fee: 10_000_000n,
    });
    const result = await wallet.executeTransaction(tx);
    return result?.id || null;
  } catch (err) { console.error('Unwrap failed:', err); throw err; }
}

// Get transaction status
export async function getTransactionStatus(txId: string): Promise<'pending' | 'confirmed' | 'failed'> {
  try {
    const response = await fetch(`${currentNetwork.rpcUrl}/v1/testnet3/transaction/${txId}`);
    if (response.ok) {
      const data = await response.json();
      if (data.status === 'finalized') return 'confirmed';
      if (data.status === 'failed') return 'failed';
    }
  } catch { /* network error, assume pending */ }
  return 'pending';
}

// Format amount for display
export function formatAmount(amount: bigint, decimals: number = 6): string {
  const divisor = 10n ** BigInt(decimals);
  const whole = amount / divisor;
  const fraction = amount % divisor;
  const fractionStr = fraction.toString().padStart(decimals, '0').slice(0, decimals);
  return `${whole.toLocaleString()}.${fractionStr}`.replace(/\.?0+$/, '');
}

// Parse user input to bigint
export function parseAmount(input: string, decimals: number = 6): bigint {
  const [whole, fraction = ''] = input.split('.');
  const paddedFraction = fraction.padEnd(decimals, '0').slice(0, decimals);
  return BigInt(whole + paddedFraction);
}

// Hash functions for mapping keys (must match contract BHP256 hashing)
export function hashBalanceKey(token: string, user: string): string {
  // The actual hash is computed on-chain. This returns a placeholder
  // that the RPC API will resolve. Replace with actual hash in production.
  return `${token}_${user}`;
}

export function hashPairId(tokenA: string, tokenB: string): string {
  const [a, b] = tokenA < tokenB ? [tokenA, tokenB] : [tokenB, tokenA];
  return `${a}_${b}`;
}
