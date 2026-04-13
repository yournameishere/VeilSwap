// Wallet and blockchain hooks

'use client';

import { useState, useEffect, useCallback, useRef } from 'react';
import {
  connectWallet,
  disconnectWallet,
  getCurrentAccount,
  getBalance,
  isWalletAvailable,
  setNetwork,
  getTransactionStatus,
} from '@/lib/aleo';
import type { WalletState, Transaction } from '@/types';

const MAX_NOTIFICATIONS = 50;
const TX_POLL_INTERVAL = 5000;

export function useWallet() {
  const [walletState, setWalletState] = useState<WalletState>({
    address: null,
    connected: false,
    balance: 0n,
    records: [],
  });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const connect = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const address = await connectWallet();
      if (address) {
        const balance = await getBalance(address);
        setWalletState({
          address,
          connected: true,
          balance,
          records: [],
        });
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Connection failed');
    } finally {
      setLoading(false);
    }
  }, []);

  const disconnect = useCallback(async () => {
    await disconnectWallet();
    setWalletState({
      address: null,
      connected: false,
      balance: 0n,
      records: [],
    });
  }, []);

  const refreshBalance = useCallback(async () => {
    if (walletState.address) {
      const balance = await getBalance(walletState.address);
      setWalletState(prev => ({ ...prev, balance }));
    }
  }, [walletState.address]);

  useEffect(() => {
    const init = async () => {
      if (isWalletAvailable()) {
        const address = await getCurrentAccount();
        if (address) {
          const balance = await getBalance(address);
          setWalletState({
            address,
            connected: true,
            balance,
            records: [],
          });
        }
      }
    };
    init();
  }, []);

  useEffect(() => {
    if (!walletState.connected) return;
    const interval = setInterval(refreshBalance, 15000);
    return () => clearInterval(interval);
  }, [walletState.connected, refreshBalance]);

  return {
    ...walletState,
    loading,
    error,
    connect,
    disconnect,
    refreshBalance,
  };
}

export function useNetwork(networkName: 'testnet' | 'mainnet' = 'testnet') {
  useEffect(() => {
    setNetwork(networkName);
  }, [networkName]);
}

export function useTransactions() {
  const [transactions, setTransactions] = useState<Transaction[]>([]);
  const pollingRefs = useRef<Map<string, NodeJS.Timeout>>(new Map());

  const addTransaction = useCallback((tx: Transaction) => {
    setTransactions(prev => [tx, ...prev].slice(0, MAX_NOTIFICATIONS));
  }, []);

  const updateTransaction = useCallback((id: string, updates: Partial<Transaction>) => {
    setTransactions(prev =>
      prev.map(tx => tx.id === id ? { ...tx, ...updates } : tx)
    );
  }, []);

  const pollTransaction = useCallback(async (txId: string) => {
    if (pollingRefs.current.has(txId)) return;

    const poll = async () => {
      const status = await getTransactionStatus(txId);
      updateTransaction(txId, { status });
      if (status !== 'pending') {
        const interval = pollingRefs.current.get(txId);
        if (interval) clearInterval(interval);
        pollingRefs.current.delete(txId);
      }
    };

    pollingRefs.current.set(txId, setInterval(poll, TX_POLL_INTERVAL));
    await poll();
  }, [updateTransaction]);

  const clearCompleted = useCallback(() => {
    setTransactions(prev => prev.filter(tx => tx.status === 'pending'));
  }, []);

  useEffect(() => {
    return () => {
      pollingRefs.current.forEach(interval => clearInterval(interval));
    };
  }, []);

  return {
    transactions,
    addTransaction,
    updateTransaction,
    pollTransaction,
    clearCompleted,
  };
}

export function useNotifications() {
  const [notifications, setNotifications] = useState<import('@/types').Notification[]>([]);

  const addNotification = useCallback((
    type: 'success' | 'error' | 'info' | 'warning',
    title: string,
    message: string,
    autoClose = true
  ) => {
    const id = `notif_${Date.now()}_${Math.random().toString(36).slice(2)}`;
    const notification: import('@/types').Notification = {
      id,
      type,
      title,
      message,
      timestamp: Date.now(),
      autoClose,
    };
    setNotifications(prev => [...prev, notification].slice(-MAX_NOTIFICATIONS));

    if (autoClose) {
      setTimeout(() => {
        dismissNotification(id);
      }, 5000);
    }

    return id;
  }, []);

  const dismissNotification = useCallback((id: string) => {
    setNotifications(prev => prev.filter(n => n.id !== id));
  }, []);

  return { notifications, addNotification, dismissNotification };
}
