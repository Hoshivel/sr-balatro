-- Dual-runtime test suite for sr-balatro v0.1.0 (LuaJIT and Lua 5.1 compatible).
-- Run from repo root: luajit tests/run_tests.lua  OR  lua5.1 tests/run_tests.lua

local passed = 0
local failed = 0

local function assert_true(cond, msg)
    if cond then
        passed = passed + 1
    else
        failed = failed + 1
        error("ASSERTION FAILED: " .. tostring(msg), 2)
    end
end

local function assert_eq(actual, expected, msg)
    if actual == expected then
        passed = passed + 1
    else
        failed = failed + 1
        error(string.format("ASSERTION FAILED: %s (expected=%s, actual=%s)",
            tostring(msg), tostring(expected), tostring(actual)), 2)
    end
end

local function assert_near(actual, expected, eps, msg)
    eps = eps or 1e-6
    if type(actual) == "number" and math.abs(actual - expected) <= eps then
        passed = passed + 1
    else
        failed = failed + 1
        error(string.format("ASSERTION FAILED: %s (expected=%s, actual=%s)",
            tostring(msg), tostring(expected), tostring(actual)), 2)
    end
end

local function run_test(name, fn)
    local ok, err = pcall(fn)
    if ok then
        print("[PASS] " .. name)
    else
        failed = failed + 1
        print("[FAIL] " .. name .. " -> " .. tostring(err))
    end
end

local function load_lua_file(path)
    local chunk, err = loadfile(path)
    assert_true(chunk ~= nil, "loadfile failed for " .. path .. ": " .. tostring(err))
    return chunk()
end

local function count_keys(tbl)
    local n = 0
    for _ in pairs(tbl) do
        n = n + 1
    end
    return n
end

-- =========================================================================
-- Section A: Pure chain_engine.lua unit tests (zero Steamodded globals)
-- =========================================================================
local engine = load_lua_file("src/chain_engine.lua")

