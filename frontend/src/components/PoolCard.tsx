'use client';

import React, { useState } from 'react';
import { useWallet, useNotifications } from '@/hooks/useWallet';

const POOLS = [
  { id: 'p1', tokenA: { symbol: 'VELO', icon: 'V', color: 'from-teal-500 to-emerald-600' }, tokenB: { symbol: 'USDC', icon: '$', color: 'from-blue-500 to-cyan-600' }, tvl: '$128,450', vol24h: '$34,200', fee: '0.3%', apr: '28.4%', lpBalance: '2,340', lpToken: 'VLP' },
  { id: 'p2', tokenA: { symbol: 'USDC', icon: '$', color: 'from-blue-500 to-cyan-600' }, tokenB: { symbol: 'wBTC', icon: '₿', color: 'from-orange-500 to-amber-600' }, tvl: '$89,200', vol24h: '$12,800', fee: '0.3%', apr: '19.1%', lpBalance: '0', lpToken: 'VLP' },
  { id: 'p3', tokenA: { symbol: 'VELO', icon: 'V', color: 'from-teal-500 to-emerald-600' }, tokenB: { symbol: 'wBTC', icon: '₿', color: 'from-orange-500 to-amber-600' }, tvl: '$201,800', vol24h: '$67,300', fee: '0.3%', apr: '42.7%', lpBalance: '5,120', lpToken: 'VLP' },
];

export default function PoolCard() {
  const wallet = useWallet();
  const { addNotification } = useNotifications();
  const [tab, setTab] = useState<'positions' | 'explore' | 'create'>('positions');
  const [showAddModal, setShowAddModal] = useState(false);

  const myPools = POOLS.filter(p => p.lpBalance !== '0');
  const availablePools = POOLS.filter(p => p.lpBalance === '0');

  const handleAdd = () => {
    if (!wallet.connected) { wallet.connect(); return; }
    setShowAddModal(true);
  };

  return (
    <div className="glass-card rounded-2xl gradient-border overflow-hidden">
      <div className="p-5" style={{ borderBottom: '1px solid var(--border)' }}>
        <div className="flex items-center justify-between mb-4">
          <h2 className="font-bold flex items-center gap-2">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#00d4aa" strokeWidth="2">
              <path d="M8 3H5a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-3"/>
              <path d="M18 3l3 3-10 10-4 1 1-4L18 3z"/>
            </svg>
            Liquidity
          </h2>
          <button onClick={handleAdd} className="btn-primary text-sm py-2 px-4">+ Add</button>
        </div>
        <div className="flex gap-1 p-1 rounded-xl" style={{ backgroundColor: 'rgba(0,0,0,0.25)' }}>
          {(['positions', 'explore', 'create'] as const).map(t => (
            <button key={t} onClick={() => setTab(t)}
              className="flex-1 py-2 text-xs font-medium rounded-lg transition-colors capitalize"
              style={tab === t
                ? { backgroundColor: 'rgba(0,212,170,0.12)', color: '#00d4aa' }
                : { color: 'var(--text-muted)' }
              }>
              {t}
            </button>
          ))}
        </div>
      </div>

      <div className="p-5">
        {tab === 'positions' && (
          <div className="space-y-3">
            {myPools.map(pool => (
              <PoolPosition key={pool.id} pool={pool} onRemove={() => addNotification('success', 'Liquidity', `Removed from ${pool.tokenA.symbol}/${pool.tokenB.symbol}`)} />
            ))}
            {myPools.length === 0 && (
              <div className="text-center py-10">
                <div className="w-12 h-12 mx-auto rounded-full flex items-center justify-center mb-3" style={{ backgroundColor: 'rgba(0,212,170,0.08)' }}>
                  <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#00d4aa" strokeWidth="2">
                    <path d="M8 3H5a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-3"/>
                    <path d="M18 3l3 3-10 10-4 1 1-4L18 3z"/>
                  </svg>
                </div>
                <p className="text-sm" style={{ color: 'var(--text-muted)' }}>No liquidity positions yet</p>
                <p className="text-xs mt-1" style={{ color: 'var(--text-muted)' }}>Add liquidity to start earning</p>
              </div>
            )}
          </div>
        )}

        {tab === 'explore' && (
          <div className="space-y-3">
            {POOLS.map(pool => (
              <PoolExploreCard key={pool.id} pool={pool} onAdd={() => setShowAddModal(true)} />
            ))}
          </div>
        )}

        {tab === 'create' && (
          <CreatePoolForm
            onSuccess={() => {
              addNotification('success', 'Pair Created', 'New trading pair deployed on-chain.');
              setTab('positions');
            }}
          />
        )}
      </div>

      {showAddModal && (
        <AddLiquidityModal pools={POOLS} onClose={() => setShowAddModal(false)} onSuccess={(p) => {
          addNotification('success', 'Liquidity Added', `Added to ${p.tokenA.symbol}/${p.tokenB.symbol} pool.`);
          setShowAddModal(false);
        }} />
      )}
    </div>
  );
}

