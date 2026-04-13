'use client';

import React, { useState } from 'react';
import { useWallet, useNotifications } from '@/hooks/useWallet';

const TOKENS = [
  { id: '0', symbol: 'VELO', name: 'Veil ETH Link', decimals: 6, supply: '1,000,000', icon: 'V', bg: 'from-teal-500 to-emerald-600', admin: 'veilswap...admin' },
  { id: '1', symbol: 'USDC', name: 'USD Coin', decimals: 6, supply: '500,000', icon: '$', bg: 'from-blue-500 to-cyan-600', admin: 'veilswap...admin' },
  { id: '2', symbol: 'wBTC', name: 'Wrapped Bitcoin', decimals: 8, supply: '100,000', icon: '₿', bg: 'from-orange-500 to-amber-600', admin: 'veilswap...admin' },
  { id: '3', symbol: 'TEST', name: 'Test Token', decimals: 6, supply: '250,000', icon: 'T', bg: 'from-purple-500 to-pink-600', admin: 'veilswap...admin' },
];

export default function TokenCard() {
  const wallet = useWallet();
  const { addNotification } = useNotifications();
  const [expanded, setExpanded] = useState<string | null>(null);
  const [showCreate, setShowCreate] = useState(false);

  return (
    <div className="glass-card rounded-2xl gradient-border overflow-hidden">
      <div className="p-5" style={{ borderBottom: '1px solid var(--border)' }}>
        <div className="flex items-center justify-between">
          <h2 className="font-bold flex items-center gap-2">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#00d4aa" strokeWidth="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 6v12M6 12h12"/>
            </svg>
            Tokens
          </h2>
          <button onClick={() => setShowCreate(true)} className="text-xs font-medium hover:text-[#00d4aa] transition-colors" style={{ color: '#4de7d2' }}>
            + Deploy
          </button>
        </div>
      </div>

      <div className="p-3 space-y-1 max-h-[380px] overflow-y-auto">
        {TOKENS.map(token => (
          <div key={token.id}>
            <button
              onClick={() => setExpanded(expanded === token.id ? null : token.id)}
              className="w-full flex items-center gap-3 p-3 rounded-xl transition-colors hover:bg-white/[0.03] text-left"
            >
              <div className="token-icon text-xs" style={{ background: `linear-gradient(135deg, ${token.bg.includes('teal') ? '#00d4aa' : token.bg.includes('blue') ? '#3b82f6' : token.bg.includes('orange') ? '#f97316' : '#a855f7'}, ${token.bg.includes('emerald') ? '#059669' : token.bg.includes('cyan') ? '#0891b2' : '#ec4899'})` }}>{token.icon}</div>
              <div className="flex-1 min-w-0">
                <div className="flex items-center gap-2">
                  <span className="font-semibold text-sm">{token.symbol}</span>
                  {token.id === '0' && <span className="text-[9px] px-1.5 py-0.5 rounded-full font-medium" style={{ backgroundColor: 'rgba(0,212,170,0.1)', color: '#00d4aa' }}>NATIVE</span>}
                </div>
                <p className="text-xs truncate" style={{ color: 'var(--text-muted)' }}>{token.name}</p>
              </div>
              <div className="text-right flex-shrink-0">
                <p className="font-mono text-sm" style={{ color: 'var(--text-secondary)' }}>
                  {wallet.connected ? token.supply : '—'}
                </p>
                <p className="text-[10px]" style={{ color: 'var(--text-muted)' }}>{token.decimals} decimals</p>
              </div>
            </button>

            {expanded === token.id && (
              <div className="px-3 pb-3" style={{ borderTop: '1px solid var(--border)' }}>
                <div className="pt-3 grid grid-cols-2 gap-3 text-xs mb-3">
                  <div><p style={{ color: 'var(--text-muted)' }}>Total Supply</p><p className="font-mono font-semibold">{token.supply}</p></div>
                  <div><p style={{ color: 'var(--text-muted)' }}>Token ID</p><p className="font-mono font-semibold">{token.id}field</p></div>
                  <div><p style={{ color: 'var(--text-muted)' }}>Decimals</p><p className="font-mono font-semibold">{token.decimals}</p></div>
                  <div><p style={{ color: 'var(--text-muted)' }}>Admin</p><p className="font-mono font-semibold text-[10px]">{token.admin}</p></div>
                </div>
                {wallet.connected && (
                  <div className="flex gap-2">
                    <button className="flex-1 btn-primary text-xs py-2">Transfer</button>
                    {token.id !== '0' && <button className="flex-1 btn-secondary text-xs py-2">Faucet</button>}
                  </div>
                )}
              </div>
            )}
          </div>
        ))}
      </div>

      {showCreate && (
        <CreateTokenModal onClose={() => setShowCreate(false)} />
      )}
    </div>
  );
}

