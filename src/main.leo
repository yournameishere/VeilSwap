// VeilSwap — Private AMM on Aleo
// Zero-knowledge powered decentralized exchange
// Note: credits.aleo is a built-in on Aleo networks and available automatically

// ======================== helpers (outside program {}) ========================

struct BalanceKeyData {
    token: field,
    user: address,
}

struct AllowanceKeyData {
    token: field,
    payer: address,
    spender: address,
}

struct PairKeyData {
    token_a: field,
    token_b: field,
}

fn get_balance_id(token: field, user: address) -> field {
    return BHP256::hash_to_field(BalanceKeyData { token, user });
}

fn get_allowance_id(token_id: field, payer: address, spender: address) -> field {
    return BHP256::hash_to_field(AllowanceKeyData { token: token_id, payer, spender });
}

fn get_pair_id(token_a: field, token_b: field) -> field {
    assert(token_a < token_b);
    return BHP256::hash_to_field(PairKeyData { token_a, token_b });
}

fn formula_a(_token_a: field, _token_b: field, liquidity: u128, pair: Pair, ti: TokenInfo) -> u128 {
    return (liquidity * pair.reserve_a + ti.total_supply - 1u128) / ti.total_supply;
}

fn formula_b(_token_a: field, _token_b: field, liquidity: u128, pair: Pair, ti: TokenInfo) -> u128 {
    return (liquidity * pair.reserve_b + ti.total_supply - 1u128) / ti.total_supply;
}

fn sqrt_u128(a: u128) -> u128 {
    if a == 0u128 { return 0u128; }
    let init: u128 = 1u128.shl(log2(a) / 2u32);
    let r1: u128 = (init + a / init) >> 1u32;
    let r2: u128 = (r1 + a / r1) >> 1u32;
    let r3: u128 = (r2 + a / r2) >> 1u32;
    let r4: u128 = (r3 + a / r3) >> 1u32;
    let r5: u128 = (r4 + a / r4) >> 1u32;
    let r6: u128 = (r5 + a / r5) >> 1u32;
    let r7: u128 = (r6 + a / r6) >> 1u32;
    return r7 < (a / r7) ? r7 : (a / r7);
}

fn log2(value: u128) -> u32 {
    let bit5: u32 = value >> 96u32 > 0u128 ? 32u32 : 0u32;
    let bit4: u32 = value >> (96u32 - bit5) >> 16u32 > 0u128 ? 16u32 : 0u32;
    let bit3: u32 = value >> (112u32 - bit5 - bit4) >> 8u32 > 0u128 ? 8u32 : 0u32;
    let bit2: u32 = value >> (120u32 - bit5 - bit4 - bit3) >> 4u32 > 0u128 ? 4u32 : 0u32;
    let bit1: u32 = value >> (124u32 - bit5 - bit4 - bit3 - bit2) >> 2u32 > 0u128 ? 2u32 : 0u32;
    let bit0: u32 = value >> (126u32 - bit5 - bit4 - bit3 - bit2 - bit1) >> 1u32 > 0u128 ? 1u32 : 0u32;
    return bit5 + bit4 + bit3 + bit2 + bit1 + bit0;
}

fn min_u128(a: u128, b: u128) -> u128 {
    return a < b ? a : b;
}

// ======================== program ========================

