program veilswapv2.aleo;

record PrivateToken:
    owner as address.private;
    token as field.private;
    amount as u128.private;

struct BalanceKeyData:
    token as field;
    user as address;

struct AllowanceKeyData:
    token as field;
    payer as address;
    spender as address;

struct PairKeyData:
    token_a as field;
    token_b as field;

struct TokenInfo:
    name as field;
    symbol as field;
    decimals as u8;
    total_supply as u128;
    admin as address;

struct GlobalState:
    next_token_id as field;
    admin as address;

struct Pair:
    reserve_a as u128;
    reserve_b as u128;

struct WrapState:
    unwrap_count as u64;
    total_pending_amount as u128;
    unwrap_fee as u128;

struct UnwrapItem:
    to as address;
    amount as u128;
    fee as u128;
    is_private as boolean;
    is_pending as boolean;

mapping balances:
    key as field.public;
    value as u128.public;

mapping allowance:
    key as field.public;
    value as u128.public;

mapping tokens:
    key as field.public;
    value as TokenInfo.public;

mapping faucets:
    key as field.public;
    value as u128.public;

mapping global_state:
    key as boolean.public;
    value as GlobalState.public;

mapping pairs:
    key as field.public;
    value as Pair.public;

mapping unwraps:
    key as u64.public;
    value as UnwrapItem.public;

mapping wrap_state:
    key as boolean.public;
    value as WrapState.public;

function init:
    async init self.caller into r0;
    output r0 as veilswapv2.aleo/init.future;

finalize init:
    input r0 as address.public;
    is.eq r0 aleo1xu6g7jn0ndmdx6gq0dhdda9jka9wnw05rz0cle4drcxx9ckh3vpsvmfssc into r1;
    assert.eq r1 true;
    cast 1field r0 into r2 as GlobalState;
    set r2 into global_state[true];
    cast 112275539091field 112275539091field 6u8 0u128 r0 into r3 as TokenInfo;
    set r3 into tokens[0field];
    cast 0u64 0u128 0u128 into r4 as WrapState;
    set r4 into wrap_state[true];

function change_admin:
    input r0 as address.public;
    async change_admin self.caller r0 into r1;
    output r1 as veilswapv2.aleo/change_admin.future;

finalize change_admin:
    input r0 as address.public;
    input r1 as address.public;
    get global_state[true] into r2;
    assert.eq r0 r2.admin;
    cast r2.next_token_id r1 into r3 as GlobalState;
    set r3 into global_state[true];

function create_token:
    input r0 as TokenInfo.public;
    gt r0.name 0field into r1;
    assert.eq r1 true;
    async create_token r0 self.caller into r2;
    output r2 as veilswapv2.aleo/create_token.future;

finalize create_token:
    input r0 as TokenInfo.public;
    input r1 as address.public;
    get global_state[true] into r2;
    add r2.next_token_id 1field into r3;
    cast r3 r2.admin into r4 as GlobalState;
    set r4 into global_state[true];
    set r0 into tokens[r2.next_token_id];
    cast r2.next_token_id r1 into r5 as BalanceKeyData;
    hash.bhp256 r5 into r6 as field;
    set r0.total_supply into balances[r6];

function transfer:
    input r0 as field.public;
    input r1 as address.public;
    input r2 as u128.public;
    async transfer r0 self.caller r2 r1 into r3;
    output r3 as veilswapv2.aleo/transfer.future;

finalize transfer:
    input r0 as field.public;
    input r1 as address.public;
    input r2 as u128.public;
    input r3 as address.public;
    contains tokens[r0] into r4;
    assert.eq r4 true;
    cast r0 r1 into r5 as BalanceKeyData;
    hash.bhp256 r5 into r6 as field;
    get balances[r6] into r7;
    sub r7 r2 into r8;
    set r8 into balances[r6];
    cast r0 r3 into r9 as BalanceKeyData;
    hash.bhp256 r9 into r10 as field;
    get.or_use balances[r10] 0u128 into r11;
    add r11 r2 into r12;
    set r12 into balances[r10];

function approve:
    input r0 as field.public;
    input r1 as address.public;
    input r2 as u128.public;
    async approve r0 self.caller r1 r2 into r3;
    output r3 as veilswapv2.aleo/approve.future;

finalize approve:
    input r0 as field.public;
    input r1 as address.public;
    input r2 as address.public;
    input r3 as u128.public;
    contains tokens[r0] into r4;
    assert.eq r4 true;
    cast r0 r1 r2 into r5 as AllowanceKeyData;
    hash.bhp256 r5 into r6 as field;
    set r3 into allowance[r6];

function transfer_from:
    input r0 as field.public;
    input r1 as address.public;
    input r2 as address.public;
    input r3 as u128.public;
    async transfer_from r0 r1 self.caller r3 r2 into r4;
    output r4 as veilswapv2.aleo/transfer_from.future;

finalize transfer_from:
    input r0 as field.public;
    input r1 as address.public;
    input r2 as address.public;
    input r3 as u128.public;
    input r4 as address.public;
    contains tokens[r0] into r5;
    assert.eq r5 true;
    cast r0 r1 r2 into r6 as AllowanceKeyData;
    hash.bhp256 r6 into r7 as field;
    get allowance[r7] into r8;
    sub r8 r3 into r9;
    set r9 into allowance[r7];
    cast r0 r1 into r10 as BalanceKeyData;
    hash.bhp256 r10 into r11 as field;
    get balances[r11] into r12;
    sub r12 r3 into r13;
    set r13 into balances[r11];
    cast r0 r4 into r14 as BalanceKeyData;
    hash.bhp256 r14 into r15 as field;
    get.or_use balances[r15] 0u128 into r16;
    add r16 r3 into r17;
    set r17 into balances[r15];