function PoolPosition({ pool, onRemove }: { pool: typeof POOLS[0]; onRemove: () => void }) {
  return (
    <div className="rounded-xl p-4" style={{ backgroundColor: 'rgba(0,0,0,0.2)', border: '1px solid var(--border)' }}>
      <div className="flex items-center justify-between mb-3">
        <div className="flex items-center gap-2">
          <div className="token-icon text-xs" style={{ background: 'linear-gradient(135deg, #00d4aa, #059669)' }}>{pool.tokenA.icon}</div>
          <div className="token-icon text-xs -ml-2" style={{ background: 'linear-gradient(135deg, #3b82f6, #0891b2)' }}>{pool.tokenB.icon}</div>
          <span className="font-semibold text-sm">{pool.tokenA.symbol}/{pool.tokenB.symbol}</span>
          <span className="text-xs px-2 py-0.5 rounded-full font-medium" style={{ backgroundColor: 'rgba(0,212,170,0.08)', color: '#4de7d2' }}>{pool.fee}</span>
        </div>
        <span className="text-xs font-medium" style={{ color: '#22c55e' }}>{pool.apr} APR</span>
      </div>
      <div className="grid grid-cols-2 gap-3 text-xs mb-3">
        <div><p style={{ color: 'var(--text-muted)' }}>My LP</p><p className="font-mono font-semibold">{pool.lpBalance} {pool.lpToken}</p></div>
        <div><p style={{ color: 'var(--text-muted)' }}>Pool TVL</p><p className="font-mono font-semibold">{pool.tvl}</p></div>
      </div>
      <div className="flex gap-2">
        <button onClick={onRemove} className="flex-1 btn-secondary text-xs py-2">Remove</button>
        <button className="flex-1 btn-primary text-xs py-2">Add More</button>
      </div>
    </div>
  );
}

function PoolExploreCard({ pool, onAdd }: { pool: typeof POOLS[0]; onAdd: () => void }) {
  return (
    <div className="rounded-xl p-4 transition-colors" style={{ backgroundColor: 'rgba(0,0,0,0.15)', border: '1px solid var(--border)' }}>
      <div className="flex items-center justify-between mb-3">
        <div className="flex items-center gap-2">
          <div className="token-icon text-xs" style={{ background: 'linear-gradient(135deg, #00d4aa, #059669)' }}>{pool.tokenA.icon}</div>
          <div className="token-icon text-xs -ml-2" style={{ background: 'linear-gradient(135deg, #3b82f6, #0891b2)' }}>{pool.tokenB.icon}</div>
          <span className="font-semibold text-sm">{pool.tokenA.symbol}/{pool.tokenB.symbol}</span>
          <span className="text-xs px-2 py-0.5 rounded-full" style={{ backgroundColor: 'rgba(0,212,170,0.08)', color: '#4de7d2' }}>{pool.fee}</span>
        </div>
        <span className="text-xs font-medium" style={{ color: '#22c55e' }}>{pool.apr}</span>
      </div>
      <div className="grid grid-cols-2 gap-2 text-xs mb-3">
        <div><p style={{ color: 'var(--text-muted)' }}>TVL</p><p className="font-mono font-semibold">{pool.tvl}</p></div>
        <div><p style={{ color: 'var(--text-muted)' }}>24h Volume</p><p className="font-mono font-semibold">{pool.vol24h}</p></div>
      </div>
      <button onClick={onAdd} className="btn-primary w-full text-xs py-2">Add Liquidity</button>
    </div>
  );
}

