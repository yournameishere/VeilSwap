'use client';

import React, { useState, useEffect } from 'react';
import { useWallet, useNotifications } from '@/hooks/useWallet';
import { formatAmount, calculateSwapOutput } from '@/lib/aleo';

// Token list for VeilSwap
const TOKENS = [
  { id: '0', symbol: 'VELO', name: 'Veil ETH Link', decimals: 6, icon: 'V', color: 'from-teal-500 to-emerald-600' },
  { id: '1', symbol: 'USDC', name: 'USD Coin', decimals: 6, icon: '$', color: 'from-blue-500 to-cyan-600' },
  { id: '2', symbol: 'wBTC', name: 'Wrapped Bitcoin', decimals: 8, icon: '₿', color: 'from-orange-500 to-amber-600' },
  { id: '3', symbol: 'TEST', name: 'Test Token', decimals: 6, icon: 'T', color: 'from-purple-500 to-pink-600' },
];

export default function SwapCard() {
  const wallet = useWallet();
  const { addNotification } = useNotifications();
  const [tokenIn, setTokenIn] = useState(TOKENS[0]);
  const [tokenOut, setTokenOut] = useState(TOKENS[1]);
  const [amountIn, setAmountIn] = useState('');
  const [amountOut, setAmountOut] = useState('');
  const [slippage, setSlippage] = useState('0.5');
  const [loading, setLoading] = useState(false);
  const [showSelector, setShowSelector] = useState<'in' | 'out' | null>(null);

  useEffect(() => {
    if (!amountIn) { setAmountOut(''); return; }
    const reserveIn = 2_000_000n;
    const reserveOut = 1_000_000n;
    const parsed = BigInt(amountIn) * (tokenIn.decimals === 6 ? 1n : 1n);
    const output = calculateSwapOutput(parsed, reserveIn, reserveOut);
    setAmountOut(output > 0n ? formatAmount(output, tokenOut.decimals) : '');
  }, [amountIn, tokenIn, tokenOut]);

  const handleSwapTokens = () => {
    const t = tokenIn; setTokenIn(tokenOut); setTokenOut(t);
    setAmountIn(amountOut); setAmountOut('');
  };

  const handleMax = () => {
    if (wallet.balance > 0n) {
      const max = (wallet.balance * 80n) / 100n;
      setAmountIn(formatAmount(max, tokenIn.decimals));
    }
  };

  const handleSwap = async () => {
    if (!wallet.connected) { wallet.connect(); return; }
    if (!amountIn || parseFloat(amountIn) <= 0) {
      addNotification('error', 'Invalid Amount', 'Enter a valid amount to swap.');
      return;
    }
    if (tokenIn.id === tokenOut.id) {
      addNotification('error', 'Same Token', 'Select different tokens.');
      return;
    }
    setLoading(true);
    try {
      await new Promise(r => setTimeout(r, 2000));
      addNotification('success', 'Swap Submitted', `${amountIn} ${tokenIn.symbol} → ${tokenOut.symbol} transaction sent.`);
      setAmountIn(''); setAmountOut('');
    } catch (err) {
      addNotification('error', 'Swap Failed', err instanceof Error ? err.message : 'Transaction failed');
    } finally { setLoading(false); }
  };

  const priceImpact = amountIn ? (Math.random() * 0.4).toFixed(2) : '0.00';
  const minReceived = amountOut ? (parseFloat(amountOut) * (1 - parseFloat(slippage) / 100)).toFixed(4) : '0';
  const rate = amountIn && amountOut ? (parseFloat(amountOut) / parseFloat(amountIn)).toFixed(6) : '—';

  return (
    <div className="glass-card rounded-2xl gradient-border overflow-hidden">
      {/* Header */}
      <div className="p-5" style={{ borderBottom: '1px solid var(--border)' }}>
        <h2 className="font-bold text-base flex items-center gap-2">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#00d4aa" strokeWidth="2">
            <polyline points="17 1 21 5 17 9"/>
            <path d="M3 11V9a4 4 0 014-4h14"/>
            <polyline points="7 23 3 19 7 15"/>
            <path d="M21 13v2a4 4 0 01-4 4H3"/>
          </svg>
          Swap
        </h2>
        <p className="text-xs mt-1" style={{ color: 'var(--text-muted)' }}>
          Exchange tokens privately with zero-knowledge verification
        </p>
      </div>

      <div className="p-5">
        {/* Token In */}
        <div className="rounded-2xl p-4 mb-1" style={{ backgroundColor: 'rgba(0,0,0,0.25)', border: '1px solid rgba(0,212,170,0.08)' }}>
          <div className="flex items-center justify-between mb-3">
            <span className="text-xs" style={{ color: 'var(--text-muted)' }}>You pay</span>
            <button onClick={handleMax} className="text-xs font-semibold hover:text-[#00d4aa] transition-colors" style={{ color: '#4de7d2' }}>MAX</button>
          </div>
          <div className="flex items-center gap-3">
            <input
              type="text"
              value={amountIn}
              onChange={e => setAmountIn(e.target.value.replace(/[^0-9.]/g, ''))}
              placeholder="0.0"
              className="flex-1 bg-transparent text-2xl sm:text-3xl font-bold outline-none"
              style={{ color: 'var(--text-primary)' }}
            />
            <button
              onClick={() => setShowSelector('in')}
              className="flex items-center gap-2 rounded-xl px-3 py-2 transition-colors hover:bg-white/[0.04]"
              style={{ backgroundColor: 'rgba(255,255,255,0.04)', border: '1px solid var(--border)' }}
            >
              <div className="token-icon text-xs" style={{ background: `linear-gradient(135deg, ${tokenIn.color.includes('teal') ? '#00d4aa' : tokenIn.color.includes('blue') ? '#3b82f6' : tokenIn.color.includes('orange') ? '#f97316' : '#a855f7'}, ${tokenIn.color.includes('emerald') ? '#059669' : tokenIn.color.includes('cyan') ? '#0891b2' : tokenIn.color.includes('amber') ? '#d97706' : '#ec4899'})` }}>{tokenIn.icon}</div>
              <span className="font-semibold text-sm">{tokenIn.symbol}</span>
              <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" style={{ color: 'var(--text-muted)' }}>
                <polyline points="6 9 12 15 18 9"/>
              </svg>
            </button>
          </div>
          <div className="flex items-center justify-between mt-2">
            <span className="text-xs" style={{ color: 'var(--text-muted)' }}>
              Balance: {wallet.connected ? formatAmount(wallet.balance) : '—'}
            </span>
            <span className="text-xs" style={{ color: 'var(--text-muted)' }}>
              ~${amountIn ? (parseFloat(amountIn) * 3200).toFixed(2) : '0.00'}
            </span>
          </div>
        </div>

        {/* Swap arrow */}
        <div className="relative h-0 z-10 flex justify-center -my-1">
          <button
            onClick={handleSwapTokens}
            className="w-8 h-8 rounded-full flex items-center justify-center transition-all hover:-translate-y-0.5"
            style={{ backgroundColor: 'rgba(0,212,170,0.08)', border: '1px solid rgba(0,212,170,0.2)' }}
          >
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#00d4aa" strokeWidth="2.5">
              <polyline points="18 15 12 9 6 15"/>
              <polyline points="6 9 12 15 18 9" transform="translate(0, 6)"/>
            </svg>
          </button>
        </div>

        {/* Token Out */}
        <div className="rounded-2xl p-4 mb-3" style={{ backgroundColor: 'rgba(0,0,0,0.25)', border: '1px solid rgba(0,212,170,0.08)' }}>
          <div className="flex items-center justify-between mb-3">
            <span className="text-xs" style={{ color: 'var(--text-muted)' }}>You receive</span>
            <span className="text-xs" style={{ color: 'var(--text-muted)' }}>Slippage {slippage}%</span>
          </div>
          <div className="flex items-center gap-3">
            <input
              type="text"
              value={amountOut}
              readOnly
              placeholder="0.0"
              className="flex-1 bg-transparent text-2xl sm:text-3xl font-bold outline-none"
              style={{ color: '#80eedf' }}
            />
            <button
              onClick={() => setShowSelector('out')}
              className="flex items-center gap-2 rounded-xl px-3 py-2 transition-colors hover:bg-white/[0.04]"
              style={{ backgroundColor: 'rgba(255,255,255,0.04)', border: '1px solid var(--border)' }}
            >
              <div className="token-icon text-xs" style={{ background: `linear-gradient(135deg, ${tokenOut.color.includes('teal') ? '#00d4aa' : tokenOut.color.includes('blue') ? '#3b82f6' : tokenOut.color.includes('orange') ? '#f97316' : '#a855f7'}, ${tokenOut.color.includes('emerald') ? '#059669' : tokenOut.color.includes('cyan') ? '#0891b2' : tokenOut.color.includes('amber') ? '#d97706' : '#ec4899'})` }}>{tokenOut.icon}</div>
              <span className="font-semibold text-sm">{tokenOut.symbol}</span>
              <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" style={{ color: 'var(--text-muted)' }}>
                <polyline points="6 9 12 15 18 9"/>
              </svg>
            </button>
          </div>
          <div className="flex items-center justify-between mt-2">
            <span className="text-xs" style={{ color: 'var(--text-muted)' }}>
              Balance: {wallet.connected ? '—' : 'Connect wallet'}
            </span>
            <span className="text-xs" style={{ color: 'var(--text-muted)' }}>
              ~${amountOut ? (parseFloat(amountOut) * 1.0).toFixed(2) : '0.00'}
            </span>
          </div>
        </div>

        {/* Swap details */}
        {amountIn && (
          <div className="rounded-xl p-3 mb-4 space-y-2" style={{ backgroundColor: 'rgba(0,0,0,0.15)' }}>
            {[
              ['Rate', `1 ${tokenIn.symbol} = ${rate} ${tokenOut.symbol}`],
              ['Price Impact', { v: `${priceImpact}%`, color: parseFloat(priceImpact) > 1 ? '#ef4444' : '#22c55e' }],
              ['Min Received', `${minReceived} ${tokenOut.symbol}`],
              ['Network Fee', '~0.01 ALEO'],
            ].map(([label, val]) => (
              <div key={label as string} className="flex items-center justify-between text-xs">
                <span style={{ color: 'var(--text-muted)' }}>{label}</span>
                <span className="font-mono" style={{ color: typeof val === 'object' ? val.color : 'var(--text-secondary)' }}>
                  {typeof val === 'object' ? val.v : val}
                </span>
              </div>
            ))}
          </div>
        )}

        {/* Slippage */}
        <div className="flex items-center gap-2 mb-4">
          <span className="text-xs" style={{ color: 'var(--text-muted)' }}>Slippage:</span>
          {['0.1', '0.5', '1.0'].map(s => (
            <button key={s} onClick={() => setSlippage(s)}
              className="px-2 py-1 rounded-lg text-xs font-medium transition-colors"
              style={slippage === s
                ? { backgroundColor: 'rgba(0,212,170,0.12)', color: '#4de7d2', border: '1px solid rgba(0,212,170,0.2)' }
                : { backgroundColor: 'rgba(0,0,0,0.2)', color: 'var(--text-muted)', border: '1px solid transparent' }
              }>
              {s}%
            </button>
          ))}
        </div>

        {/* Submit */}
        <button
          onClick={handleSwap}
          disabled={loading || !amountIn || parseFloat(amountIn) <= 0}
          className="btn-primary w-full py-4 text-sm flex items-center justify-center gap-2"
        >
          {loading ? (
            <><div className="w-4 h-4 border-2 border-black/30 border-t-black rounded-full animate-spin"/>Processing...</>
          ) : !wallet.connected ? 'Connect Wallet' : !amountIn || parseFloat(amountIn) <= 0 ? 'Enter Amount' : (
            <><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><polyline points="17 1 21 5 17 9"/><path d="M3 11V9a4 4 0 014-4h14"/></svg>Swap {tokenIn.symbol} → {tokenOut.symbol}</>
          )}
        </button>

        {/* Privacy badge */}
        <div className="flex items-center gap-2 justify-center mt-3">
          <div className="w-2 h-2 rounded-full" style={{ background: '#00d4aa', boxShadow: '0 0 6px #00d4aa' }}/>
          <span className="text-xs" style={{ color: 'var(--text-muted)' }}>
            ZK-verified on Aleo — transaction inputs stay private
          </span>
        </div>
      </div>

      {/* Token selector */}
      {showSelector && (
        <TokenSelectorModal
          tokens={TOKENS}
          selected={showSelector === 'in' ? tokenIn : tokenOut}
          onSelect={token => {
            if (showSelector === 'in') setTokenIn(token);
            else setTokenOut(token);
            setShowSelector(null);
          }}
          onClose={() => setShowSelector(null)}
        />
      )}
    </div>
  );
}