function set_token_faucet:
    input r0 as field.public;
    input r1 as u128.public;
    is.neq r0 0field into r2;
    assert.eq r2 true;
    async set_token_faucet r0 self.caller r1 into r3;
    output r3 as veilswapv2.aleo/set_token_faucet.future;

finalize set_token_faucet:
    input r0 as field.public;
    input r1 as address.public;
    input r2 as u128.public;
    get tokens[r0] into r3;
    assert.eq r1 r3.admin;
    set r2 into faucets[r0];

function change_token_admin:
    input r0 as field.public;
    input r1 as address.public;
    async change_token_admin r0 self.caller r1 into r2;
    output r2 as veilswapv2.aleo/change_token_admin.future;

finalize change_token_admin:
    input r0 as field.public;
    input r1 as address.public;
    input r2 as address.public;
    get tokens[r0] into r3;
    assert.eq r1 r3.admin;
    cast r3.name r3.symbol r3.decimals r3.total_supply r2 into r4 as TokenInfo;
    set r4 into tokens[r0];

function token_faucet:
    input r0 as field.public;
    input r1 as address.public;
    async token_faucet r0 r1 into r2;
    output r2 as veilswapv2.aleo/token_faucet.future;

finalize token_faucet:
    input r0 as field.public;
    input r1 as address.public;
    get faucets[r0] into r2;
    gt r2 0u128 into r3;
    assert.eq r3 true;
    get tokens[r0] into r4;
    add r4.total_supply r2 into r5;
    cast r4.name r4.symbol r4.decimals r5 r4.admin into r6 as TokenInfo;
    set r6 into tokens[r0];
    cast r0 r1 into r7 as BalanceKeyData;
    hash.bhp256 r7 into r8 as field;
    get.or_use balances[r8] 0u128 into r9;
    add r9 r2 into r10;
    set r10 into balances[r8];

function wrap_public_credits:
    input r0 as address.public;
    input r1 as u128.public;
    async wrap_public_credits self.caller r1 r0 into r2;
    output r2 as veilswapv2.aleo/wrap_public_credits.future;

finalize wrap_public_credits:
    input r0 as address.public;
    input r1 as u128.public;
    input r2 as address.public;
    get tokens[0field] into r3;
    assert.eq r0 r3.admin;
    add r3.total_supply r1 into r4;
    cast r3.name r3.symbol r3.decimals r4 r3.admin into r5 as TokenInfo;
    set r5 into tokens[0field];
    cast 0field r2 into r6 as BalanceKeyData;
    hash.bhp256 r6 into r7 as field;
    get.or_use balances[r7] 0u128 into r8;
    add r8 r1 into r9;
    set r9 into balances[r7];

function unwrap:
    input r0 as address.public;
    input r1 as u128.public;
    input r2 as boolean.public;
    gt r1 0u128 into r3;
    assert.eq r3 true;
    async unwrap self.caller r1 into r4;
    output r4 as veilswapv2.aleo/unwrap.future;

finalize unwrap:
    input r0 as address.public;
    input r1 as u128.public;
    get tokens[0field] into r2;
    assert.eq r0 r2.admin;
    sub r2.total_supply r1 into r3;
    cast r2.name r2.symbol r2.decimals r3 r2.admin into r4 as TokenInfo;
    set r4 into tokens[0field];
    cast 0field r0 into r5 as BalanceKeyData;
    hash.bhp256 r5 into r6 as field;
    get.or_use balances[r6] 0u128 into r7;
    sub r7 r1 into r8;
    set r8 into balances[r6];

function transfer_to_private:
    input r0 as field.public;
    input r1 as address.private;
    input r2 as u128.public;
    cast r1 r0 r2 into r3 as PrivateToken.record;
    async transfer_to_private r0 self.caller r2 into r4;
    output r3 as PrivateToken.record;
    output r4 as veilswapv2.aleo/transfer_to_private.future;

finalize transfer_to_private:
    input r0 as field.public;
    input r1 as address.public;
    input r2 as u128.public;
    contains tokens[r0] into r3;
    assert.eq r3 true;
    cast r0 r1 into r4 as BalanceKeyData;
    hash.bhp256 r4 into r5 as field;
    get balances[r5] into r6;
    sub r6 r2 into r7;
    set r7 into balances[r5];

function transfer_to_public:
    input r0 as PrivateToken.record;
    input r1 as address.public;
    input r2 as u128.public;
    sub r0.amount r2 into r3;
    cast r0.owner r0.token r3 into r4 as PrivateToken.record;
    async transfer_to_public r0.token r1 r2 into r5;
    output r4 as PrivateToken.record;
    output r5 as veilswapv2.aleo/transfer_to_public.future;

finalize transfer_to_public:
    input r0 as field.public;
    input r1 as address.public;
    input r2 as u128.public;
    contains tokens[r0] into r3;
    assert.eq r3 true;
    cast r0 r1 into r4 as BalanceKeyData;
    hash.bhp256 r4 into r5 as field;
    get.or_use balances[r5] 0u128 into r6;
    add r6 r2 into r7;
    set r7 into balances[r5];

function transfer_privately:
    input r0 as PrivateToken.record;
    input r1 as address.private;
    input r2 as u128.private;
    cast r1 r0.token r2 into r3 as PrivateToken.record;
    sub r0.amount r2 into r4;
    cast r0.owner r0.token r4 into r5 as PrivateToken.record;
    output r3 as PrivateToken.record;
    output r5 as PrivateToken.record;

function join:
    input r0 as PrivateToken.record;
    input r1 as PrivateToken.record;
    assert.eq r0.token r1.token;
    add r0.amount r1.amount into r2;
    cast r0.owner r0.token r2 into r3 as PrivateToken.record;
    output r3 as PrivateToken.record;