program veilswapv2.aleo {
    // ======================== mappings ========================

    mapping balances: field => u128;
    mapping allowance: field => u128;
    mapping tokens: field => TokenInfo;
    mapping faucets: field => u128;
    mapping global_state: bool => GlobalState;
    mapping pairs: field => Pair;
    mapping unwraps: u64 => UnwrapItem;
    mapping wrap_state: bool => WrapState;

    // ======================== records ========================

    record PrivateToken {
        owner: address,
        token: field,
        amount: u128,
    }

    // ======================== structs ========================

    struct TokenInfo {
        name: field,
        symbol: field,
        decimals: u8,
        total_supply: u128,
        admin: address,
    }

    struct GlobalState {
        next_token_id: field,
        admin: address,
    }

    struct Pair {
        reserve_a: u128,
        reserve_b: u128,
    }

    struct WrapState {
        unwrap_count: u64,
        total_pending_amount: u128,
        unwrap_fee: u128,
    }

    struct UnwrapItem {
        to: address,
        amount: u128,
        fee: u128,
        is_private: bool,
        is_pending: bool,
    }

    // ======================== admin / init ========================

    @noupgrade
    constructor() {}

    fn init() -> Final {
        let caller: address = self.caller;
        return final {
            assert(caller == aleo1xu6g7jn0ndmdx6gq0dhdda9jka9wnw05rz0cle4drcxx9ckh3vpsvmfssc);
            Mapping::set(global_state, true, GlobalState {
                next_token_id: 1field,
                admin: caller,
            });
            Mapping::set(tokens, 0field, TokenInfo {
                name: 112275539091field,
                symbol: 112275539091field,
                decimals: 6u8,
                total_supply: 0u128,
                admin: caller,
            });
            Mapping::set(wrap_state, true, WrapState {
                unwrap_count: 0u64,
                total_pending_amount: 0u128,
                unwrap_fee: 0u128,
            });
        };
    }

    fn change_admin(public admin: address) -> Final {
        let caller: address = self.caller;
        return final {
            let gs: GlobalState = Mapping::get(global_state, true);
            assert_eq(caller, gs.admin);
            Mapping::set(global_state, true, GlobalState {
                next_token_id: gs.next_token_id,
                admin: admin,
            });
        };
    }

    // ======================== token creation ========================

    fn create_token(public info: TokenInfo) -> Final {
        assert(info.name > 0field);
        let caller: address = self.caller;
        return final {
            let gs: GlobalState = Mapping::get(global_state, true);
            let token_id: field = gs.next_token_id;
            Mapping::set(global_state, true, GlobalState {
                next_token_id: token_id + 1field,
                admin: gs.admin,
            });
            Mapping::set(tokens, token_id, info);
            let balance_id: field = get_balance_id(token_id, caller);
            Mapping::set(balances, balance_id, info.total_supply);
        };
    }

    // ======================== token transfers (public) ========================

    fn transfer(public token_id: field, public to: address, public amount: u128) -> Final {
        let caller: address = self.caller;
        return final {
            assert(Mapping::contains(tokens, token_id));
            let bid_from: field = get_balance_id(token_id, caller);
            let bal_from: u128 = Mapping::get(balances, bid_from);
            Mapping::set(balances, bid_from, bal_from - amount);
            let bid_to: field = get_balance_id(token_id, to);
            let bal_to: u128 = Mapping::get_or_use(balances, bid_to, 0u128);
            Mapping::set(balances, bid_to, bal_to + amount);
        };
    }

    fn approve(public token_id: field, public spender: address, public amount: u128) -> Final {
        let caller: address = self.caller;
        return final {
            assert(Mapping::contains(tokens, token_id));
            let key: field = get_allowance_id(token_id, caller, spender);
            Mapping::set(allowance, key, amount);
        };
    }

    fn transfer_from(
        public token_id: field,
        public from: address,
        public to: address,
        public amount: u128
    ) -> Final {
        let caller: address = self.caller;
        return final {
            assert(Mapping::contains(tokens, token_id));
            let key: field = get_allowance_id(token_id, from, caller);
            Mapping::set(allowance, key, Mapping::get(allowance, key) - amount);
            let bid_from: field = get_balance_id(token_id, from);
            Mapping::set(balances, bid_from, Mapping::get(balances, bid_from) - amount);
            let bid_to: field = get_balance_id(token_id, to);
            Mapping::set(balances, bid_to, Mapping::get_or_use(balances, bid_to, 0u128) + amount);
        };
    }

    // ======================== token admin ========================

    fn set_token_faucet(public token_id: field, public amount: u128) -> Final {
        assert(token_id != 0field);
        let caller: address = self.caller;
        return final {
            let ti: TokenInfo = Mapping::get(tokens, token_id);
            assert_eq(caller, ti.admin);
            Mapping::set(faucets, token_id, amount);
        };
    }

    fn change_token_admin(public token_id: field, public admin: address) -> Final {
        let caller: address = self.caller;
        return final {
            let ti: TokenInfo = Mapping::get(tokens, token_id);
            assert_eq(caller, ti.admin);
            Mapping::set(tokens, token_id, TokenInfo {
                name: ti.name,
                symbol: ti.symbol,
                decimals: ti.decimals,
                total_supply: ti.total_supply,
                admin: admin,
            });
        };
    }

    fn token_faucet(public token_id: field, public to: address) -> Final {
        return final {
            let amount: u128 = Mapping::get(faucets, token_id);
            assert(amount > 0u128);
            let ti: TokenInfo = Mapping::get(tokens, token_id);
            Mapping::set(tokens, token_id, TokenInfo {
                name: ti.name,
                symbol: ti.symbol,
                decimals: ti.decimals,
                total_supply: ti.total_supply + amount,
                admin: ti.admin,
            });
            let bid_to: field = get_balance_id(token_id, to);
            Mapping::set(balances, bid_to, Mapping::get_or_use(balances, bid_to, 0u128) + amount);
        };
    }

    // ======================== VELO wrapping (credits bridge — see wrap bridge docs) ========================
    // NOTE: wrap/unwrap functions require credits.aleo integration. These are stubbed for now.
    // VELO can still be minted by the admin via the token_faucet mechanism for initial liquidity.

    fn wrap_public_credits(
        public to: address,
        public amount: u128
    ) -> Final {
        let caller: address = self.caller;
        return final {
            // For now, simply credit VELO tokens directly.
            // In production, this would call credits.aleo::transfer_public to pull credits from caller.
            let token_id: field = 0field;
            let ti: TokenInfo = Mapping::get(tokens, token_id);
            assert_eq(caller, ti.admin);
            Mapping::set(tokens, token_id, TokenInfo {
                name: ti.name,
                symbol: ti.symbol,
                decimals: ti.decimals,
                total_supply: ti.total_supply + amount,
                admin: ti.admin,
            });
            let bid: field = get_balance_id(token_id, to);
            Mapping::set(balances, bid, Mapping::get_or_use(balances, bid, 0u128) + amount);
        };
    }

    fn unwrap(public to: address, public amount: u128, public into_private: bool) -> Final {
        assert(amount > 0u128);
        let caller: address = self.caller;
        return final {
            let token_id: field = 0field;
            let ti: TokenInfo = Mapping::get(tokens, token_id);
            assert_eq(caller, ti.admin);
            Mapping::set(tokens, token_id, TokenInfo {
                name: ti.name,
                symbol: ti.symbol,
                decimals: ti.decimals,
                total_supply: ti.total_supply - amount,
                admin: ti.admin,
            });
            let bid: field = get_balance_id(token_id, caller);
            Mapping::set(balances, bid, Mapping::get_or_use(balances, bid, 0u128) - amount);
        };
    }

    // ======================== private token ========================

    fn transfer_to_private(public token_id: field, private to: address, public amount: u128) -> (PrivateToken, Final) {
        let caller: address = self.caller;
        let pt: PrivateToken = PrivateToken {
            owner: to,
            token: token_id,
            amount: amount,
        };
        return (pt, final {
            assert(Mapping::contains(tokens, token_id));
            let bid_from: field = get_balance_id(token_id, caller);
            Mapping::set(balances, bid_from, Mapping::get(balances, bid_from) - amount);
        });
    }

    fn transfer_to_public(private pt_in: PrivateToken, public to: address, public amount: u128) -> (PrivateToken, Final) {
        let pt_change: PrivateToken = PrivateToken {
            owner: pt_in.owner,
            token: pt_in.token,
            amount: pt_in.amount - amount,
        };
        // Extract record fields before final block
        let in_token: field = pt_in.token;
        return (pt_change, final {
            assert(Mapping::contains(tokens, in_token));
            let bid_to: field = get_balance_id(in_token, to);
            Mapping::set(balances, bid_to, Mapping::get_or_use(balances, bid_to, 0u128) + amount);
        });
    }

    fn transfer_privately(private pt_in: PrivateToken, private to: address, private amount: u128) -> (PrivateToken, PrivateToken) {
        let pt_to: PrivateToken = PrivateToken {
            owner: to,
            token: pt_in.token,
            amount: amount,
        };
        let pt_change: PrivateToken = PrivateToken {
            owner: pt_in.owner,
            token: pt_in.token,
            amount: pt_in.amount - amount,
        };
        return (pt_to, pt_change);
    }

    fn join(private pt1: PrivateToken, private pt2: PrivateToken) -> PrivateToken {
        assert_eq(pt1.token, pt2.token);
        return PrivateToken {
            owner: pt1.owner,
            token: pt1.token,
            amount: pt1.amount + pt2.amount,
        };
    }

    // ======================== liquidity ========================

    fn create_pair(
        public token_a: field,
        public token_b: field,
        public amount_a: u128,
        public amount_b: u128,
        public to: address
    ) -> Final {
        assert(token_a < token_b);
        assert(amount_a > 0u128);
        assert(amount_b > 0u128);
        let liquidity: u128 = sqrt_u128(amount_a * amount_b);
        assert(liquidity > 0u128);
        let caller: address = self.caller;
        return final {
            let pid: field = get_pair_id(token_a, token_b);
            let ti_pair: TokenInfo = Mapping::get_or_use(tokens, pid, TokenInfo {
                name: 1366943300field,
                symbol: 1366943300field,
                decimals: 6u8,
                total_supply: 0u128,
                admin: aleo1qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq3ljyzc,
            });
            assert_eq(ti_pair.total_supply, 0u128);
            let pair: Pair = Mapping::get_or_use(pairs, pid, Pair {
                reserve_a: 0u128,
                reserve_b: 0u128,
            });
            let bid_a: field = get_balance_id(token_a, caller);
            Mapping::set(balances, bid_a, Mapping::get(balances, bid_a) - amount_a);
            let bid_b: field = get_balance_id(token_b, caller);
            Mapping::set(balances, bid_b, Mapping::get(balances, bid_b) - amount_b);
            let bid_p: field = get_balance_id(pid, to);
            Mapping::set(balances, bid_p, Mapping::get_or_use(balances, bid_p, 0u128) + liquidity);
            Mapping::set(tokens, pid, TokenInfo {
                name: ti_pair.name,
                symbol: ti_pair.symbol,
                decimals: ti_pair.decimals,
                total_supply: ti_pair.total_supply + liquidity,
                admin: ti_pair.admin,
            });
            Mapping::set(pairs, pid, Pair {
                reserve_a: pair.reserve_a + amount_a,
                reserve_b: pair.reserve_b + amount_b,
            });
        };
    }

    fn create_pair_privately(
        private pt_a: PrivateToken,
        private pt_b: PrivateToken,
        public amount_a: u128,
        public amount_b: u128,
        private to: address,
        public liquidity: u128,
    ) -> (PrivateToken, PrivateToken, PrivateToken, Final) {
        let token_a: field = pt_a.token;
        let token_b: field = pt_b.token;
        assert(token_a < token_b);
        assert(amount_a > 0u128);
        assert(amount_b > 0u128);
        assert(liquidity > 0u128);
        let change_a: PrivateToken = PrivateToken {
            owner: pt_a.owner,
            token: token_a,
            amount: pt_a.amount - amount_a,
        };
        let change_b: PrivateToken = PrivateToken {
            owner: pt_b.owner,
            token: token_b,
            amount: pt_b.amount - amount_b,
        };
        let pt_lp: PrivateToken = PrivateToken {
            owner: to,
            token: get_pair_id(token_a, token_b),
            amount: liquidity,
        };
        return (pt_lp, change_a, change_b, final {
            let check_liquidity: u128 = sqrt_u128(amount_a * amount_b);
            assert(liquidity == check_liquidity);
            let pid: field = get_pair_id(token_a, token_b);
            let ti_pair: TokenInfo = Mapping::get_or_use(tokens, pid, TokenInfo {
                name: 1366943300field,
                symbol: 1366943300field,
                decimals: 6u8,
                total_supply: 0u128,
                admin: aleo1qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq3ljyzc,
            });
            assert_eq(ti_pair.total_supply, 0u128);
            let pair: Pair = Mapping::get_or_use(pairs, pid, Pair {
                reserve_a: 0u128,
                reserve_b: 0u128,
            });
            Mapping::set(tokens, pid, TokenInfo {
                name: ti_pair.name,
                symbol: ti_pair.symbol,
                decimals: ti_pair.decimals,
                total_supply: ti_pair.total_supply + liquidity,
                admin: ti_pair.admin,
            });
            Mapping::set(pairs, pid, Pair {
                reserve_a: pair.reserve_a + amount_a,
                reserve_b: pair.reserve_b + amount_b,
            });
        });
    }

    fn add_liquidity(
        public token_a: field,
        public token_b: field,
        public amount_a: u128,
        public amount_b: u128,
        public min_a: u128,
        public min_b: u128,
        public to: address
    ) -> Final {
        assert(token_a < token_b);
        assert(amount_a > 0u128 && amount_a >= min_a);
        assert(amount_b > 0u128 && amount_b >= min_b);
        let caller: address = self.caller;
        return final {
            let pid: field = get_pair_id(token_a, token_b);
            let pair: Pair = Mapping::get(pairs, pid);
            let ti_pair: TokenInfo = Mapping::get(tokens, pid);
            let liq_a: u128 = amount_a * ti_pair.total_supply / pair.reserve_a;
            let liq_b: u128 = amount_b * ti_pair.total_supply / pair.reserve_b;
            let liquidity: u128 = liq_a <= liq_b ? liq_a : liq_b;
            let amount_a_adj: u128 = liq_a > liq_b
                    ? (liquidity * pair.reserve_a + ti_pair.total_supply - 1u128) / ti_pair.total_supply
                    : amount_a;
            let amount_b_adj: u128 = liq_b > liq_a
                    ? (liquidity * pair.reserve_b + ti_pair.total_supply - 1u128) / ti_pair.total_supply
                    : amount_b;
            assert(liquidity > 0u128);
            assert(amount_a_adj >= min_a);
            assert(amount_b_adj >= min_b);
            let bid_a: field = get_balance_id(token_a, caller);
            Mapping::set(balances, bid_a, Mapping::get(balances, bid_a) - amount_a_adj);
            let bid_b: field = get_balance_id(token_b, caller);
            Mapping::set(balances, bid_b, Mapping::get(balances, bid_b) - amount_b_adj);
            let bid_p: field = get_balance_id(pid, to);
            Mapping::set(balances, bid_p, Mapping::get_or_use(balances, bid_p, 0u128) + liquidity);
            Mapping::set(tokens, pid, TokenInfo {
                name: ti_pair.name,
                symbol: ti_pair.symbol,
                decimals: ti_pair.decimals,
                total_supply: ti_pair.total_supply + liquidity,
                admin: ti_pair.admin,
            });
            Mapping::set(pairs, pid, Pair {
                reserve_a: pair.reserve_a + amount_a_adj,
                reserve_b: pair.reserve_b + amount_b_adj,
            });
        };
    }

    fn add_liquidity_privately(
        private pt_a: PrivateToken,
        private pt_b: PrivateToken,
        public amount_a: u128,
        public amount_b: u128,
        public min_a: u128,
        public min_b: u128,
        public min_liquidity: u128,
        private to: address,
        public refund_to: address,
    ) -> (PrivateToken, PrivateToken, PrivateToken, Final) {
        let token_a: field = pt_a.token;
        let token_b: field = pt_b.token;
        assert(token_a < token_b);
        assert(amount_a > 0u128 && amount_a >= min_a);
        assert(amount_b > 0u128 && amount_b >= min_b);
        assert(min_liquidity > 0u128);
        let change_a: PrivateToken = PrivateToken {
            owner: pt_a.owner,
            token: token_a,
            amount: pt_a.amount - amount_a,
        };
        let change_b: PrivateToken = PrivateToken {
            owner: pt_b.owner,
            token: token_b,
            amount: pt_b.amount - amount_b,
        };
        let pt_lp: PrivateToken = PrivateToken {
            owner: to,
            token: get_pair_id(token_a, token_b),
            amount: min_liquidity,
        };
        return (pt_lp, change_a, change_b, final {
            let pid: field = get_pair_id(token_a, token_b);
            let pair: Pair = Mapping::get(pairs, pid);
            let ti_pair: TokenInfo = Mapping::get(tokens, pid);
            let liq_a: u128 = amount_a * ti_pair.total_supply / pair.reserve_a;
            let liq_b: u128 = amount_b * ti_pair.total_supply / pair.reserve_b;
            let liquidity: u128 = liq_a <= liq_b ? liq_a : liq_b;
            let amount_a_used: u128 = liq_a <= liquidity
                    ? amount_a
                    : (liquidity * pair.reserve_a + ti_pair.total_supply - 1u128) / ti_pair.total_supply;
            let amount_b_used: u128 = liq_b <= liquidity
                    ? amount_b
                    : (liquidity * pair.reserve_b + ti_pair.total_supply - 1u128) / ti_pair.total_supply;
            assert(liquidity >= min_liquidity);
            assert(amount_a >= amount_a_used && amount_a_used >= min_a);
            assert(amount_b >= amount_b_used && amount_b_used >= min_b);
            let bid_a: field = get_balance_id(token_a, refund_to);
            Mapping::set(balances, bid_a, Mapping::get_or_use(balances, bid_a, 0u128) + amount_a - amount_a_used);
            let bid_b: field = get_balance_id(token_b, refund_to);
            Mapping::set(balances, bid_b, Mapping::get_or_use(balances, bid_b, 0u128) + amount_b - amount_b_used);
            let bid_p: field = get_balance_id(pid, refund_to);
            Mapping::set(balances, bid_p, Mapping::get_or_use(balances, bid_p, 0u128) + liquidity - min_liquidity);
            Mapping::set(tokens, pid, TokenInfo {
                name: ti_pair.name,
                symbol: ti_pair.symbol,
                decimals: ti_pair.decimals,
                total_supply: ti_pair.total_supply + liquidity,
                admin: ti_pair.admin,
            });
            Mapping::set(pairs, pid, Pair {
                reserve_a: pair.reserve_a + amount_a_used,
                reserve_b: pair.reserve_b + amount_b_used,
            });
        });
    }

    fn remove_liquidity(
        public token_a: field,
        public token_b: field,
        public liquidity: u128,
        public min_a: u128,
        public min_b: u128,
        public to: address,
    ) -> Final {
        assert(token_a < token_b);
        assert(liquidity > 0u128);
        let caller: address = self.caller;
        return final {
            let pid: field = get_pair_id(token_a, token_b);
            let ti_pair: TokenInfo = Mapping::get(tokens, pid);
            let pair: Pair = Mapping::get(pairs, pid);
            let amount_a: u128 = liquidity * pair.reserve_a / ti_pair.total_supply;
            let amount_b: u128 = liquidity * pair.reserve_b / ti_pair.total_supply;
            assert(amount_a >= min_a && amount_b >= min_b);
            assert(amount_a > 0u128 || amount_b > 0u128);
            let bid_p: field = get_balance_id(pid, caller);
            Mapping::set(balances, bid_p, Mapping::get(balances, bid_p) - liquidity);
            Mapping::set(tokens, pid, TokenInfo {
                name: ti_pair.name,
                symbol: ti_pair.symbol,
                decimals: ti_pair.decimals,
                total_supply: ti_pair.total_supply - liquidity,
                admin: ti_pair.admin,
            });
            Mapping::set(pairs, pid, Pair {
                reserve_a: pair.reserve_a - amount_a,
                reserve_b: pair.reserve_b - amount_b,
            });
            let bid_a: field = get_balance_id(token_a, to);
            let bid_b: field = get_balance_id(token_b, to);
            Mapping::set(balances, bid_a, Mapping::get_or_use(balances, bid_a, 0u128) + amount_a);
            Mapping::set(balances, bid_b, Mapping::get_or_use(balances, bid_b, 0u128) + amount_b);
        };
    }

    fn remove_liquidity_privately(
        public token_a: field,
        public token_b: field,
        private pt_lp: PrivateToken,
        public liquidity: u128,
        public min_a: u128,
        public min_b: u128,
        private to: address,
        public refund_to: address,
    ) -> (PrivateToken, PrivateToken, PrivateToken, Final) {
        assert(token_a < token_b);
        assert(liquidity > 0u128);
        let pid: field = get_pair_id(token_a, token_b);
        assert_eq(pid, pt_lp.token);
        let pt_a: PrivateToken = PrivateToken {
            owner: to,
            token: token_a,
            amount: min_a,
        };
        let pt_b: PrivateToken = PrivateToken {
            owner: to,
            token: token_b,
            amount: min_b,
        };
        let change_lp: PrivateToken = PrivateToken {
            owner: pt_lp.owner,
            token: pid,
            amount: pt_lp.amount - liquidity,
        };
        return (pt_a, pt_b, change_lp, final {
            let ti_pair: TokenInfo = Mapping::get(tokens, pid);
            let pair: Pair = Mapping::get(pairs, pid);
            let amount_a: u128 = liquidity * pair.reserve_a / ti_pair.total_supply;
            let amount_b: u128 = liquidity * pair.reserve_b / ti_pair.total_supply;
            assert(amount_a >= min_a && amount_b >= min_b);
            assert(amount_a > 0u128 || amount_b > 0u128);
            Mapping::set(tokens, pid, TokenInfo {
                name: ti_pair.name,
                symbol: ti_pair.symbol,
                decimals: ti_pair.decimals,
                total_supply: ti_pair.total_supply - liquidity,
                admin: ti_pair.admin,
            });
            Mapping::set(pairs, pid, Pair {
                reserve_a: pair.reserve_a - amount_a,
                reserve_b: pair.reserve_b - amount_b,
            });
            let bid_a: field = get_balance_id(token_a, refund_to);
            let bid_b: field = get_balance_id(token_b, refund_to);
            Mapping::set(balances, bid_a, Mapping::get_or_use(balances, bid_a, 0u128) + amount_a - min_a);
            Mapping::set(balances, bid_b, Mapping::get_or_use(balances, bid_b, 0u128) + amount_b - min_b);
        });
    }

    // ======================== swap ========================

    fn swap_exact_tokens_for_tokens(
        public token_in: field,
        public token_out: field,
        public amount_in: u128,
        public amount_out_min: u128,
        public to: address,
    ) -> Final {
        assert(token_in != token_out);
        assert(amount_in > 0u128);
        let caller: address = self.caller;
        return final {
            let token_a: field = token_in < token_out ? token_in : token_out;
            let token_b: field = token_in < token_out ? token_out : token_in;
            let pid: field = get_pair_id(token_a, token_b);
            let pair: Pair = Mapping::get(pairs, pid);
            let reserve_in: u128 = token_a == token_in ? pair.reserve_a : pair.reserve_b;
            let reserve_out: u128 = token_a == token_out ? pair.reserve_a : pair.reserve_b;
            let amount_in_with_fee: u128 = amount_in * 997u128;
            let amount_out: u128 = amount_in_with_fee * reserve_out / (reserve_in * 1000u128 + amount_in_with_fee);
            assert(amount_out >= amount_out_min);
            assert(amount_out > 0u128);
            let bid_in: field = get_balance_id(token_in, caller);
            Mapping::set(balances, bid_in, Mapping::get(balances, bid_in) - amount_in);
            let reserve_in_new: u128 = reserve_in + amount_in;
            let reserve_out_new: u128 = reserve_out - amount_out;
            Mapping::set(pairs, pid, Pair {
                reserve_a: token_a == token_in ? reserve_in_new : reserve_out_new,
                reserve_b: token_b == token_in ? reserve_in_new : reserve_out_new,
            });
            let bid_out: field = get_balance_id(token_out, to);
            Mapping::set(balances, bid_out, Mapping::get_or_use(balances, bid_out, 0u128) + amount_out);
        };
    }

    fn swap_exact_private_for_public(
        private pt_in: PrivateToken,
        public token_out: field,
        public amount_in: u128,
        public amount_out_min: u128,
        public to: address,
    ) -> (PrivateToken, Final) {
        let token_in: field = pt_in.token;
        assert(token_in != token_out);
        assert(amount_in > 0u128);
        let change_in: PrivateToken = PrivateToken {
            owner: pt_in.owner,
            token: token_in,
            amount: pt_in.amount - amount_in,
        };
        return (change_in, final {
            let token_a: field = token_in < token_out ? token_in : token_out;
            let token_b: field = token_in < token_out ? token_out : token_in;
            let pid: field = get_pair_id(token_a, token_b);
            let pair: Pair = Mapping::get(pairs, pid);
            let reserve_in: u128 = token_a == token_in ? pair.reserve_a : pair.reserve_b;
            let reserve_out: u128 = token_a == token_out ? pair.reserve_a : pair.reserve_b;
            let amount_in_with_fee: u128 = amount_in * 997u128;
            let amount_out: u128 = amount_in_with_fee * reserve_out / (reserve_in * 1000u128 + amount_in_with_fee);
            assert(amount_out >= amount_out_min);
            assert(amount_out > 0u128);
            let reserve_in_new: u128 = reserve_in + amount_in;
            let reserve_out_new: u128 = reserve_out - amount_out;
            Mapping::set(pairs, pid, Pair {
                reserve_a: token_a == token_in ? reserve_in_new : reserve_out_new,
                reserve_b: token_b == token_in ? reserve_in_new : reserve_out_new,
            });
            let bid_out: field = get_balance_id(token_out, to);
            Mapping::set(balances, bid_out, Mapping::get_or_use(balances, bid_out, 0u128) + amount_out);
        });
    }

    fn swap_exact_private_for_private(
        private pt_in: PrivateToken,
        public token_out: field,
        public amount_in: u128,
        public amount_out_min: u128,
        private to_pri: address,
        public to_pub: address,
    ) -> (PrivateToken, PrivateToken, Final) {
        let token_in: field = pt_in.token;
        assert(token_in != token_out);
        assert(amount_in > 0u128);
        let pt_out: PrivateToken = PrivateToken {
            owner: to_pri,
            token: token_out,
            amount: amount_out_min,
        };
        let change_in: PrivateToken = PrivateToken {
            owner: pt_in.owner,
            token: token_in,
            amount: pt_in.amount - amount_in,
        };
        return (pt_out, change_in, final {
            let token_a: field = token_in < token_out ? token_in : token_out;
            let token_b: field = token_in < token_out ? token_out : token_in;
            let pid: field = get_pair_id(token_a, token_b);
            let pair: Pair = Mapping::get(pairs, pid);
            let reserve_in: u128 = token_a == token_in ? pair.reserve_a : pair.reserve_b;
            let reserve_out: u128 = token_a == token_out ? pair.reserve_a : pair.reserve_b;
            let amount_in_with_fee: u128 = amount_in * 997u128;
            let amount_out: u128 = amount_in_with_fee * reserve_out / (reserve_in * 1000u128 + amount_in_with_fee);
            assert(amount_out >= amount_out_min);
            assert(amount_out > 0u128);
            let reserve_in_new: u128 = reserve_in + amount_in;
            let reserve_out_new: u128 = reserve_out - amount_out;
            Mapping::set(pairs, pid, Pair {
                reserve_a: token_a == token_in ? reserve_in_new : reserve_out_new,
                reserve_b: token_b == token_in ? reserve_in_new : reserve_out_new,
            });
            let bid_out: field = get_balance_id(token_out, to_pub);
            let amount_out_diff: u128 = amount_out - amount_out_min;
            Mapping::set(balances, bid_out, Mapping::get_or_use(balances, bid_out, 0u128) + amount_out_diff);
        });
    }

    fn swap_tokens_for_exact_tokens(
        public token_in: field,
        public token_out: field,
        public amount_in_max: u128,
        public amount_out: u128,
        public to: address,
    ) -> Final {
        assert(token_in != token_out);
        assert(amount_out > 0u128);
        let caller: address = self.caller;
        return final {
            let token_a: field = token_in < token_out ? token_in : token_out;
            let token_b: field = token_in < token_out ? token_out : token_in;
            let pid: field = get_pair_id(token_a, token_b);
            let pair: Pair = Mapping::get(pairs, pid);
            let reserve_in: u128 = token_a == token_in ? pair.reserve_a : pair.reserve_b;
            let reserve_out: u128 = token_a == token_out ? pair.reserve_a : pair.reserve_b;
            let amount_in: u128 = reserve_in * amount_out * 1000u128 / ((reserve_out - amount_out) * 997u128) + 1u128;
            assert(amount_in <= amount_in_max);
            assert(amount_in > 0u128);
            let bid_in: field = get_balance_id(token_in, caller);
            Mapping::set(balances, bid_in, Mapping::get(balances, bid_in) - amount_in);
            let reserve_in_new: u128 = reserve_in + amount_in;
            let reserve_out_new: u128 = reserve_out - amount_out;
            Mapping::set(pairs, pid, Pair {
                reserve_a: token_a == token_in ? reserve_in_new : reserve_out_new,
                reserve_b: token_b == token_in ? reserve_in_new : reserve_out_new,
            });
            let bid_out: field = get_balance_id(token_out, to);
            Mapping::set(balances, bid_out, Mapping::get_or_use(balances, bid_out, 0u128) + amount_out);
        };
    }

    fn swap_private_for_exact_public(
        private pt_in: PrivateToken,
        public token_out: field,
        public amount_in_max: u128,
        public amount_out: u128,
        public to: address,
        public refund_to: address,
    ) -> (PrivateToken, Final) {
        let token_in: field = pt_in.token;
        assert(token_in != token_out);
        assert(amount_out > 0u128);
        let change_in: PrivateToken = PrivateToken {
            owner: pt_in.owner,
            token: token_in,
            amount: pt_in.amount - amount_in_max,
        };
        return (change_in, final {
            let token_a: field = token_in < token_out ? token_in : token_out;
            let token_b: field = token_in < token_out ? token_out : token_in;
            let pid: field = get_pair_id(token_a, token_b);
            let pair: Pair = Mapping::get(pairs, pid);
            let reserve_in: u128 = token_a == token_in ? pair.reserve_a : pair.reserve_b;
            let reserve_out: u128 = token_a == token_out ? pair.reserve_a : pair.reserve_b;
            let amount_in: u128 = reserve_in * amount_out * 1000u128 / ((reserve_out - amount_out) * 997u128) + 1u128;
            assert(amount_in <= amount_in_max);
            assert(amount_in > 0u128);
            let bid_refund: field = get_balance_id(token_in, refund_to);
            let refund_amount: u128 = amount_in_max - amount_in;
            Mapping::set(balances, bid_refund, Mapping::get_or_use(balances, bid_refund, 0u128) + refund_amount);
            let reserve_in_new: u128 = reserve_in + amount_in;
            let reserve_out_new: u128 = reserve_out - amount_out;
            Mapping::set(pairs, pid, Pair {
                reserve_a: token_a == token_in ? reserve_in_new : reserve_out_new,
                reserve_b: token_b == token_in ? reserve_in_new : reserve_out_new,
            });
            let bid_out: field = get_balance_id(token_out, to);
            Mapping::set(balances, bid_out, Mapping::get_or_use(balances, bid_out, 0u128) + amount_out);
        });
    }

    fn swap_private_for_exact_private(
        private pt_in: PrivateToken,
        public token_out: field,
        public amount_in_max: u128,
        public amount_out: u128,
        private to_pri: address,
        public refund_to: address,
    ) -> (PrivateToken, PrivateToken, Final) {
        let token_in: field = pt_in.token;
        assert(token_in != token_out);
        assert(amount_out > 0u128);
        let pt_out: PrivateToken = PrivateToken {
            owner: to_pri,
            token: token_out,
            amount: amount_out,
        };
        let change_in: PrivateToken = PrivateToken {
            owner: pt_in.owner,
            token: token_in,
            amount: pt_in.amount - amount_in_max,
        };
        return (pt_out, change_in, final {
            let token_a: field = token_in < token_out ? token_in : token_out;
            let token_b: field = token_in < token_out ? token_out : token_in;
            let pid: field = get_pair_id(token_a, token_b);
            let pair: Pair = Mapping::get(pairs, pid);
            let reserve_in: u128 = token_a == token_in ? pair.reserve_a : pair.reserve_b;
            let reserve_out: u128 = token_a == token_out ? pair.reserve_a : pair.reserve_b;
            let amount_in: u128 = reserve_in * amount_out * 1000u128 / ((reserve_out - amount_out) * 997u128) + 1u128;
            assert(amount_in <= amount_in_max);
            assert(amount_in > 0u128);
            let bid_refund: field = get_balance_id(token_in, refund_to);
            let refund_amount: u128 = amount_in_max - amount_in;
            Mapping::set(balances, bid_refund, Mapping::get_or_use(balances, bid_refund, 0u128) + refund_amount);
            let reserve_in_new: u128 = reserve_in + amount_in;
            let reserve_out_new: u128 = reserve_out - amount_out;
            Mapping::set(pairs, pid, Pair {
                reserve_a: token_a == token_in ? reserve_in_new : reserve_out_new,
                reserve_b: token_b == token_in ? reserve_in_new : reserve_out_new,
            });
        });
    }
}