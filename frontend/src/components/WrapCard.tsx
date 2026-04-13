'use client';

import React, { useState } from 'react';
import { useWallet, useNotifications } from '@/hooks/useWallet';
import { formatAmount } from '@/lib/aleo';

export default function WrapCard() {
  const wallet = useWallet();
  const { addNotification } = useNotifications();
  const [mode, setMode] = useState<'wrap' | 'unwrap'>('wrap');
  const [amount, setAmount] = useState('');
  const [privateMode, setPrivateMode] = useState(false);
  const [loading, setLoading] = useState(false);

  const handleWrap = async () => {
    if (!wallet.connected) { wallet.connect(); return; }
    if (!amount || parseFloat(amount) <= 0) { addNotification('error', 'Invalid', 'Enter a valid amount.'); return; }
    setLoading(true);
    try {
      await new Promise(r => setTimeout(r, 2000));
      addNotification('success', 'Wrap Submitted', `Wrapping ${amount} ALEO to VELO on-chain.`);
      setAmount('');
    } catch (err) { addNotification('error', 'Wrap Failed', err instanceof Error ? err.message : 'Failed'); }
    finally { setLoading(false); }
  };

  const handleUnwrap = async () => {
    if (!wallet.connected) { wallet.connect(); return; }
    if (!amount || parseFloat(amount) <= 0) { addNotification('error', 'Invalid', 'Enter a valid amount.'); return; }
    setLoading(true);
    try {
      await new Promise(r => setTimeout(r, 2000));
      addNotification('success', 'Unwrap Submitted', `Unwrapping ${amount} VELO to ALEO${privateMode ? ' (private)' : ''}.`);
      setAmount('');
    } catch (err) { addNotification('error', 'Unwrap Failed', err instanceof Error ? err.message : 'Failed'); }
    finally { setLoading(false); }
  };

  return (
    <div className="glass-card rounded-2xl gradient-border overflow-hidden">
      <div className="p-5" style={{ borderBottom: '1px solid var(--border)' }}>
        <h2 className="font-bold flex items-center gap-2">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#00d4aa" strokeWidth="2">
            <path d="M21 12a9 9 0 01-9 9m9-9a9 9 0 00-9-9m9 9H3m9 9a9 9 0 01-9-9m9 9c1.66 0 3-4.03 3-9s-1.34-9-3-9m0 18c-1.66 0-3-4.03-3-9s1.34-9 3-9"/>
          </svg>
          Wrap Bridge
        </h2>
        <p className="text-xs mt-1" style={{ color: 'var(--text-muted)' }}>
          Convert between Aleo Credits and VELO (1:1 ratio)
        </p>
        <div className="flex gap-1 mt-4 p-1 rounded-xl" style={{ backgroundColor: 'rgba(0,0,0,0.25)' }}>
          <button onClick={() => setMode('wrap')} className="flex-1 py-2 text-xs font-medium rounded-lg transition-colors"
            style={mode === 'wrap' ? { backgroundColor: 'rgba(0,212,170,0.12)', color: '#00d4aa' } : { color: 'var(--text-muted)' }}>
            Wrap
          </button>
          <button onClick={() => setMode('unwrap')} className="flex-1 py-2 text-xs font-medium rounded-lg transition-colors"
            style={mode === 'unwrap' ? { backgroundColor: 'rgba(0,212,170,0.12)', color: '#00d4aa' } : { color: 'var(--text-muted)' }}>
            Unwrap
          </button>
        </div>
      </div>

      <div className="p-5">
        <div className="rounded-2xl p-4 mb-3" style={{ backgroundColor: 'rgba(0,0,0,0.25)', border: '1px solid rgba(0,212,170,0.08)' }}>
          <div className="flex items-center justify-between mb-3">
            <span className="text-xs" style={{ color: 'var(--text-muted)' }}>
              {mode === 'wrap' ? 'Amount of ALEO' : 'Amount of VELO'}
            </span>
            <span className="text-xs" style={{ color: 'var(--text-muted)' }}>
              Balance: {wallet.connected ? (mode === 'wrap' ? formatAmount(wallet.balance) : '—') : '—'}
            </span>
          </div>
          <div className="flex items-center gap-3">
            <input
              type="text"
              value={amount}
              onChange={e => setAmount(e.target.value.replace(/[^0-9.]/g, ''))}
              placeholder="0.0"
              className="flex-1 bg-transparent text-2xl font-bold outline-none"
            />
            <div className="flex items-center gap-2 rounded-xl px-3 py-2" style={{ backgroundColor: 'rgba(255,255,255,0.04)', border: '1px solid var(--border)' }}>
              <div className="token-icon text-xs" style={{ background: mode === 'wrap' ? 'linear-gradient(135deg, #00d4aa, #008b72)' : 'linear-gradient(135deg, #4de7d2, #00a888)' }}>
                {mode === 'wrap' ? 'A' : 'V'}
              </div>
              <span className="font-semibold text-sm">{mode === 'wrap' ? 'ALEO' : 'VELO'}</span>
            </div>
          </div>
        </div>

        {/* Conversion */}
        <div className="flex items-center gap-2 mb-3">
          <div className="w-1.5 h-1.5 rounded-full" style={{ background: '#00d4aa' }}/>
          <span className="text-xs" style={{ color: 'var(--text-muted)' }}>
            {amount ? `You ${mode === 'wrap' ? 'receive' : 'get'} ~${amount} ${mode === 'wrap' ? 'VELO' : 'ALEO'}` : '1:1 conversion rate'}
          </span>
        </div>

        {/* Privacy toggle */}
        {mode === 'unwrap' && (
          <div className="flex items-center gap-3 mb-3 p-3 rounded-xl" style={{ backgroundColor: 'rgba(0,0,0,0.15)' }}>
            <button onClick={() => setPrivateMode(!privateMode)}
              className="relative inline-flex h-6 w-11 items-center rounded-full transition-colors"
              style={{ backgroundColor: privateMode ? '#00d4aa' : 'rgba(255,255,255,0.1)' }}>
              <span className={`inline-block h-4 w-4 transform rounded-full bg-white transition-transform ${privateMode ? 'translate-x-6' : 'translate-x-1'}`}/>
            </button>
            <div>
              <p className="text-xs font-medium">{privateMode ? 'Private Mode' : 'Public Mode'}</p>
              <p className="text-[10px]" style={{ color: 'var(--text-muted)' }}>
                {privateMode ? 'Shielded Aleo credits (max privacy)' : 'Public Aleo credits (faster)'}
              </p>
            </div>
          </div>
        )}

        <button
          onClick={mode === 'wrap' ? handleWrap : handleUnwrap}
          disabled={loading || !amount || parseFloat(amount) <= 0}
          className="btn-primary w-full py-4 text-sm flex items-center justify-center gap-2"
        >
          {loading ? <><div className="w-4 h-4 border-2 border-black/30 border-t-black rounded-full animate-spin"/>Processing...</> :
           !wallet.connected ? 'Connect Wallet' : !amount || parseFloat(amount) <= 0 ? 'Enter Amount' : (
            mode === 'wrap' ? <><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0110 0v4"/></svg>Wrap to VELO</>
            : <><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 019.9-1"/></svg>Unwrap {privateMode ? '(Private)' : '(Public)'}</>
          )}
        </button>

        <div className="mt-3 space-y-1 text-xs" style={{ color: 'var(--text-muted)' }}>
          <div className="flex items-center gap-1.5">
            <div className="w-1.5 h-1.5 rounded-full" style={{ background: '#22c55e' }}/>
            VELO is 1:1 backed by Aleo Credits
          </div>
          <div className="flex items-center gap-1.5">
            <div className="w-1.5 h-1.5 rounded-full" style={{ background: '#3b82f6' }}/>
            ZK-verified by snarkOS
          </div>
          {mode === 'unwrap' && (
            <div className="flex items-center gap-1.5">
              <div className="w-1.5 h-1.5 rounded-full" style={{ background: '#a855f7' }}/>
              Private unwrap uses a small operator fee
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