function create_pair:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.public;
    lt r0 r1 into r5;
    assert.eq r5 true;
    gt r2 0u128 into r6;
    assert.eq r6 true;
    gt r3 0u128 into r7;
    assert.eq r7 true;
    mul r2 r3 into r8;
    is.eq r8 0u128 into r9;
    shr r8 96u32 into r10;
    gt r10 0u128 into r11;
    ternary r11 32u32 0u32 into r12;
    sub 96u32 r12 into r13;
    shr r8 r13 into r14;
    shr r14 16u32 into r15;
    gt r15 0u128 into r16;
    ternary r16 16u32 0u32 into r17;
    sub 112u32 r12 into r18;
    sub r18 r17 into r19;
    shr r8 r19 into r20;
    shr r20 8u32 into r21;
    gt r21 0u128 into r22;
    ternary r22 8u32 0u32 into r23;
    sub 120u32 r12 into r24;
    sub r24 r17 into r25;
    sub r25 r23 into r26;
    shr r8 r26 into r27;
    shr r27 4u32 into r28;
    gt r28 0u128 into r29;
    ternary r29 4u32 0u32 into r30;
    sub 124u32 r12 into r31;
    sub r31 r17 into r32;
    sub r32 r23 into r33;
    sub r33 r30 into r34;
    shr r8 r34 into r35;
    shr r35 2u32 into r36;
    gt r36 0u128 into r37;
    ternary r37 2u32 0u32 into r38;
    sub 126u32 r12 into r39;
    sub r39 r17 into r40;
    sub r40 r23 into r41;
    sub r41 r30 into r42;
    sub r42 r38 into r43;
    shr r8 r43 into r44;
    shr r44 1u32 into r45;
    gt r45 0u128 into r46;
    ternary r46 1u32 0u32 into r47;
    add r12 r17 into r48;
    add r48 r23 into r49;
    add r49 r30 into r50;
    add r50 r38 into r51;
    add r51 r47 into r52;
    div r52 2u32 into r53;
    shl 1u128 r53 into r54;
    div r8 r54 into r55;
    add r54 r55 into r56;
    shr r56 1u32 into r57;
    div r8 r57 into r58;
    add r57 r58 into r59;
    shr r59 1u32 into r60;
    div r8 r60 into r61;
    add r60 r61 into r62;
    shr r62 1u32 into r63;
    div r8 r63 into r64;
    add r63 r64 into r65;
    shr r65 1u32 into r66;
    div r8 r66 into r67;
    add r66 r67 into r68;
    shr r68 1u32 into r69;
    div r8 r69 into r70;
    add r69 r70 into r71;
    shr r71 1u32 into r72;
    div r8 r72 into r73;
    add r72 r73 into r74;
    shr r74 1u32 into r75;
    div r8 r75 into r76;
    lt r75 r76 into r77;
    ternary r77 r75 r76 into r78;
    ternary r9 0u128 r78 into r79;
    gt r79 0u128 into r80;
    assert.eq r80 true;
    async create_pair r0 r1 self.caller r2 r3 r4 r79 into r81;
    output r81 as veilswapv2.aleo/create_pair.future;

finalize create_pair:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as address.public;
    input r3 as u128.public;
    input r4 as u128.public;
    input r5 as address.public;
    input r6 as u128.public;
    lt r0 r1 into r7;
    assert.eq r7 true;
    cast r0 r1 into r8 as PairKeyData;
    hash.bhp256 r8 into r9 as field;
    cast 1366943300field 1366943300field 6u8 0u128 aleo1qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq3ljyzc into r10 as TokenInfo;
    get.or_use tokens[r9] r10 into r11;
    assert.eq r11.total_supply 0u128;
    cast 0u128 0u128 into r12 as Pair;
    get.or_use pairs[r9] r12 into r13;
    cast r0 r2 into r14 as BalanceKeyData;
    hash.bhp256 r14 into r15 as field;
    get balances[r15] into r16;
    sub r16 r3 into r17;
    set r17 into balances[r15];
    cast r1 r2 into r18 as BalanceKeyData;
    hash.bhp256 r18 into r19 as field;
    get balances[r19] into r20;
    sub r20 r4 into r21;
    set r21 into balances[r19];
    cast r9 r5 into r22 as BalanceKeyData;
    hash.bhp256 r22 into r23 as field;
    get.or_use balances[r23] 0u128 into r24;
    add r24 r6 into r25;
    set r25 into balances[r23];
    add r11.total_supply r6 into r26;
    cast r11.name r11.symbol r11.decimals r26 r11.admin into r27 as TokenInfo;
    set r27 into tokens[r9];
    add r13.reserve_a r3 into r28;
    add r13.reserve_b r4 into r29;
    cast r28 r29 into r30 as Pair;
    set r30 into pairs[r9];

function create_pair_privately:
    input r0 as PrivateToken.record;
    input r1 as PrivateToken.record;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.private;
    input r5 as u128.public;
    lt r0.token r1.token into r6;
    assert.eq r6 true;
    gt r2 0u128 into r7;
    assert.eq r7 true;
    gt r3 0u128 into r8;
    assert.eq r8 true;
    gt r5 0u128 into r9;
    assert.eq r9 true;
    sub r0.amount r2 into r10;
    cast r0.owner r0.token r10 into r11 as PrivateToken.record;
    sub r1.amount r3 into r12;
    cast r1.owner r1.token r12 into r13 as PrivateToken.record;
    assert.eq r6 true;
    cast r0.token r1.token into r14 as PairKeyData;
    hash.bhp256 r14 into r15 as field;
    cast r4 r15 r5 into r16 as PrivateToken.record;
    async create_pair_privately r2 r3 r5 r0.token r1.token into r17;
    output r16 as PrivateToken.record;
    output r11 as PrivateToken.record;
    output r13 as PrivateToken.record;
    output r17 as veilswapv2.aleo/create_pair_privately.future;