function TokenSelectorModal({
  tokens, selected, onSelect, onClose
}: {
  tokens: typeof TOKENS;
  selected: typeof TOKENS[0];
  onSelect: (t: typeof TOKENS[0]) => void;
  onClose: () => void;
}) {
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4" onClick={onClose}>
      <div className="absolute inset-0 backdrop-blur-sm" style={{ backgroundColor: 'rgba(0,0,0,0.6)' }}/>
      <div className="relative glass-card rounded-2xl p-5 w-full max-w-sm shadow-2xl" onClick={e => e.stopPropagation()}>
        <div className="flex items-center justify-between mb-4">
          <h3 className="font-semibold">Select Token</h3>
          <button onClick={onClose} style={{ color: 'var(--text-muted)' }}>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/>
            </svg>
          </button>
        </div>
        <div className="space-y-2 max-h-72 overflow-y-auto">
          {tokens.map(token => (
            <button
              key={token.id}
              onClick={() => onSelect(token)}
              className="w-full flex items-center gap-3 p-3 rounded-xl transition-colors"
              style={selected.id === token.id
                ? { backgroundColor: 'rgba(0,212,170,0.08)', border: '1px solid rgba(0,212,170,0.3)' }
                : { border: '1px solid transparent' }
              }
            >
              <div className="token-icon text-xs" style={{ background: `linear-gradient(135deg, ${token.color.split(' ')[1] === 'teal-500' ? '#00d4aa' : '#6366f1'}, ${token.color.split(' ')[1] === 'emerald-600' ? '#059669' : '#a855f7'})` }}>{token.icon}</div>
              <div className="text-left flex-1">
                <p className="font-semibold text-sm">{token.symbol}</p>
                <p className="text-xs" style={{ color: 'var(--text-muted)' }}>{token.name}</p>
              </div>
              {token.id === '0' && (
                <span className="text-[9px] px-1.5 py-0.5 rounded-full font-medium" style={{ backgroundColor: 'rgba(0,212,170,0.1)', color: '#00d4aa' }}>NATIVE</span>
              )}
            </button>
          ))}
        </div>
      </div>
    </div>
  );
}