run_test("A1: chain_engine metadata and suit helpers", function()
    assert_eq(#engine.ELEMENTS, 5, "5 elements defined")
    assert_eq(#engine.REACTIONS, 5, "5 reactions defined")
    assert_true(engine.is_flame_suit("Hearts"), "Hearts is flame suit")
    assert_true(engine.is_flame_suit("Diamonds"), "Diamonds is flame suit")
    assert_true(not engine.is_flame_suit("Spades"), "Spades is not flame suit")
    assert_true(engine.is_frost_suit("Spades"), "Spades is frost suit")
    assert_true(engine.is_frost_suit("Clubs"), "Clubs is frost suit")
    assert_true(not engine.is_frost_suit("Hearts"), "Hearts is not frost suit")
end)

run_test("A2: apply_mark and consume_mark lifecycle", function()
    local st = engine.new_state()
    assert_eq(engine.apply_mark(st, "vine", 2), 2, "apply 2 vine marks")
    assert_eq(engine.apply_mark(st, "invalid", 5), 0, "invalid element ignored")
    assert_true(engine.has_any_mark(st), "has_any_mark true after apply")
    assert_true(engine.consume_mark(st, "vine"), "consume first vine")
    assert_eq(st.marks.vine, 1, "1 vine remaining")
    assert_true(engine.consume_mark(st, "vine"), "consume second vine")
    assert_true(not engine.consume_mark(st, "vine"), "cannot consume empty vine")
    assert_true(not engine.has_any_mark(st), "has_any_mark false when cleared")
end)

run_test("A3: trigger_flame wildfire streak and vine_burn detonation", function()
    local st = engine.new_state()
    local r1 = engine.trigger_flame(st, 2, 2)
    assert_eq(r1.reaction, "wildfire", "wildfire reaction triggered")
    assert_eq(r1.mult, 4, "2 hearts * 2 base_gain = 4 mult")
    assert_eq(st.flame_streak, 2, "flame streak incremented by 2")
    assert_eq(r1.xmult, 1, "no vine means xmult=1")

    engine.apply_mark(st, "vine", 1)
    local r2 = engine.trigger_flame(st, 1, 2)
    assert_eq(r2.reaction, "vine_burn", "vine_burn detonates active vine")
    assert_eq(r2.consumed, "vine", "vine mark consumed")
    assert_near(r2.xmult, 1.5, 1e-6, "vine_burn grants 1.5x mult")
    assert_eq(st.marks.vine, 0, "vine mark is now 0")
    assert_eq(engine.distinct_reaction_count(st), 2, "wildfire + vine_burn counted")
end)

run_test("A4: trigger_flame high streak scaling and get_vine_xmult", function()
    local st = engine.new_state()
    assert_near(engine.get_vine_xmult(st), 1.5, 1e-6, "base vine xmult is 1.5")
    st.flame_streak = 6
    assert_near(engine.get_vine_xmult(st), 1.75, 1e-6, "streak 6+ vine xmult is 1.75")
    engine.apply_mark(st, "vine", 1)
    local r = engine.trigger_flame(st, 0, 2)
    assert_eq(r.reaction, "vine_burn", "detonates vine with suit_count=0")
    assert_near(r.xmult, 1.75, 1e-6, "streak >= 6 scales vine_burn to 1.75x")
end)

run_test("A5: trigger_frost accumulation, shatter, and zero phantom frost mark", function()
    local st = engine.new_state()
    local r1 = engine.trigger_frost(st, 2)
    assert_eq(r1.reaction, "frost_mark", "below 3 stacks marks frost")
    assert_eq(r1.chips, 30, "2 frost cards = 30 chips")
    assert_eq(st.frost_stacks, 2, "2 frost stacks stored")
    assert_eq(engine.distinct_reaction_count(st), 0, "frost_mark not yet a reaction")

    local r2 = engine.trigger_frost(st, 2)
    assert_eq(r2.reaction, "frost_shatter", "4 total stacks triggers shatter")
    assert_eq(r2.chips, 120, "shatter chips = 120")
    assert_eq(r2.mult, 12, "shatter mult = 12")
    assert_eq(r2.consumed, "frost", "consumes frost stacks")
    assert_eq(st.frost_stacks, 1, "1 leftover stack after consuming 3")
    assert_true(st.marks.frost <= st.frost_stacks, "frost mark capped by remaining stacks")
    assert_eq(engine.distinct_reaction_count(st), 1, "frost_shatter recorded")

    -- Exact 3-stack shatter must leave zero phantom frost mark.
    local st2 = engine.new_state()
    engine.trigger_frost(st2, 1)
    engine.trigger_frost(st2, 1)
    local r3 = engine.trigger_frost(st2, 1)
    assert_eq(r3.reaction, "frost_shatter", "exact 3 stacks shatters")
    assert_eq(st2.frost_stacks, 0, "0 stacks left after exact 3-stack shatter")
    assert_eq(st2.marks.frost, 0, "no phantom frost mark after exact shatter")
end)

run_test("A6: trigger_wall discard chips and once-per-round final-hand shield", function()
    local st = engine.new_state()
    local r1 = engine.trigger_wall(st, 3, false)
    assert_eq(r1.reaction, "wall_bastion", "wall_bastion reaction")
    assert_eq(r1.chips, 75, "3 discards * 25 = 75 chips")
    assert_true(not r1.guarded, "normal hand is not final-hand shield")

    local g1 = engine.trigger_wall(st, 2, true)
    assert_true(g1.guarded, "first final-hand shield succeeds")
    assert_eq(g1.chips, 110, "shield chips = 2*25 + 60 = 110")
    assert_true(st.wall_guard_used, "wall_guard_used flag set")

    local g2 = engine.trigger_wall(st, 2, true)
    assert_true(not g2.guarded, "shield does not fire twice in same round")
    assert_eq(g2.chips, 50, "subsequent final-hand call grants normal discard chips only")
end)

run_test("A7: trigger_vine marks hand and rewards low hands", function()
    local st = engine.new_state()
    local low = engine.trigger_vine(st, 3)
    assert_eq(low.chips, 50, "3-card hand gets +50 chips")
    assert_eq(st.marks.vine, 1, "vine mark applied")

    local big = engine.trigger_vine(st, 5)
    assert_eq(big.chips, 0, "5-card hand gets 0 bonus chips")
    assert_eq(st.marks.vine, 2, "vine mark stacked to 2")
end)

run_test("A8: trigger_rift non-vine priority, preserve_vine, and discard charge", function()
    local st = engine.new_state()
    local rd = engine.trigger_rift(st, true, false)
    assert_eq(rd.reaction, "rift_knock", "discard triggers rift_knock")
    assert_eq(rd.mult, 6, "discard charges +6 mult")
    assert_eq(st.rift_bonus_mult, 6, "stored rift mult tracked")

    -- Both vine and frost active: must consume frost first, leaving vine intact.
    engine.apply_mark(st, "vine", 1)
    engine.apply_mark(st, "frost", 1)
    local rr = engine.trigger_rift(st, false, true)
    assert_eq(rr.reaction, "rift_knock", "retrigger records rift_knock")
    assert_eq(rr.retrigger, 1, "final card retriggers once")
    assert_eq(rr.consumed, "frost", "non-vine frost mark consumed before vine")
    assert_eq(st.marks.vine, 1, "vine mark preserved")

    -- Only vine left, with preserve_vine=true: skips vine.
    st.marks.rift = 0
    local rp = engine.trigger_rift(st, false, true, { preserve_vine = true })
    assert_eq(rp.retrigger, 0, "preserve_vine skips vine-only retrigger")
    assert_eq(st.marks.vine, 1, "vine still active for Flame")

    -- Without preserve_vine, vine is consumed as lowest priority fallback.
    local rf = engine.trigger_rift(st, false, true)
    assert_eq(rf.retrigger, 1, "fallback consumes vine when preserve_vine is false")
    assert_eq(rf.consumed, "vine", "vine consumed last")

    local rn = engine.trigger_rift(st, false, false)
    assert_eq(rn.retrigger, 0, "non-final card does not retrigger")
end)

run_test("A9: reset_round vs reset_run state separation", function()
    local st = engine.new_state()
    engine.trigger_flame(st, 2, 2)
    engine.trigger_frost(st, 2)
    engine.trigger_wall(st, 1, true)
    engine.trigger_vine(st, 2)
    engine.trigger_rift(st, true, false)
    assert_eq(engine.distinct_reaction_count(st), 3, "wildfire, wall_bastion, rift_knock")

    engine.reset_round(st)
    assert_eq(engine.distinct_reaction_count(st), 0, "round reactions cleared")
    assert_true(not st.wall_guard_used, "wall guard reset")
    assert_eq(st.marks.vine, 0, "round marks cleared")
    assert_eq(st.rift_bonus_mult, 0, "rift bonus cleared")
    assert_eq(st.flame_streak, 2, "run flame streak preserved across rounds")
    assert_eq(st.frost_stacks, 2, "run frost stacks preserved across rounds")

    engine.reset_run(st)
    assert_eq(st.flame_streak, 0, "flame streak reset on run reset")
    assert_eq(st.frost_stacks, 0, "frost stacks reset on run reset")
end)

-- =========================================================================
-- Section B: Steamodded v1.0.0~BETA mock harness executing main.lua
-- =========================================================================
local en_loc = load_lua_file("localization/en-us.lua")
local opened_urls = {}
local queued_events = {}
local added_cards = {}

local registered = {
    atlases = {},
    jokers = {},
    backs = {},
    challenges = {},
}

local function make_card_obj(suit)
    return {
        base = { suit = suit },
        is_suit = function(self, s)
            return self.base.suit == s
        end,
    }
end

local function make_joker_instance(def, full_key)
    local extra_copy = {}
    if def.config and type(def.config.extra) == "table" then
        for k, v in pairs(def.config.extra) do
            extra_copy[k] = v
        end
    end
    return {
        key = full_key,
        ability = { extra = extra_copy, name = full_key },
        config = { center = { key = full_key } },
    }
end

local function collect_buttons(node, out)
    if type(node) ~= "table" then
        return
    end
    if node.config and node.config.button == "srm_open_url" then
        out[#out + 1] = node
    end
    if type(node.nodes) == "table" then
        for _, child in ipairs(node.nodes) do
            collect_buttons(child, out)
        end
    end
end

Event = function(spec)
    return spec
end

HEX = function(hex_str)
    assert_true(type(hex_str) == "string" and #hex_str == 6, "valid hex colour: " .. tostring(hex_str))
    return { 0.5, 0.5, 0.5, 1 }
end

localize = function(key)
    local dict = en_loc.misc and en_loc.misc.dictionary
    if dict and dict[key] then
        return dict[key]
    end
    return "ERROR"
end

love = {
    system = {
        openURL = function(url)
            opened_urls[#opened_urls + 1] = url
        end,
    },
}

G = {
    play = { tag = "play" },
    hand = { tag = "hand" },
    C = {
        BLACK = { 0, 0, 0, 1 },
        GOLD = { 1, 0.8, 0.2, 1 },
        ORANGE = { 0.9, 0.5, 0.1, 1 },
        BLUE = { 0.2, 0.5, 0.9, 1 },
        GREY = { 0.6, 0.6, 0.6, 1 },
        MULT = { 0.9, 0.3, 0.2, 1 },
        CHIPS = { 0.2, 0.7, 0.95, 1 },
        GREEN = { 0.2, 0.8, 0.4, 1 },
        PURPLE = { 0.6, 0.3, 0.9, 1 },
        UI = {
            TEXT_LIGHT = { 1, 1, 1, 1 },
        },
    },
    UIT = {
        ROOT = "ROOT",
        C = "C",
        R = "R",
        T = "T",
    },
    FUNCS = {},
    GAME = {
        current_round = {
            discards_left = 3,
            hands_left = 2,
        },
    },
    E_MANAGER = {
        add_event = function(self, ev)
            queued_events[#queued_events + 1] = ev
        end,
    },
    jokers = {
        config = { card_limit = 5 },
        cards = {},
        emplace = function(self, card)
            self.cards[#self.cards + 1] = card
        end,
    },
}

SMODS = {
    current_mod = { id = "sr_balatro", prefix = "srm" },
    load_file = function(path)
        return loadfile(path)
    end,
    Atlas = function(def)
        registered.atlases[def.key] = def
        return def
    end,
    Joker = function(def)
        registered.jokers["j_srm_" .. def.key] = def
        return def
    end,
    Back = function(def)
        registered.backs["b_srm_" .. def.key] = def
        return def
    end,
    Challenge = function(def)
        registered.challenges["c_srm_" .. def.key] = def
        return def
    end,
    add_card = function(spec)
        added_cards[#added_cards + 1] = spec
        G.jokers.cards[#G.jokers.cards + 1] = spec
        return spec
    end,
}

local SRM = load_lua_file("main.lua")

run_test("B1: main.lua registers exact atlases, jokers, decks, challenges", function()
    assert_eq(count_keys(registered.atlases), 2, "2 atlases registered")
    assert_eq(registered.atlases.sr_atlas.px, 71, "sr_atlas px=71")
    assert_eq(registered.atlases.sr_atlas.py, 95, "sr_atlas py=95")
    assert_eq(registered.atlases.modicon.px, 34, "modicon px=34")
    assert_eq(registered.atlases.modicon.py, 34, "modicon py=34")

    assert_eq(count_keys(registered.jokers), 6, "6 jokers registered")
    assert_eq(count_keys(registered.backs), 2, "2 decks registered")
    assert_eq(count_keys(registered.challenges), 2, "2 challenges registered")

    local expected_jokers = {
        "j_srm_sr_flame", "j_srm_sr_frost", "j_srm_sr_wall",
        "j_srm_sr_vine", "j_srm_sr_rift", "j_srm_sr_tree",
    }
    for _, key in ipairs(expected_jokers) do
        assert_true(registered.jokers[key] ~= nil, "joker exists: " .. key)
    end
    assert_true(registered.backs.b_srm_sr_astrolabe ~= nil, "astrolabe deck exists")
    assert_true(registered.backs.b_srm_sr_frostfire ~= nil, "frostfire deck exists")
    assert_true(registered.challenges.c_srm_sr_chain_trial ~= nil, "chain_trial exists")
    assert_true(registered.challenges.c_srm_sr_glass_bridge ~= nil, "glass_bridge exists")
end)

run_test("B2: Real Balatro evaluation order, Joker hooks, Rift/Flame sync & Blueprint safety", function()
    G.GAME.selected_back = nil
    G.GAME.current_round.discards_left = 3
    G.GAME.current_round.hands_left = 1
    SMODS.current_mod.reset_game_globals(true)
    local st = SRM.get_state()

    local c_heart = make_card_obj("Hearts")
    local c_spade = make_card_obj("Spades")
    local scoring_hand = { c_heart, c_spade }

    local vine_def = registered.jokers.j_srm_sr_vine
    local vine_card = make_joker_instance(vine_def, "j_srm_sr_vine")
    local flame_def = registered.jokers.j_srm_sr_flame
    local flame_card = make_joker_instance(flame_def, "j_srm_sr_flame")
    local frost_def = registered.jokers.j_srm_sr_frost
    local frost_card = make_joker_instance(frost_def, "j_srm_sr_frost")
    local wall_def = registered.jokers.j_srm_sr_wall
    local wall_card = make_joker_instance(wall_def, "j_srm_sr_wall")
    local rift_def = registered.jokers.j_srm_sr_rift
    local rift_card = make_joker_instance(rift_def, "j_srm_sr_rift")
    local tree_def = registered.jokers.j_srm_sr_tree
    local tree_card = make_joker_instance(tree_def, "j_srm_sr_tree")

    -- Equip Vine + Rift + Flame together to test same-hand coordination.
    G.jokers.cards = { vine_card, rift_card, flame_card }

    -- Step 0: Rift charges once on pre_discard, NOT on per-card context.discard.
    local rd_pre = rift_def:calculate(rift_card, { pre_discard = true })
    assert_true(rd_pre ~= nil, "rift charges on pre_discard")
    assert_eq(st.rift_bonus_mult, 6, "rift charges +6 once per discard action")
    local rd_card = rift_def:calculate(rift_card, { discard = true, other_card = c_heart })
    assert_eq(rd_card, nil, "rift ignores per-card context.discard")
    assert_eq(st.rift_bonus_mult, 6, "no double-charging on context.discard")
    assert_eq(rift_def:loc_vars({}, rift_card).vars[2], 6, "rift loc_vars synced to 6")

    -- Step 1: context.before (Vine marks hand with Vine)
    local vine_before = vine_def:calculate(vine_card, { before = true, full_hand = scoring_hand })
    assert_true(vine_before ~= nil, "vine before returns message")
    assert_eq(st.marks.vine, 1, "vine mark set by sr_vine")

    -- Step 2: context.repetition (Rift consumes its own rift mark, preserving vine for Flame!)
    local rr = rift_def:calculate(rift_card, {
        repetition = true, cardarea = G.play, other_card = c_spade, scoring_hand = scoring_hand,
    })
    assert_eq(rr.repetitions, 1, "rift retriggers final card using non-vine mark")
    assert_eq(st.marks.vine, 1, "vine preserved for sr_flame in same hand")

    -- With only vine left and sr_flame present, Rift preserves vine completely.
    local rr_skip = rift_def:calculate(rift_card, {
        repetition = true, cardarea = G.play, other_card = c_spade, scoring_hand = scoring_hand,
    })
    assert_eq(rr_skip, nil, "rift skips vine-only retrigger when sr_flame is equipped")
    assert_eq(st.marks.vine, 1, "vine still intact before sr_flame joker_main")

    -- Step 3: context.individual (Flame scales Heart without consuming vine; Frost stacks/shatters)
    local f_bp = flame_def:calculate(flame_card, {
        individual = true, cardarea = G.play, other_card = c_heart, blueprint = true,
    })
    assert_eq(f_bp, nil, "blueprint flame does not mutate on individual")
    assert_eq(flame_card.ability.extra.mult, 0, "blueprint did not increment flame mult")

    local f_ind = flame_def:calculate(flame_card, {
        individual = true, cardarea = G.play, other_card = c_heart,
    })
    assert_true(f_ind ~= nil, "flame scores heart")
    assert_eq(flame_card.ability.extra.mult, 2, "flame mult scaled to 2")

    local fr1 = frost_def:calculate(frost_card, {
        individual = true, cardarea = G.play, other_card = c_spade,
    })
    assert_eq(fr1.chips, 15, "frost stack 1 gives 15 chips")
    local fr_bp = frost_def:calculate(frost_card, {
        individual = true, cardarea = G.play, other_card = c_spade, blueprint = true,
    })
    assert_eq(fr_bp.chips, 15, "blueprint frost returns 15 chips")
    assert_eq(st.frost_stacks, 1, "blueprint frost does not mutate stacks")
    frost_def:calculate(frost_card, {
        individual = true, cardarea = G.play, other_card = c_spade,
    })
    local fr3 = frost_def:calculate(frost_card, {
        individual = true, cardarea = G.play, other_card = c_spade,
    })
    assert_eq(fr3.chips, 120, "frost shatter chips=120")
    assert_eq(fr3.mult, 12, "frost shatter mult=12")
    assert_eq(st.marks.frost, 0, "no phantom frost mark after shatter")
    assert_eq(#frost_def:loc_vars({}, frost_card).vars, 3, "frost loc_vars has 3 vars")

    -- Step 4: context.joker_main
    local vine_main = vine_def:calculate(vine_card, { joker_main = true, full_hand = scoring_hand })
    assert_eq(vine_main.chips, 50, "vine grants +50 chips on 2-card hand")
    assert_eq(#vine_def:loc_vars({}, vine_card).vars, 2, "vine loc_vars has 2 vars")

    local f_vars_low = flame_def:loc_vars({}, flame_card).vars
    assert_eq(#f_vars_low, 4, "flame loc_vars has 4 vars")
    assert_near(f_vars_low[3], 1.5, 1e-6, "flame dynamic loc_vars shows 1.5x below streak 6")

    local f_main = flame_def:calculate(flame_card, { joker_main = true })
    assert_eq(f_main.mult, 2, "flame returns scaled mult")
    assert_near(f_main.xmult, 1.5, 1e-6, "flame detonates vine for 1.5x in same hand")
    assert_true(string.find(f_main.message, "X1.5", 1, true) ~= nil, "vine_burn popup shows X1.5")
    assert_eq(st.marks.vine, 0, "vine consumed by flame")

    -- Verify dynamic loc_vars updates to 1.75x at streak >= 6.
    st.flame_streak = 6
    local f_vars_high = flame_def:loc_vars({}, flame_card).vars
    assert_near(f_vars_high[3], 1.75, 1e-6, "flame dynamic loc_vars shows 1.75x at streak 6+")
    assert_eq(f_vars_high[4], 6, "flame loc_vars exposes streak=6")

    -- Wall normal hand then final-hand Bastion Shield (+60 bonus chips via res.chips).
    G.GAME.current_round.hands_left = 1
    local wm_normal = wall_def:calculate(wall_card, { joker_main = true })
    assert_eq(wm_normal.chips, 75, "wall normal hand grants 3*25=75 chips")
    G.GAME.current_round.hands_left = 0
    local wm_bp = wall_def:calculate(wall_card, { joker_main = true, blueprint = true })
    assert_eq(wm_bp.chips, 135, "blueprint wall preview includes shield without consuming")
    assert_true(not st.wall_guard_used, "blueprint wall does not consume shield")
    local wm_final = wall_def:calculate(wall_card, { joker_main = true })
    assert_eq(wm_final.chips, 135, "wall final hand grants 3*25+60=135 chips directly from res.chips")
    assert_true(st.wall_guard_used, "final-hand shield consumed")
    assert_eq(#wall_def:loc_vars({}, wall_card).vars, 4, "wall loc_vars has 4 vars")

    -- Rift pays out stored mult on joker_main.
    local rm = rift_def:calculate(rift_card, { joker_main = true })
    assert_eq(rm.mult, 6, "rift pays out stored mult")
    assert_eq(rift_card.ability.extra.stored_mult, 0, "rift resets stored mult")

    -- Rift end_of_round clears stale stored_mult if discarded without joker_main.
    rift_def:calculate(rift_card, { pre_discard = true })
    assert_eq(st.rift_bonus_mult, 6, "rift re-charged before round end")
    rift_def:calculate(rift_card, { end_of_round = true })
    assert_eq(st.rift_bonus_mult, 0, "rift_bonus_mult cleared on end_of_round")
    assert_eq(rift_card.ability.extra.stored_mult, 0, "stored_mult cleared on end_of_round")

    -- Tree multiplies XMult by all 5 distinct reactions and shows X3 in popup.
    local distinct = SRM.engine.distinct_reaction_count(st)
    assert_eq(distinct, 5, "all 5 distinct reactions active this round")
    local tm = tree_def:calculate(tree_card, { joker_main = true })
    assert_near(tm.xmult, 3.0, 1e-6, "tree grants 1 + 0.4*5 = 3.0x mult")
    assert_true(string.find(tm.message, "X3", 1, true) ~= nil, "tree popup shows X3")
    assert_eq(#tree_def:loc_vars({}, tree_card).vars, 3, "tree loc_vars has 3 vars")
end)

run_test("B3: Deck apply hooks, idempotent Frostfire, and Challenge metadata", function()
    queued_events = {}
    added_cards = {}
    G.jokers.cards = {}

    local astrolabe = registered.backs.b_srm_sr_astrolabe
    assert_eq(astrolabe.config.discards, 1, "astrolabe +1 discard")
    assert_eq(astrolabe.config.dollars, 2, "astrolabe +$2")
    astrolabe:apply({})
    assert_eq(#queued_events, 1, "astrolabe queues 1 event")
    assert_true(queued_events[1].func(), "queued event executes cleanly")
    assert_eq(#added_cards, 1, "astrolabe spawns 1 starting joker")
    assert_eq(added_cards[1].key, "j_srm_sr_vine", "astrolabe spawns sr_vine")

    local frostfire = registered.backs.b_srm_sr_frostfire
    assert_eq(frostfire.config.hands, 1, "frostfire +1 hand")
    assert_eq(frostfire.config.dollars, 6, "frostfire +$6")
    G.GAME.selected_back = { effect = { center = { key = "b_srm_sr_frostfire" } } }
    SMODS.current_mod.reset_game_globals(true)
    assert_eq(SRM.get_state().frost_stacks, 1, "reset_game_globals primes frost for frostfire")
    assert_eq(SRM.get_state().flame_streak, 1, "reset_game_globals primes flame for frostfire")
    frostfire:apply({})
    assert_eq(SRM.get_state().frost_stacks, 1, "frostfire.apply is idempotent (still 1 frost)")
    assert_eq(SRM.get_state().flame_streak, 1, "frostfire.apply is idempotent (still 1 flame)")

    -- Switching to another deck must NOT inherit sticky frostfire priming.
    G.GAME.selected_back = { effect = { center = { key = "b_srm_sr_astrolabe" } } }
    SMODS.current_mod.reset_game_globals(true)
    assert_eq(SRM.get_state().frost_stacks, 0, "astrolabe run starts with 0 frost stacks")
    assert_eq(SRM.get_state().flame_streak, 0, "astrolabe run starts with 0 flame streak")

    local ct = registered.challenges.c_srm_sr_chain_trial
    assert_eq(#ct.jokers, 2, "chain_trial starts with 2 jokers")
    assert_true(ct.jokers[1].eternal and ct.jokers[2].eternal, "chain_trial jokers eternal")
    local gb = registered.challenges.c_srm_sr_glass_bridge
    assert_eq(#gb.jokers, 2, "glass_bridge starts with 2 jokers")
end)

run_test("B4: Save/Continue persistence via G.GAME.srm_state", function()
    G.GAME.selected_back = nil
    SMODS.current_mod.reset_game_globals(true)
    local st = SRM.get_state()
    engine.trigger_flame(st, 3, 2)
    engine.trigger_frost(st, 2)
    assert_eq(st.flame_streak, 3, "streak stored in G.GAME.srm_state")
    assert_eq(st.frost_stacks, 2, "frost stacks stored in G.GAME.srm_state")

    -- Simulate process reload where module-local fallback state is wiped but G.GAME persists.
    SRM.reset_fallback_state()
    local reloaded = SRM.get_state()
    assert_eq(reloaded.flame_streak, 3, "flame_streak persisted across Save/Continue")
    assert_eq(reloaded.frost_stacks, 2, "frost_stacks persisted across Save/Continue")
    assert_eq(engine.distinct_reaction_count(reloaded), 1, "round_reactions persisted across Save/Continue")
end)

run_test("B5: extra_tabs render cleanly and URL allowlist enforces all 6 links", function()
    opened_urls = {}
    local tabs = SMODS.current_mod.extra_tabs()
    assert_eq(#tabs, 2, "2 extra tabs returned")

    local guide_ui = tabs[1].tab_definition_function()
    assert_eq(guide_ui.n, G.UIT.ROOT, "guide tab root node valid")

    local about_ui = tabs[2].tab_definition_function()
    assert_eq(about_ui.n, G.UIT.ROOT, "about tab root node valid")

    local buttons = {}
    collect_buttons(about_ui, buttons)
    assert_eq(#buttons, 6, "about tab renders 6 link buttons")

    local expected_urls = {
        ["https://demo.sr.hoshivel.com/?utm_source=sr_balatro&utm_medium=mod_about"] = false,
        ["https://sr.hoshivel.com/?utm_source=sr_balatro&utm_medium=mod_about"] = false,
        ["https://github.com/Hoshivel/sr-mc"] = false,
        ["https://github.com/Hoshivel/sr-mini"] = false,
        ["https://github.com/Hoshivel/sr-wallpaper"] = false,
        ["https://github.com/Hoshivel/sr-balatro/issues"] = false,
    }

    for _, btn in ipairs(buttons) do
        assert_true(btn.config.focus_args and btn.config.focus_args.snap_to == true,
            "link button sets focus_args.snap_to = true")
        local ok = G.FUNCS.srm_open_url(btn)
        assert_true(ok, "allowlisted button opens URL")
    end

    assert_eq(#opened_urls, 6, "6 URLs opened")
    for _, url in ipairs(opened_urls) do
        assert_true(expected_urls[url] ~= nil, "unexpected URL opened: " .. tostring(url))
        expected_urls[url] = true
    end
    for url, seen in pairs(expected_urls) do
        assert_true(seen, "missing expected URL: " .. url)
    end

    -- Verify untrusted and non-HTTPS URLs are rejected
    assert_true(not G.FUNCS.srm_open_url({ config = { ref_table = { url = "https://evil.example/" } } }),
        "reject unknown https URL")
    assert_true(not G.FUNCS.srm_open_url({ config = { ref_table = { url = "http://sr.hoshivel.com/" } } }),
        "reject non-https URL")
    assert_true(not G.FUNCS.srm_open_url({ config = { ref_table = { url = "javascript:alert(1)" } } }),
        "reject javascript URI")
    assert_eq(#opened_urls, 6, "no untrusted URL reached openURL")
end)

-- =========================================================================
-- Section C: 4-locale exact recursive key, array length & placeholder parity
-- =========================================================================
local function extract_placeholders(str)
    local list = {}
    for num in string.gmatch(str, "#(%d+)#") do
        list[#list + 1] = tonumber(num)
    end
    table.sort(list)
    local parts = {}
    for _, n in ipairs(list) do
        parts[#parts + 1] = "#" .. tostring(n) .. "#"
    end
    return table.concat(parts, ",")
end

local function is_array(tbl)
    local count = 0
    for k, _ in pairs(tbl) do
        if type(k) ~= "number" or k < 1 or math.floor(k) ~= k then
            return false
        end
        count = count + 1
    end
    return count == #tbl
end

local function compare_locale_nodes(base, target, path, locale_name)
    assert_eq(type(target), type(base), locale_name .. " type mismatch at " .. path)
    if type(base) == "table" then
        if is_array(base) then
            assert_true(is_array(target), locale_name .. " expected array at " .. path)
            assert_eq(#target, #base, locale_name .. " array length mismatch at " .. path)
            local base_joined = table.concat(base, "\n")
            local target_joined = table.concat(target, "\n")
            assert_eq(extract_placeholders(target_joined), extract_placeholders(base_joined),
                locale_name .. " placeholder mismatch in array at " .. path)
        else
            for k, v in pairs(base) do
                assert_true(target[k] ~= nil, locale_name .. " missing key " .. path .. "." .. tostring(k))
                compare_locale_nodes(v, target[k], path .. "." .. tostring(k), locale_name)
            end
            for k, _ in pairs(target) do
                assert_true(base[k] ~= nil, locale_name .. " extra key " .. path .. "." .. tostring(k))
            end
        end
    elseif type(base) == "string" then
        assert_true(#target > 0, locale_name .. " empty string at " .. path)
        assert_eq(extract_placeholders(target), extract_placeholders(base),
            locale_name .. " placeholder mismatch at " .. path)
    end
end

run_test("C1: 4-locale exact recursive key, array length, placeholder & naming parity", function()
    local locales = {
        { name = "en-us", tbl = load_lua_file("localization/en-us.lua"), tree = "Shattered Realms Tree" },
        { name = "zh_CN", tbl = load_lua_file("localization/zh_CN.lua"), tree = "碎界树" },
        { name = "zh_TW", tbl = load_lua_file("localization/zh_TW.lua"), tree = "碎界樹" },
        { name = "ja",    tbl = load_lua_file("localization/ja.lua"),    tree = "碎界樹" },
    }
    local base = locales[1].tbl
    for i = 2, #locales do
        compare_locale_nodes(base, locales[i].tbl, "root", locales[i].name)
    end
    for _, loc in ipairs(locales) do
        local tree_name = loc.tbl.descriptions.Joker.j_srm_sr_tree.name
        assert_true(string.find(tree_name, loc.tree, 1, true) ~= nil,
            loc.name .. " sr_tree name must contain fixed term '" .. loc.tree .. "', got: " .. tree_name)
    end
end)

print(string.format("SUMMARY: %d assertions passed, %d failed", passed, failed))
if failed > 0 then
    os.exit(1)
end