finalize create_pair_privately:
    input r0 as u128.public;
    input r1 as u128.public;
    input r2 as u128.public;
    input r3 as field.public;
    input r4 as field.public;
    mul r0 r1 into r5;
    is.eq r5 0u128 into r6;
    shr r5 96u32 into r7;
    gt r7 0u128 into r8;
    ternary r8 32u32 0u32 into r9;
    sub 96u32 r9 into r10;
    shr r5 r10 into r11;
    shr r11 16u32 into r12;
    gt r12 0u128 into r13;
    ternary r13 16u32 0u32 into r14;
    sub 112u32 r9 into r15;
    sub r15 r14 into r16;
    shr r5 r16 into r17;
    shr r17 8u32 into r18;
    gt r18 0u128 into r19;
    ternary r19 8u32 0u32 into r20;
    sub 120u32 r9 into r21;
    sub r21 r14 into r22;
    sub r22 r20 into r23;
    shr r5 r23 into r24;
    shr r24 4u32 into r25;
    gt r25 0u128 into r26;
    ternary r26 4u32 0u32 into r27;
    sub 124u32 r9 into r28;
    sub r28 r14 into r29;
    sub r29 r20 into r30;
    sub r30 r27 into r31;
    shr r5 r31 into r32;
    shr r32 2u32 into r33;
    gt r33 0u128 into r34;
    ternary r34 2u32 0u32 into r35;
    sub 126u32 r9 into r36;
    sub r36 r14 into r37;
    sub r37 r20 into r38;
    sub r38 r27 into r39;
    sub r39 r35 into r40;
    shr r5 r40 into r41;
    shr r41 1u32 into r42;
    gt r42 0u128 into r43;
    ternary r43 1u32 0u32 into r44;
    add r9 r14 into r45;
    add r45 r20 into r46;
    add r46 r27 into r47;
    add r47 r35 into r48;
    add r48 r44 into r49;
    div r49 2u32 into r50;
    shl 1u128 r50 into r51;
    div r5 r51 into r52;
    add r51 r52 into r53;
    shr r53 1u32 into r54;
    div r5 r54 into r55;
    add r54 r55 into r56;
    shr r56 1u32 into r57;
    div r5 r57 into r58;
    add r57 r58 into r59;
    shr r59 1u32 into r60;
    div r5 r60 into r61;
    add r60 r61 into r62;
    shr r62 1u32 into r63;
    div r5 r63 into r64;
    add r63 r64 into r65;
    shr r65 1u32 into r66;
    div r5 r66 into r67;
    add r66 r67 into r68;
    shr r68 1u32 into r69;
    div r5 r69 into r70;
    add r69 r70 into r71;
    shr r71 1u32 into r72;
    div r5 r72 into r73;
    lt r72 r73 into r74;
    ternary r74 r72 r73 into r75;
    ternary r6 0u128 r75 into r76;
    is.eq r2 r76 into r77;
    assert.eq r77 true;
    lt r3 r4 into r78;
    assert.eq r78 true;
    cast r3 r4 into r79 as PairKeyData;
    hash.bhp256 r79 into r80 as field;
    cast 1366943300field 1366943300field 6u8 0u128 aleo1qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq3ljyzc into r81 as TokenInfo;
    get.or_use tokens[r80] r81 into r82;
    assert.eq r82.total_supply 0u128;
    cast 0u128 0u128 into r83 as Pair;
    get.or_use pairs[r80] r83 into r84;
    add r82.total_supply r2 into r85;
    cast r82.name r82.symbol r82.decimals r85 r82.admin into r86 as TokenInfo;
    set r86 into tokens[r80];
    add r84.reserve_a r0 into r87;
    add r84.reserve_b r1 into r88;
    cast r87 r88 into r89 as Pair;
    set r89 into pairs[r80];

function add_liquidity:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as u128.public;
    input r5 as u128.public;
    input r6 as address.public;
    lt r0 r1 into r7;
    assert.eq r7 true;
    gt r2 0u128 into r8;
    gte r2 r4 into r9;
    and r8 r9 into r10;
    assert.eq r10 true;
    gt r3 0u128 into r11;
    gte r3 r5 into r12;
    and r11 r12 into r13;
    assert.eq r13 true;
    async add_liquidity r0 r1 r2 r3 r4 r5 self.caller r6 into r14;
    output r14 as veilswapv2.aleo/add_liquidity.future;

