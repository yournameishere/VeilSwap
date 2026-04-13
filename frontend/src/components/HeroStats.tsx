'use client';

import React, { useState, useEffect } from 'react';

export default function HeroStats() {
  const [mounted, setMounted] = useState(false);
  useEffect(() => setMounted(true), []);

  const stats = [
    { label: 'Total Value Locked', value: '$1,847,293', change: '+18.2%', positive: true, icon: (
      <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#00d4aa" strokeWidth="2">
        <rect x="2" y="7" width="20" height="14" rx="2"/><path d="M16 7V5a2 2 0 00-2-2h-4a2 2 0 00-2 2v2"/>
      </svg>
    )},
    { label: '24h Volume', value: '$234,891', change: '+9.4%', positive: true, icon: (
      <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#00d4aa" strokeWidth="2">
        <polyline points="22 12 18 12 15 21 9 3 6 12 2 12"/>
      </svg>
    )},
    { label: 'Total Swaps', value: '48,293', change: '+1,247', positive: true, icon: (
      <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#00d4aa" strokeWidth="2">
        <polyline points="17 1 21 5 17 9"/><path d="M3 11V9a4 4 0 014-4h14"/><polyline points="7 23 3 19 7 15"/><path d="M21 13v2a4 4 0 01-4 4H3"/>
      </svg>
    )},
    { label: 'Active Pools', value: '34', change: '+4', positive: true, icon: (
      <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#00d4aa" strokeWidth="2">
        <path d="M8 3H5a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-3"/><path d="M18 3l3 3-10 10-4 1 1-4L18 3z"/>
      </svg>
    )},
  ];

  return (
    <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
      {stats.map((stat, i) => (
        <div
          key={i}
          className="glass-card rounded-2xl p-5 gradient-border"
          style={{ animationDelay: `${i * 100}ms` }}
        >
          <div className="flex items-center justify-between mb-3">
            <p className="text-xs uppercase tracking-wider" style={{ color: 'var(--text-muted)' }}>{stat.label}</p>
            <div className="w-7 h-7 rounded-lg flex items-center justify-center" style={{ backgroundColor: 'rgba(0,212,170,0.08)' }}>
              {stat.icon}
            </div>
          </div>
          <p className="text-xl sm:text-2xl font-bold font-mono">
            {mounted ? <span className="shimmer rounded">{stat.value}</span> : '—'}
          </p>
          <div className="flex items-center gap-1 mt-2 text-xs" style={{ color: stat.positive ? '#22c55e' : '#ef4444' }}>
            <svg width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              {stat.positive
                ? <polyline points="18 15 12 9 6 15"/>
                : <polyline points="6 9 12 15 18 9"/>
              }
            </svg>
            {stat.change}
          </div>
        </div>
      ))}
    </div>
  );
}
