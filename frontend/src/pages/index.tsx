import Head from 'next/head';
import Layout from '@/components/Layout';
import SwapCard from '@/components/SwapCard';
import PoolCard from '@/components/PoolCard';
import TokenCard from '@/components/TokenCard';
import WrapCard from '@/components/WrapCard';
import HeroStats from '@/components/HeroStats';

export default function Home() {
  return (
    <>
      <Head>
        <title>VeilSwap — Private AMM on Aleo</title>
        <meta name="description" content="Swap, provide liquidity, and earn on the Aleo blockchain with zero-knowledge privacy. VeilSwap is the first fully private AMM." />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <link rel="icon" href="/favicon.svg" type="image/svg+xml" />
      </Head>
      <Layout>
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
          <HeroStats />

          <div className="text-center mb-8">
            <p className="text-sm" style={{ color: 'var(--text-muted)' }}>
              Privacy-first decentralized exchange on Aleo · All transactions verified with ZK proofs
            </p>
          </div>

          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            <div className="lg:col-span-2 space-y-4">
              <SwapCard />
              <WrapCard />
              <PoolCard />
            </div>

            <div className="space-y-4">
              <TokenCard />
              <ActivityPanel />
            </div>
          </div>
        </div>
      </Layout>
    </>
  );
}

function ActivityPanel() {
  const activities = [
    { type: 'Swap', pair: 'VELO → USDC', amount: '1,250', time: '1m ago', status: 'confirmed' },
    { type: 'Add LP', pair: 'VELO/USDC', amount: '5,000', time: '4m ago', status: 'confirmed' },
    { type: 'Swap', pair: 'USDC → VELO', amount: '3,200', time: '9m ago', status: 'confirmed' },
    { type: 'Wrap', pair: 'ALEO → VELO', amount: '1,000', time: '14m ago', status: 'confirmed' },
    { type: 'Create Pair', pair: 'TEST/VELO', amount: '—', time: '22m ago', status: 'confirmed' },
    { type: 'Swap', pair: 'wBTC → VELO', amount: '800', time: '31m ago', status: 'confirmed' },
  ];

  return (
    <div className="glass-card rounded-2xl p-5 gradient-border">
      <div className="flex items-center justify-between mb-4">
        <h2 className="text-sm font-bold flex items-center gap-2">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#00d4aa" strokeWidth="2">
            <polyline points="22 12 18 12 15 21 9 3 6 12 2 12"/>
          </svg>
          Live Activity
        </h2>
        <span className="flex items-center gap-1.5 text-[10px] uppercase tracking-wider" style={{ color: '#22c55e' }}>
          <span className="w-1.5 h-1.5 rounded-full animate-pulse" style={{ background: '#22c55e' }}/>
          Live
        </span>
      </div>
      <div className="space-y-2">
        {activities.map((a, i) => (
          <div key={i} className="flex items-center gap-3 text-xs p-2 -mx-2 rounded-lg hover:bg-white/[0.02] transition-colors">
            <div
              className="w-1.5 h-1.5 rounded-full flex-shrink-0"
              style={{
                background: a.status === 'confirmed'
                  ? '#22c55e'
                  : a.status === 'pending'
                  ? '#f59e0b'
                  : '#ef4444',
              }}
            />
            <div className="flex-1 min-w-0">
              <span className="font-medium">{a.type}</span>
              <span className="mx-1.5" style={{ color: 'var(--text-muted)' }}>·</span>
              <span className="font-mono text-xs" style={{ color: '#80eedf' }}>{a.pair}</span>
            </div>
            <div className="text-right flex-shrink-0">
              {a.amount !== '—' && (
                <p className="font-mono">{a.amount}</p>
              )}
              <p className="text-[10px]" style={{ color: 'var(--text-muted)' }}>{a.time}</p>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