finalize add_liquidity:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as u128.public;
    input r5 as u128.public;
    input r6 as address.public;
    input r7 as address.public;
    lt r0 r1 into r8;
    assert.eq r8 true;
    cast r0 r1 into r9 as PairKeyData;
    hash.bhp256 r9 into r10 as field;
    get pairs[r10] into r11;
    get tokens[r10] into r12;
    mul r2 r12.total_supply into r13;
    div r13 r11.reserve_a into r14;
    mul r3 r12.total_supply into r15;
    div r15 r11.reserve_b into r16;
    lte r14 r16 into r17;
    ternary r17 r14 r16 into r18;
    gt r14 r16 into r19;
    mul r18 r11.reserve_a into r20;
    add r20 r12.total_supply into r21;
    sub r21 1u128 into r22;
    div r22 r12.total_supply into r23;
    ternary r19 r23 r2 into r24;
    gt r16 r14 into r25;
    mul r18 r11.reserve_b into r26;
    add r26 r12.total_supply into r27;
    sub r27 1u128 into r28;
    div r28 r12.total_supply into r29;
    ternary r25 r29 r3 into r30;
    gt r18 0u128 into r31;
    assert.eq r31 true;
    gte r24 r4 into r32;
    assert.eq r32 true;
    gte r30 r5 into r33;
    assert.eq r33 true;
    cast r0 r6 into r34 as BalanceKeyData;
    hash.bhp256 r34 into r35 as field;
    get balances[r35] into r36;
    sub r36 r24 into r37;
    set r37 into balances[r35];
    cast r1 r6 into r38 as BalanceKeyData;
    hash.bhp256 r38 into r39 as field;
    get balances[r39] into r40;
    sub r40 r30 into r41;
    set r41 into balances[r39];
    cast r10 r7 into r42 as BalanceKeyData;
    hash.bhp256 r42 into r43 as field;
    get.or_use balances[r43] 0u128 into r44;
    add r44 r18 into r45;
    set r45 into balances[r43];
    add r12.total_supply r18 into r46;
    cast r12.name r12.symbol r12.decimals r46 r12.admin into r47 as TokenInfo;
    set r47 into tokens[r10];
    add r11.reserve_a r24 into r48;
    add r11.reserve_b r30 into r49;
    cast r48 r49 into r50 as Pair;
    set r50 into pairs[r10];

function add_liquidity_privately:
    input r0 as PrivateToken.record;
    input r1 as PrivateToken.record;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as u128.public;
    input r5 as u128.public;
    input r6 as u128.public;
    input r7 as address.private;
    input r8 as address.public;
    lt r0.token r1.token into r9;
    assert.eq r9 true;
    gt r2 0u128 into r10;
    gte r2 r4 into r11;
    and r10 r11 into r12;
    assert.eq r12 true;
    gt r3 0u128 into r13;
    gte r3 r5 into r14;
    and r13 r14 into r15;
    assert.eq r15 true;
    gt r6 0u128 into r16;
    assert.eq r16 true;
    sub r0.amount r2 into r17;
    cast r0.owner r0.token r17 into r18 as PrivateToken.record;
    sub r1.amount r3 into r19;
    cast r1.owner r1.token r19 into r20 as PrivateToken.record;
    assert.eq r9 true;
    cast r0.token r1.token into r21 as PairKeyData;
    hash.bhp256 r21 into r22 as field;
    cast r7 r22 r6 into r23 as PrivateToken.record;
    async add_liquidity_privately r0.token r1.token r2 r3 r6 r4 r5 r8 into r24;
    output r23 as PrivateToken.record;
    output r18 as PrivateToken.record;
    output r20 as PrivateToken.record;
    output r24 as veilswapv2.aleo/add_liquidity_privately.future;

finalize add_liquidity_privately:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as u128.public;
    input r5 as u128.public;
    input r6 as u128.public;
    input r7 as address.public;
    lt r0 r1 into r8;
    assert.eq r8 true;
    cast r0 r1 into r9 as PairKeyData;
    hash.bhp256 r9 into r10 as field;
    get pairs[r10] into r11;
    get tokens[r10] into r12;
    mul r2 r12.total_supply into r13;
    div r13 r11.reserve_a into r14;
    mul r3 r12.total_supply into r15;
    div r15 r11.reserve_b into r16;
    lte r14 r16 into r17;
    ternary r17 r14 r16 into r18;
    lte r14 r18 into r19;
    mul r18 r11.reserve_a into r20;
    add r20 r12.total_supply into r21;
    sub r21 1u128 into r22;
    div r22 r12.total_supply into r23;
    ternary r19 r2 r23 into r24;
    lte r16 r18 into r25;
    mul r18 r11.reserve_b into r26;
    add r26 r12.total_supply into r27;
    sub r27 1u128 into r28;
    div r28 r12.total_supply into r29;
    ternary r25 r3 r29 into r30;
    gte r18 r4 into r31;
    assert.eq r31 true;
    gte r2 r24 into r32;
    gte r24 r5 into r33;
    and r32 r33 into r34;
    assert.eq r34 true;
    gte r3 r30 into r35;
    gte r30 r6 into r36;
    and r35 r36 into r37;
    assert.eq r37 true;
    cast r0 r7 into r38 as BalanceKeyData;
    hash.bhp256 r38 into r39 as field;
    get.or_use balances[r39] 0u128 into r40;
    add r40 r2 into r41;
    sub r41 r24 into r42;
    set r42 into balances[r39];
    cast r1 r7 into r43 as BalanceKeyData;
    hash.bhp256 r43 into r44 as field;
    get.or_use balances[r44] 0u128 into r45;
    add r45 r3 into r46;
    sub r46 r30 into r47;
    set r47 into balances[r44];
    cast r10 r7 into r48 as BalanceKeyData;
    hash.bhp256 r48 into r49 as field;
    get.or_use balances[r49] 0u128 into r50;
    add r50 r18 into r51;
    sub r51 r4 into r52;
    set r52 into balances[r49];
    add r12.total_supply r18 into r53;
    cast r12.name r12.symbol r12.decimals r53 r12.admin into r54 as TokenInfo;
    set r54 into tokens[r10];
    add r11.reserve_a r24 into r55;
    add r11.reserve_b r30 into r56;
    cast r55 r56 into r57 as Pair;
    set r57 into pairs[r10];

function remove_liquidity:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as u128.public;
    input r5 as address.public;
    lt r0 r1 into r6;
    assert.eq r6 true;
    gt r2 0u128 into r7;
    assert.eq r7 true;
    async remove_liquidity r0 r1 r2 r3 r4 self.caller r5 into r8;
    output r8 as veilswapv2.aleo/remove_liquidity.future;