function CreatePoolForm({ onSuccess }: { onSuccess: () => void }) {
  const [tokenA, setTokenA] = useState('VELO');
  const [tokenB, setTokenB] = useState('USDC');
  const [amountA, setAmountA] = useState('');
  const [amountB, setAmountB] = useState('');
  const [loading, setLoading] = useState(false);

  const handle = async () => {
    if (!tokenA || !tokenB || !amountA || !amountB) return;
    setLoading(true);
    await new Promise(r => setTimeout(r, 2000));
    setLoading(false);
    onSuccess();
  };

  return (
    <div className="space-y-4">
      <p className="text-xs" style={{ color: 'var(--text-muted)' }}>
        Create a new trading pair. Initial liquidity will be added atomically.
        Both tokens must be different and amounts must be greater than 0.
      </p>
      <div className="grid grid-cols-2 gap-3">
        <div>
          <label className="text-xs mb-1 block" style={{ color: 'var(--text-muted)' }}>Token A</label>
          <select value={tokenA} onChange={e => setTokenA(e.target.value)} className="input-field text-sm">
            {['VELO', 'USDC', 'wBTC', 'TEST'].map(t => <option key={t} value={t}>{t}</option>)}
          </select>
        </div>
        <div>
          <label className="text-xs mb-1 block" style={{ color: 'var(--text-muted)' }}>Token B</label>
          <select value={tokenB} onChange={e => setTokenB(e.target.value)} className="input-field text-sm">
            {['VELO', 'USDC', 'wBTC', 'TEST'].map(t => <option key={t} value={t}>{t}</option>)}
          </select>
        </div>
      </div>
      <div className="grid grid-cols-2 gap-3">
        <div>
          <label className="text-xs mb-1 block" style={{ color: 'var(--text-muted)' }}>Amount A</label>
          <input type="text" value={amountA} onChange={e => setAmountA(e.target.value.replace(/[^0-9.]/g, ''))} placeholder="0.0" className="input-field text-sm"/>
        </div>
        <div>
          <label className="text-xs mb-1 block" style={{ color: 'var(--text-muted)' }}>Amount B</label>
          <input type="text" value={amountB} onChange={e => setAmountB(e.target.value.replace(/[^0-9.]/g, ''))} placeholder="0.0" className="input-field text-sm"/>
        </div>
      </div>
      {tokenA === tokenB && <p className="text-xs" style={{ color: '#ef4444' }}>Tokens must be different.</p>}
      <button onClick={handle} disabled={loading || !amountA || !amountB || tokenA === tokenB}
        className="btn-primary w-full py-3 text-sm">
        {loading ? 'Creating...' : 'Create Pair & Add Liquidity'}
      </button>
    </div>
  );
}

function AddLiquidityModal({ pools, onClose, onSuccess }: { pools: typeof POOLS; onClose: () => void; onSuccess: (p: typeof POOLS[0]) => void }) {
  const [poolId, setPoolId] = useState(pools[0].id);
  const [amountA, setAmountA] = useState('');
  const [amountB, setAmountB] = useState('');
  const [loading, setLoading] = useState(false);

  const pool = pools.find(p => p.id === poolId)!;

  const handle = async () => {
    if (!amountA || !amountB) return;
    setLoading(true);
    await new Promise(r => setTimeout(r, 2000));
    setLoading(false);
    onSuccess(pool);
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
      <div className="absolute inset-0 backdrop-blur-sm" style={{ backgroundColor: 'rgba(0,0,0,0.6)' }} onClick={onClose}/>
      <div className="relative glass-card rounded-2xl p-5 w-full max-w-md shadow-2xl">
        <div className="flex items-center justify-between mb-4">
          <h3 className="font-semibold">Add Liquidity</h3>
          <button onClick={onClose} style={{ color: 'var(--text-muted)' }}>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
          </button>
        </div>
        <div className="space-y-3">
          <div>
            <label className="text-xs mb-1 block" style={{ color: 'var(--text-muted)' }}>Pool</label>
            <select value={poolId} onChange={e => setPoolId(e.target.value)} className="input-field text-sm">
              {pools.map(p => <option key={p.id} value={p.id}>{p.tokenA.symbol}/{p.tokenB.symbol}</option>)}
            </select>
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div><label className="text-xs mb-1 block" style={{ color: 'var(--text-muted)' }}>{pool.tokenA.symbol}</label>
              <input type="text" value={amountA} onChange={e => setAmountA(e.target.value.replace(/[^0-9.]/g, ''))} placeholder="0.0" className="input-field text-sm"/>
            </div>
            <div><label className="text-xs mb-1 block" style={{ color: 'var(--text-muted)' }}>{pool.tokenB.symbol}</label>
              <input type="text" value={amountB} onChange={e => setAmountB(e.target.value.replace(/[^0-9.]/g, ''))} placeholder="0.0" className="input-field text-sm"/>
            </div>
          </div>
          <div className="rounded-xl p-3 text-xs" style={{ backgroundColor: 'rgba(0,0,0,0.15)', color: 'var(--text-muted)' }}>
            <p>TVL: {pool.tvl} · Fee: {pool.fee} · APR: {pool.apr}</p>
          </div>
          <button onClick={handle} disabled={loading || !amountA || !amountB} className="btn-primary w-full py-3 text-sm">
            {loading ? 'Adding...' : 'Add Liquidity'}
          </button>
        </div>
      </div>
    </div>
  );
}
