// VeilSwap — TypeScript type definitions

export interface TokenInfo {
  name: string;
  symbol: string;
  decimals: number;
  total_supply: bigint;
  admin: string;
}

export interface Pair {
  reserve_a: bigint;
  reserve_b: bigint;
}

export interface Balance {
  token: string;
  amount: bigint;
  formatted: string;
}

export interface SwapQuote {
  tokenIn: string;
  tokenOut: string;
  amountIn: bigint;
  amountOut: bigint;
  priceImpact: number;
  route: string[];
  fee: bigint;
}

export interface Pool {
  id: string;
  tokenA: TokenInfo;
  tokenB: TokenInfo;
  reserveA: bigint;
  reserveB: bigint;
  liquidity: bigint;
  volume24h: bigint;
  fee: bigint;
}

export interface Transaction {
  id: string;
  type: 'swap' | 'add_liquidity' | 'remove_liquidity' | 'create_pair' | 'transfer' | 'wrap' | 'unwrap' | 'create_token';
  status: 'pending' | 'confirmed' | 'failed';
  hash?: string;
  timestamp: number;
  details: Record<string, string | number | bigint>;
}

export interface WalletState {
  address: string | null;
  connected: boolean;
  balance: bigint;
  records: PrivateRecord[];
}

export interface PrivateRecord {
  id: string;
  program: string;
  owner: string;
  data: Record<string, string | number | bigint>;
  spent: boolean;
}

export interface AleoNetwork {
  name: 'testnet' | 'mainnet';
  rpcUrl: string;
  programId: string;
}

export type TabType = 'swap' | 'pool' | 'tokens' | 'wrap';

export interface Notification {
  id: string;
  type: 'success' | 'error' | 'info' | 'warning';
  title: string;
  message: string;
  timestamp: number;
  autoClose?: boolean;
}