finalize remove_liquidity:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as u128.public;
    input r5 as address.public;
    input r6 as address.public;
    lt r0 r1 into r7;
    assert.eq r7 true;
    cast r0 r1 into r8 as PairKeyData;
    hash.bhp256 r8 into r9 as field;
    get tokens[r9] into r10;
    get pairs[r9] into r11;
    mul r2 r11.reserve_a into r12;
    div r12 r10.total_supply into r13;
    mul r2 r11.reserve_b into r14;
    div r14 r10.total_supply into r15;
    gte r13 r3 into r16;
    gte r15 r4 into r17;
    and r16 r17 into r18;
    assert.eq r18 true;
    gt r13 0u128 into r19;
    gt r15 0u128 into r20;
    or r19 r20 into r21;
    assert.eq r21 true;
    cast r9 r5 into r22 as BalanceKeyData;
    hash.bhp256 r22 into r23 as field;
    get balances[r23] into r24;
    sub r24 r2 into r25;
    set r25 into balances[r23];
    sub r10.total_supply r2 into r26;
    cast r10.name r10.symbol r10.decimals r26 r10.admin into r27 as TokenInfo;
    set r27 into tokens[r9];
    sub r11.reserve_a r13 into r28;
    sub r11.reserve_b r15 into r29;
    cast r28 r29 into r30 as Pair;
    set r30 into pairs[r9];
    cast r0 r6 into r31 as BalanceKeyData;
    hash.bhp256 r31 into r32 as field;
    cast r1 r6 into r33 as BalanceKeyData;
    hash.bhp256 r33 into r34 as field;
    get.or_use balances[r32] 0u128 into r35;
    add r35 r13 into r36;
    set r36 into balances[r32];
    get.or_use balances[r34] 0u128 into r37;
    add r37 r15 into r38;
    set r38 into balances[r34];

function remove_liquidity_privately:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as PrivateToken.record;
    input r3 as u128.public;
    input r4 as u128.public;
    input r5 as u128.public;
    input r6 as address.private;
    input r7 as address.public;
    lt r0 r1 into r8;
    assert.eq r8 true;
    gt r3 0u128 into r9;
    assert.eq r9 true;
    assert.eq r8 true;
    cast r0 r1 into r10 as PairKeyData;
    hash.bhp256 r10 into r11 as field;
    assert.eq r11 r2.token;
    cast r6 r0 r4 into r12 as PrivateToken.record;
    cast r6 r1 r5 into r13 as PrivateToken.record;
    sub r2.amount r3 into r14;
    cast r2.owner r11 r14 into r15 as PrivateToken.record;
    async remove_liquidity_privately r11 r3 r4 r5 r0 r7 r1 into r16;
    output r12 as PrivateToken.record;
    output r13 as PrivateToken.record;
    output r15 as PrivateToken.record;
    output r16 as veilswapv2.aleo/remove_liquidity_privately.future;

finalize remove_liquidity_privately:
    input r0 as field.public;
    input r1 as u128.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as field.public;
    input r5 as address.public;
    input r6 as field.public;
    get tokens[r0] into r7;
    get pairs[r0] into r8;
    mul r1 r8.reserve_a into r9;
    div r9 r7.total_supply into r10;
    mul r1 r8.reserve_b into r11;
    div r11 r7.total_supply into r12;
    gte r10 r2 into r13;
    gte r12 r3 into r14;
    and r13 r14 into r15;
    assert.eq r15 true;
    gt r10 0u128 into r16;
    gt r12 0u128 into r17;
    or r16 r17 into r18;
    assert.eq r18 true;
    sub r7.total_supply r1 into r19;
    cast r7.name r7.symbol r7.decimals r19 r7.admin into r20 as TokenInfo;
    set r20 into tokens[r0];
    sub r8.reserve_a r10 into r21;
    sub r8.reserve_b r12 into r22;
    cast r21 r22 into r23 as Pair;
    set r23 into pairs[r0];
    cast r4 r5 into r24 as BalanceKeyData;
    hash.bhp256 r24 into r25 as field;
    cast r6 r5 into r26 as BalanceKeyData;
    hash.bhp256 r26 into r27 as field;
    get.or_use balances[r25] 0u128 into r28;
    add r28 r10 into r29;
    sub r29 r2 into r30;
    set r30 into balances[r25];
    get.or_use balances[r27] 0u128 into r31;
    add r31 r12 into r32;
    sub r32 r3 into r33;
    set r33 into balances[r27];

function swap_exact_tokens_for_tokens:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.public;
    is.neq r0 r1 into r5;
    assert.eq r5 true;
    gt r2 0u128 into r6;
    assert.eq r6 true;
    async swap_exact_tokens_for_tokens r0 r1 r2 r3 self.caller r4 into r7;
    output r7 as veilswapv2.aleo/swap_exact_tokens_for_tokens.future;

finalize swap_exact_tokens_for_tokens:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.public;
    input r5 as address.public;
    lt r0 r1 into r6;
    ternary r6 r0 r1 into r7;
    ternary r6 r1 r0 into r8;
    lt r7 r8 into r9;
    assert.eq r9 true;
    cast r7 r8 into r10 as PairKeyData;
    hash.bhp256 r10 into r11 as field;
    get pairs[r11] into r12;
    is.eq r7 r0 into r13;
    ternary r13 r12.reserve_a r12.reserve_b into r14;
    is.eq r7 r1 into r15;
    ternary r15 r12.reserve_a r12.reserve_b into r16;
    mul r2 997u128 into r17;
    mul r17 r16 into r18;
    mul r14 1000u128 into r19;
    add r19 r17 into r20;
    div r18 r20 into r21;
    gte r21 r3 into r22;
    assert.eq r22 true;
    gt r21 0u128 into r23;
    assert.eq r23 true;
    cast r0 r4 into r24 as BalanceKeyData;
    hash.bhp256 r24 into r25 as field;
    get balances[r25] into r26;
    sub r26 r2 into r27;
    set r27 into balances[r25];
    add r14 r2 into r28;
    sub r16 r21 into r29;
    ternary r13 r28 r29 into r30;
    is.eq r8 r0 into r31;
    ternary r31 r28 r29 into r32;
    cast r30 r32 into r33 as Pair;
    set r33 into pairs[r11];
    cast r1 r5 into r34 as BalanceKeyData;
    hash.bhp256 r34 into r35 as field;
    get.or_use balances[r35] 0u128 into r36;
    add r36 r21 into r37;
    set r37 into balances[r35];

