'use client';

import React, { useState } from 'react';
import { useWallet, useNotifications } from '@/hooks/useWallet';
import { formatAmount } from '@/lib/aleo';
import NotificationPanel from './NotificationPanel';

interface LayoutProps { children: React.ReactNode; }

export default function Layout({ children }: LayoutProps) {
  const wallet = useWallet();
  const { notifications, dismissNotification } = useNotifications();
  const [notifOpen, setNotifOpen] = useState(false);
  const [network, setNetwork] = useState<'testnet' | 'mainnet'>('testnet');

  const shortAddress = wallet.address
    ? `${wallet.address.slice(0, 6)}...${wallet.address.slice(-4)}`
    : null;

  return (
    <div className="min-h-screen text-[var(--text-primary)] grid-bg"
      style={{ backgroundColor: 'var(--bg-dark)' }}
    >
      {/* Ambient teal glow */}
      <div className="fixed top-0 left-1/4 w-[600px] h-[500px] pointer-events-none"
        style={{ background: 'radial-gradient(ellipse, rgba(0,212,170,0.07) 0%, transparent 70%)' }}
      />
      <div className="fixed bottom-0 right-1/4 w-[400px] h-[400px] pointer-events-none"
        style={{ background: 'radial-gradient(ellipse, rgba(0,168,136,0.05) 0%, transparent 70%)' }}
      />

      {/* Header */}
      <header style={{
        borderBottom: '1px solid var(--border)',
        backgroundColor: 'rgba(13,17,23,0.85)',
      }} className="sticky top-0 z-50 backdrop-blur-xl">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-16">
            {/* Logo */}
            <div className="flex items-center gap-3">
              <div className="relative">
                <div className="w-10 h-10 rounded-xl flex items-center justify-center"
                  style={{
                    background: 'linear-gradient(135deg, #00d4aa, #008b72)',
                    boxShadow: '0 0 20px rgba(0,212,170,0.35), 0 0 40px rgba(0,212,170,0.1)',
                  }}
                >
                  {/* Veil icon — abstract "V" shape */}
                  <svg width="22" height="22" viewBox="0 0 24 24" fill="none">
                    <path d="M4 4L9 14L12 8L15 14L20 4" stroke="#0d1117" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round"/>
                    <circle cx="20" cy="4" r="1.5" fill="#0d1117"/>
                    <circle cx="4" cy="4" r="1.5" fill="#0d1117"/>
                  </svg>
                </div>
                <div className="absolute -bottom-0.5 -right-0.5 w-3 h-3 rounded-full border-2 border-dark-500"
                  style={{ background: '#22c55e', boxShadow: '0 0 6px #22c55e' }}
                />
              </div>
              <div>
                <h1 className="text-lg font-bold tracking-tight" style={{ color: '#f0fdf9' }}>
                  VeilSwap
                </h1>
                <p className="text-[10px] tracking-widest uppercase" style={{ color: 'var(--text-muted)' }}>
                  Private AMM
                </p>
              </div>
            </div>

            {/* Nav */}
            <div className="hidden md:flex items-center gap-1 px-2 py-1 rounded-xl" style={{ backgroundColor: 'rgba(0,212,170,0.05)', border: '1px solid rgba(0,212,170,0.1)' }}>
              {['Swap', 'Pools', 'Tokens'].map((item) => (
                <button key={item} className="px-4 py-2 rounded-lg text-sm font-medium transition-all"
                  style={{ color: item === 'Swap' ? '#00d4aa' : 'var(--text-muted)' }}>
                  {item}
                </button>
              ))}
            </div>

            {/* Network toggle */}
            <div className="hidden sm:flex items-center gap-1 px-1 py-1 rounded-lg" style={{ backgroundColor: 'rgba(0,0,0,0.3)' }}>
              <button
                onClick={() => setNetwork('testnet')}
                className="px-3 py-1.5 rounded-md text-xs font-medium transition-all"
                style={network === 'testnet'
                  ? { backgroundColor: 'rgba(0,212,170,0.15)', color: '#00d4aa' }
                  : { color: 'var(--text-muted)' }
                }
              >Testnet</button>
              <button
                onClick={() => setNetwork('mainnet')}
                className="px-3 py-1.5 rounded-md text-xs font-medium transition-all"
                style={network === 'mainnet'
                  ? { backgroundColor: 'rgba(0,212,170,0.15)', color: '#00d4aa' }
                  : { color: 'var(--text-muted)' }
                }
              >Mainnet</button>
            </div>

            {/* Right side */}
            <div className="flex items-center gap-3">
              {/* Notif bell */}
              <button
                onClick={() => setNotifOpen(!notifOpen)}
                className="relative p-2 rounded-lg transition-colors hover:bg-white/[0.05]"
                style={{ color: 'var(--text-muted)' }}
              >
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9"/>
                  <path d="M13.73 21a2 2 0 01-3.46 0"/>
                </svg>
                {notifications.filter(n => n.type === 'error').length > 0 && (
                  <span className="absolute top-1 right-1 w-2 h-2 rounded-full" style={{ background: '#ef4444' }}/>
                )}
              </button>

              {/* Wallet */}
              {wallet.connected ? (
                <div className="flex items-center gap-3">
                  <div className="hidden sm:flex flex-col items-end">
                    <span className="text-xs font-mono" style={{ color: '#80eedf' }}>
                      {formatAmount(wallet.balance)} ALEO
                    </span>
                    <span className="text-[10px]" style={{ color: 'var(--text-muted)' }}>Credits</span>
                  </div>
                  <button
                    onClick={wallet.disconnect}
                    className="btn-secondary text-sm py-2 px-4 flex items-center gap-2"
                  >
                    <div className="w-5 h-5 rounded-full" style={{ background: 'linear-gradient(135deg, #00d4aa, #008b72)' }}/>
                    {shortAddress}
                  </button>
                </div>
              ) : (
                <button
                  onClick={wallet.connect}
                  disabled={wallet.loading}
                  className="btn-primary text-sm py-2 px-5 flex items-center gap-2"
                >
                  {wallet.loading ? (
                    <div className="w-4 h-4 border-2 border-black/30 border-t-black rounded-full animate-spin"/>
                  ) : (
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <rect x="2" y="4" width="20" height="16" rx="2"/>
                      <path d="M12 12h.01"/>
                      <path d="M17 12h.01"/>
                    </svg>
                  )}
                  Connect
                </button>
              )}
            </div>
          </div>
        </div>
      </header>

      {notifOpen && (
        <NotificationPanel
          notifications={notifications}
          onDismiss={dismissNotification}
          onClose={() => setNotifOpen(false)}
        />
      )}

      <main className="relative z-10">
        {children}
      </main>

      {/* Footer */}
      <footer style={{ borderTop: '1px solid var(--border)' }} className="py-8 mt-20 relative z-10">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 flex flex-col sm:flex-row items-center justify-between gap-4">
          <div className="text-center sm:text-left">
            <p className="text-sm" style={{ color: 'var(--text-muted)' }}>
              VeilSwap — Zero-Knowledge Private AMM on Aleo
            </p>
            <p className="text-xs mt-1" style={{ color: 'var(--text-muted)' }}>
              Powered by snarkOS · Verified on-chain · Privacy by default
            </p>
          </div>
          <div className="flex items-center gap-5">
            {['Docs', 'Explorer', 'GitHub'].map(link => (
              <a key={link} href="#" className="text-xs transition-colors hover:text-[#00d4aa]"
                style={{ color: 'var(--text-muted)' }}>
                {link}
              </a>
            ))}
          </div>
        </div>
      </footer>
    </div>
  );
}