function CreateTokenModal({ onClose }: { onClose: () => void }) {
  const wallet = useWallet();
  const { addNotification } = useNotifications();
  const [name, setName] = useState('');
  const [symbol, setSymbol] = useState('');
  const [decimals, setDecimals] = useState('6');
  const [supply, setSupply] = useState('');
  const [loading, setLoading] = useState(false);

  const handle = async () => {
    if (!name || !symbol || !supply) {
      addNotification('error', 'Missing Fields', 'Fill in all required fields.');
      return;
    }
    setLoading(true);
    try {
      await new Promise(r => setTimeout(r, 3000));
      addNotification('success', 'Token Deployed', `${name} (${symbol}) deployed on Aleo.`);
      onClose();
    } catch (err) {
      addNotification('error', 'Deploy Failed', err instanceof Error ? err.message : 'Failed');
    } finally { setLoading(false); }
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
      <div className="absolute inset-0 backdrop-blur-sm" style={{ backgroundColor: 'rgba(0,0,0,0.6)' }} onClick={onClose}/>
      <div className="relative glass-card rounded-2xl p-5 w-full max-w-md shadow-2xl">
        <div className="flex items-center justify-between mb-4">
          <h3 className="font-semibold">Deploy Token</h3>
          <button onClick={onClose} style={{ color: 'var(--text-muted)' }}>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
          </button>
        </div>
        <div className="space-y-3">
          <div>
            <label className="text-xs mb-1 block" style={{ color: 'var(--text-muted)' }}>Token Name *</label>
            <input type="text" value={name} onChange={e => setName(e.target.value)} placeholder="My Private Token" className="input-field text-sm"/>
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div><label className="text-xs mb-1 block" style={{ color: 'var(--text-muted)' }}>Symbol *</label>
              <input type="text" value={symbol} onChange={e => setSymbol(e.target.value.toUpperCase())} placeholder="MPT" className="input-field text-sm"/>
            </div>
            <div><label className="text-xs mb-1 block" style={{ color: 'var(--text-muted)' }}>Decimals</label>
              <input type="text" value={decimals} onChange={e => setDecimals(e.target.value.replace(/[^0-9]/g, ''))} placeholder="6" className="input-field text-sm"/>
            </div>
          </div>
          <div>
            <label className="text-xs mb-1 block" style={{ color: 'var(--text-muted)' }}>Total Supply *</label>
            <input type="text" value={supply} onChange={e => setSupply(e.target.value.replace(/[^0-9]/g, ''))} placeholder="1000000" className="input-field text-sm"/>
          </div>
          {name && symbol && (
            <div className="rounded-xl p-3 flex items-center gap-3" style={{ backgroundColor: 'rgba(0,0,0,0.2)' }}>
              <div className="token-icon text-sm" style={{ background: 'linear-gradient(135deg, #00d4aa, #059669)' }}>{symbol[0]}</div>
              <div><p className="text-sm font-semibold">{name}</p><p className="text-xs" style={{ color: 'var(--text-muted)' }}>{symbol} · {decimals} decimals · {supply} total</p></div>
            </div>
          )}
          <div className="rounded-xl p-3 text-xs" style={{ backgroundColor: 'rgba(0,212,170,0.05)', border: '1px solid rgba(0,212,170,0.15)', color: 'var(--text-muted)' }}>
            <p>Deploys a new token on Aleo. You receive the total supply as admin. Fee: ~0.015 ALEO</p>
          </div>
          <button onClick={handle} disabled={loading || !name || !symbol || !supply}
            className="btn-primary w-full py-3 text-sm flex items-center justify-center gap-2">
            {loading ? <><div className="w-4 h-4 border-2 border-black/30 border-t-black rounded-full animate-spin"/>Deploying on-chain...</> : !wallet.connected ? 'Connect Wallet' : 'Deploy Token'}
          </button>
        </div>
      </div>
    </div>
  );
}