function swap_exact_private_for_public:
    input r0 as PrivateToken.record;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.public;
    is.neq r0.token r1 into r5;
    assert.eq r5 true;
    gt r2 0u128 into r6;
    assert.eq r6 true;
    sub r0.amount r2 into r7;
    cast r0.owner r0.token r7 into r8 as PrivateToken.record;
    async swap_exact_private_for_public r0.token r1 r2 r3 r4 into r9;
    output r8 as PrivateToken.record;
    output r9 as veilswapv2.aleo/swap_exact_private_for_public.future;

finalize swap_exact_private_for_public:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.public;
    lt r0 r1 into r5;
    ternary r5 r0 r1 into r6;
    ternary r5 r1 r0 into r7;
    lt r6 r7 into r8;
    assert.eq r8 true;
    cast r6 r7 into r9 as PairKeyData;
    hash.bhp256 r9 into r10 as field;
    get pairs[r10] into r11;
    is.eq r6 r0 into r12;
    ternary r12 r11.reserve_a r11.reserve_b into r13;
    is.eq r6 r1 into r14;
    ternary r14 r11.reserve_a r11.reserve_b into r15;
    mul r2 997u128 into r16;
    mul r16 r15 into r17;
    mul r13 1000u128 into r18;
    add r18 r16 into r19;
    div r17 r19 into r20;
    gte r20 r3 into r21;
    assert.eq r21 true;
    gt r20 0u128 into r22;
    assert.eq r22 true;
    add r13 r2 into r23;
    sub r15 r20 into r24;
    ternary r12 r23 r24 into r25;
    is.eq r7 r0 into r26;
    ternary r26 r23 r24 into r27;
    cast r25 r27 into r28 as Pair;
    set r28 into pairs[r10];
    cast r1 r4 into r29 as BalanceKeyData;
    hash.bhp256 r29 into r30 as field;
    get.or_use balances[r30] 0u128 into r31;
    add r31 r20 into r32;
    set r32 into balances[r30];

function swap_exact_private_for_private:
    input r0 as PrivateToken.record;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.private;
    input r5 as address.public;
    is.neq r0.token r1 into r6;
    assert.eq r6 true;
    gt r2 0u128 into r7;
    assert.eq r7 true;
    cast r4 r1 r3 into r8 as PrivateToken.record;
    sub r0.amount r2 into r9;
    cast r0.owner r0.token r9 into r10 as PrivateToken.record;
    async swap_exact_private_for_private r0.token r1 r2 r3 r5 into r11;
    output r8 as PrivateToken.record;
    output r10 as PrivateToken.record;
    output r11 as veilswapv2.aleo/swap_exact_private_for_private.future;

finalize swap_exact_private_for_private:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.public;
    lt r0 r1 into r5;
    ternary r5 r0 r1 into r6;
    ternary r5 r1 r0 into r7;
    lt r6 r7 into r8;
    assert.eq r8 true;
    cast r6 r7 into r9 as PairKeyData;
    hash.bhp256 r9 into r10 as field;
    get pairs[r10] into r11;
    is.eq r6 r0 into r12;
    ternary r12 r11.reserve_a r11.reserve_b into r13;
    is.eq r6 r1 into r14;
    ternary r14 r11.reserve_a r11.reserve_b into r15;
    mul r2 997u128 into r16;
    mul r16 r15 into r17;
    mul r13 1000u128 into r18;
    add r18 r16 into r19;
    div r17 r19 into r20;
    gte r20 r3 into r21;
    assert.eq r21 true;
    gt r20 0u128 into r22;
    assert.eq r22 true;
    add r13 r2 into r23;
    sub r15 r20 into r24;
    ternary r12 r23 r24 into r25;
    is.eq r7 r0 into r26;
    ternary r26 r23 r24 into r27;
    cast r25 r27 into r28 as Pair;
    set r28 into pairs[r10];
    cast r1 r4 into r29 as BalanceKeyData;
    hash.bhp256 r29 into r30 as field;
    sub r20 r3 into r31;
    get.or_use balances[r30] 0u128 into r32;
    add r32 r31 into r33;
    set r33 into balances[r30];

function swap_tokens_for_exact_tokens:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.public;
    is.neq r0 r1 into r5;
    assert.eq r5 true;
    gt r3 0u128 into r6;
    assert.eq r6 true;
    async swap_tokens_for_exact_tokens r0 r1 r3 r2 self.caller r4 into r7;
    output r7 as veilswapv2.aleo/swap_tokens_for_exact_tokens.future;

finalize swap_tokens_for_exact_tokens:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.public;
    input r5 as address.public;
    lt r0 r1 into r6;
    ternary r6 r0 r1 into r7;
    ternary r6 r1 r0 into r8;
    lt r7 r8 into r9;
    assert.eq r9 true;
    cast r7 r8 into r10 as PairKeyData;
    hash.bhp256 r10 into r11 as field;
    get pairs[r11] into r12;
    is.eq r7 r0 into r13;
    ternary r13 r12.reserve_a r12.reserve_b into r14;
    is.eq r7 r1 into r15;
    ternary r15 r12.reserve_a r12.reserve_b into r16;
    mul r14 r2 into r17;
    mul r17 1000u128 into r18;
    sub r16 r2 into r19;
    mul r19 997u128 into r20;
    div r18 r20 into r21;
    add r21 1u128 into r22;
    lte r22 r3 into r23;
    assert.eq r23 true;
    gt r22 0u128 into r24;
    assert.eq r24 true;
    cast r0 r4 into r25 as BalanceKeyData;
    hash.bhp256 r25 into r26 as field;
    get balances[r26] into r27;
    sub r27 r22 into r28;
    set r28 into balances[r26];
    add r14 r22 into r29;
    ternary r13 r29 r19 into r30;
    is.eq r8 r0 into r31;
    ternary r31 r29 r19 into r32;
    cast r30 r32 into r33 as Pair;
    set r33 into pairs[r11];
    cast r1 r5 into r34 as BalanceKeyData;
    hash.bhp256 r34 into r35 as field;
    get.or_use balances[r35] 0u128 into r36;
    add r36 r2 into r37;
    set r37 into balances[r35];

function swap_private_for_exact_public:
    input r0 as PrivateToken.record;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.public;
    input r5 as address.public;
    is.neq r0.token r1 into r6;
    assert.eq r6 true;
    gt r3 0u128 into r7;
    assert.eq r7 true;
    sub r0.amount r2 into r8;
    cast r0.owner r0.token r8 into r9 as PrivateToken.record;
    async swap_private_for_exact_public r0.token r1 r3 r2 r5 r4 into r10;
    output r9 as PrivateToken.record;
    output r10 as veilswapv2.aleo/swap_private_for_exact_public.future;

finalize swap_private_for_exact_public:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.public;
    input r5 as address.public;
    lt r0 r1 into r6;
    ternary r6 r0 r1 into r7;
    ternary r6 r1 r0 into r8;
    lt r7 r8 into r9;
    assert.eq r9 true;
    cast r7 r8 into r10 as PairKeyData;
    hash.bhp256 r10 into r11 as field;
    get pairs[r11] into r12;
    is.eq r7 r0 into r13;
    ternary r13 r12.reserve_a r12.reserve_b into r14;
    is.eq r7 r1 into r15;
    ternary r15 r12.reserve_a r12.reserve_b into r16;
    mul r14 r2 into r17;
    mul r17 1000u128 into r18;
    sub r16 r2 into r19;
    mul r19 997u128 into r20;
    div r18 r20 into r21;
    add r21 1u128 into r22;
    lte r22 r3 into r23;
    assert.eq r23 true;
    gt r22 0u128 into r24;
    assert.eq r24 true;
    cast r0 r4 into r25 as BalanceKeyData;
    hash.bhp256 r25 into r26 as field;
    sub r3 r22 into r27;
    get.or_use balances[r26] 0u128 into r28;
    add r28 r27 into r29;
    set r29 into balances[r26];
    add r14 r22 into r30;
    ternary r13 r30 r19 into r31;
    is.eq r8 r0 into r32;
    ternary r32 r30 r19 into r33;
    cast r31 r33 into r34 as Pair;
    set r34 into pairs[r11];
    cast r1 r5 into r35 as BalanceKeyData;
    hash.bhp256 r35 into r36 as field;
    get.or_use balances[r36] 0u128 into r37;
    add r37 r2 into r38;
    set r38 into balances[r36];

function swap_private_for_exact_private:
    input r0 as PrivateToken.record;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.private;
    input r5 as address.public;
    is.neq r0.token r1 into r6;
    assert.eq r6 true;
    gt r3 0u128 into r7;
    assert.eq r7 true;
    cast r4 r1 r3 into r8 as PrivateToken.record;
    sub r0.amount r2 into r9;
    cast r0.owner r0.token r9 into r10 as PrivateToken.record;
    async swap_private_for_exact_private r0.token r1 r3 r2 r5 into r11;
    output r8 as PrivateToken.record;
    output r10 as PrivateToken.record;
    output r11 as veilswapv2.aleo/swap_private_for_exact_private.future;

finalize swap_private_for_exact_private:
    input r0 as field.public;
    input r1 as field.public;
    input r2 as u128.public;
    input r3 as u128.public;
    input r4 as address.public;
    lt r0 r1 into r5;
    ternary r5 r0 r1 into r6;
    ternary r5 r1 r0 into r7;
    lt r6 r7 into r8;
    assert.eq r8 true;
    cast r6 r7 into r9 as PairKeyData;
    hash.bhp256 r9 into r10 as field;
    get pairs[r10] into r11;
    is.eq r6 r0 into r12;
    ternary r12 r11.reserve_a r11.reserve_b into r13;
    is.eq r6 r1 into r14;
    ternary r14 r11.reserve_a r11.reserve_b into r15;
    mul r13 r2 into r16;
    mul r16 1000u128 into r17;
    sub r15 r2 into r18;
    mul r18 997u128 into r19;
    div r17 r19 into r20;
    add r20 1u128 into r21;
    lte r21 r3 into r22;
    assert.eq r22 true;
    gt r21 0u128 into r23;
    assert.eq r23 true;
    cast r0 r4 into r24 as BalanceKeyData;
    hash.bhp256 r24 into r25 as field;
    sub r3 r21 into r26;
    get.or_use balances[r25] 0u128 into r27;
    add r27 r26 into r28;
    set r28 into balances[r25];
    add r13 r21 into r29;
    ternary r12 r29 r18 into r30;
    is.eq r7 r0 into r31;
    ternary r31 r29 r18 into r32;
    cast r30 r32 into r33 as Pair;
    set r33 into pairs[r10];

constructor:
    assert.eq edition 0u16;
