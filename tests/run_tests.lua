-- Exhaustive dual-runtime test suite for sr-balatro v1.0.0 (LuaJIT and Lua 5.1 compatible).
-- Includes full regression tests for all 14 v1.0.0 audit findings.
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

run_test("A1: chain_engine v1.0.0 metadata, heroes, elements & reactions", function()
    assert_eq(#engine.ELEMENTS, 5, "5 elements defined")
    assert_eq(#engine.HEROES, 5, "5 SR heroes defined")
    assert_eq(#engine.REACTIONS, 8, "8 reactions defined")
    assert_true(engine.is_flame_suit("Hearts"), "Hearts is flame suit")
    assert_true(engine.is_frost_suit("Clubs"), "Clubs is frost suit")
    assert_true(engine.is_low_rank(2) and engine.is_low_rank(5), "2-5 are low ranks")
    assert_true(not engine.is_low_rank(6), "6 is not low rank")
end)

run_test("A2: mark lifecycle, Catalyst Nexus free echo, Crucible amplification", function()
    local st = engine.new_state()
    assert_eq(engine.apply_mark(st, "vine", 1), 1, "apply 1 vine mark")
    assert_eq(st.active_element, "vine", "active_element tracks latest mark")

    local ok1, echoed1 = engine.consume_mark(st, "vine")
    assert_true(ok1 and not echoed1, "normal consume spends mark without echo")
    assert_eq(st.marks.vine, 0, "vine is now 0")

    st.vouchers.catalyst_nexus = true
    engine.apply_mark(st, "vine", 1)
    local ok2, echoed2 = engine.consume_mark(st, "vine")
    assert_true(ok2 and echoed2, "first consume with Catalyst Nexus echoes free")
    assert_eq(st.marks.vine, 1, "vine mark retained after echo")
    local ok3, echoed3 = engine.consume_mark(st, "vine")
    assert_true(ok3 and not echoed3, "second consume spends mark normally")
    assert_eq(st.marks.vine, 0, "vine mark spent on second consume")

    st.vouchers.elemental_crucible = true
    assert_near(engine.get_vine_xmult(st), 1.75, 1e-6, "crucible lifts base vine xmult to 1.75")
    assert_near(engine.get_frost_shatter_xmult(st), 1.75, 1e-6, "crucible lifts frost shatter xmult to 1.75")
    assert_near(engine.get_steam_vent_xmult(st), 2.0, 1e-6, "crucible lifts steam vent xmult to 2.0")
end)

run_test("A3: Frost Shatter XMult burst, Steam Vent, Briar Growth & Eclipse Convergence", function()
    local st = engine.new_state()
    engine.trigger_frost(st, 1)
    engine.trigger_frost(st, 1)
    local shatter = engine.trigger_frost(st, 1)
    assert_eq(shatter.reaction, "frost_shatter", "3 stacks trigger frost_shatter")
    assert_eq(shatter.chips, 120, "shatter chips=120")
    assert_eq(shatter.mult, 12, "shatter mult=12")
    assert_near(shatter.xmult, 1.5, 1e-6, "shatter xmult=1.5")
    assert_eq(st.marks.frost, 0, "no phantom frost mark after exact shatter")

    local steam = engine.trigger_steam_vent(st, false)
    assert_eq(steam.reaction, "steam_vent", "steam_vent triggered")
    assert_eq(steam.chips, 80, "steam chips=80")
    assert_eq(steam.mult, 15, "steam mult=15")
    assert_near(steam.xmult, 1.75, 1e-6, "steam xmult=1.75")

    local briar = engine.trigger_briar_growth(st, 2)
    assert_eq(briar.reaction, "briar_growth", "briar_growth triggered")
    assert_true(briar.guarded, "2+ low cards trigger discard heal once")
    local briar2 = engine.trigger_briar_growth(st, 3)
    assert_true(not briar2.guarded, "discard heal does not fire twice same round")

    engine.apply_mark(st, "flame", 1)
    engine.apply_mark(st, "wall", 1)
    local ecl = engine.trigger_eclipse(st)
    assert_eq(ecl.reaction, "eclipse_convergence", "eclipse triggers on 3 distinct marks")
    assert_near(ecl.xmult, 2.5, 1e-6, "3 distinct marks grant X2.5")

    assert_eq(engine.distinct_reaction_count(st), 4, "4 distinct round reactions")
    assert_eq(engine.distinct_run_reaction_count(st), 4, "4 distinct run reactions")

    engine.reset_round(st)
    assert_eq(engine.distinct_reaction_count(st), 0, "round reactions cleared")
    assert_eq(engine.distinct_run_reaction_count(st), 4, "run reactions preserved across rounds")
end)

run_test("A4: Starlight Conduit element matcher & Pair Simulator coverage", function()
    assert_true(engine.card_matches_element("flame", "Hearts", 10, false, false), "flame matches Hearts")
    assert_true(engine.card_matches_element("frost", "Clubs", 7, false, false), "frost matches Clubs")
    assert_true(engine.card_matches_element("wall", "Spades", 4, true, false), "wall matches Stone/Steel")
    assert_true(engine.card_matches_element("vine", "Hearts", 3, false, false), "vine matches low rank 3")
    assert_true(engine.card_matches_element("rift", "Diamonds", 9, false, true), "rift matches final card")

    for _, a in ipairs(engine.ELEMENTS) do
        for _, b in ipairs(engine.ELEMENTS) do
            local sim = engine.simulate_pair(a.id, b.id)
            assert_true(sim ~= nil and sim.formula_key ~= nil, "simulate_pair defined for " .. a.id .. "+" .. b.id)
        end
    end
end)

-- =========================================================================
-- Section B: Steamodded v1.0.0~BETA mock harness executing main.lua
-- =========================================================================
local en_loc = load_lua_file("localization/en-us.lua")
local opened_urls = {}
local queued_events = {}
local added_cards = {}
local destroyed_via_smods = {}
local unhighlight_calls = 0
local recalc_debuff_calls = 0

local registered = {
    atlases = {},
    jokers = {},
    backs = {},
    consumable_types = {},
    undiscovered = {},
    consumables = {},
    vouchers = {},
    blinds = {},
    challenges = {},
}

local function make_card_obj(suit, rank_id, enhancement)
    local eff = nil
    local center_key = nil
    if enhancement == "m_stone" then
        eff = "Stone Card"
        center_key = "m_stone"
    elseif enhancement == "m_steel" then
        eff = "Steel Card"
        center_key = "m_steel"
    end
    return {
        base = { suit = suit, id = rank_id or 10 },
        ability = { effect = eff },
        config = { center = { key = center_key } },
        debuff = false,
        REMOVED = false,
        is_suit = function(self, s) return self.base.suit == s end,
        get_id = function(self) return self.base.id end,
        is_face = function(self) return self.base.id >= 11 and self.base.id <= 13 end,
        change_suit = function(self, s) self.base.suit = s end,
        set_ability = function(self, center)
            self.config.center = center
            self.ability.effect = (center.key == "m_stone") and "Stone Card" or "Steel Card"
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
        area = G and G.jokers or nil,
        ability = { extra = extra_copy, name = full_key },
        config = { center = { key = full_key } },
        is_face = function() return true end, -- simulates Pareidolia making Jokers report is_face() == true
    }
end

local function make_consumable_instance(def, full_key)
    local extra_copy = {}
    if def.config and type(def.config.extra) == "table" then
        for k, v in pairs(def.config.extra) do
            extra_copy[k] = v
        end
    end
    return {
        key = full_key,
        ability = {
            max_highlighted = def.config and def.config.max_highlighted,
            extra = extra_copy,
            name = full_key,
        },
        config = { center = { key = full_key } },
    }
end

local function flush_events()
    local ran = 0
    while #queued_events > 0 do
        local ev = table.remove(queued_events, 1)
        local ret = ev.func()
        assert_true(ret == true, "every G.E_MANAGER event func MUST return true")
        ran = ran + 1
    end
    return ran
end

local function collect_buttons(node, btn_name, out)
    if type(node) ~= "table" then return end
    if node.config and node.config.button == btn_name then
        out[#out + 1] = node
    end
    if type(node.nodes) == "table" then
        for _, child in ipairs(node.nodes) do
            collect_buttons(child, btn_name, out)
        end
    end
end

local function find_node_by_id(node, target_id)
    if type(node) ~= "table" then return nil end
    if node.config and node.config.id == target_id then
        return node
    end
    if type(node.nodes) == "table" then
        for _, child in ipairs(node.nodes) do
            local hit = find_node_by_id(child, target_id)
            if hit then return hit end
        end
    end
    return nil
end

-- Game classes are callable tables, not functions.
Event = setmetatable({}, { __call = function(_, spec) return spec end })
HEX = function(hex_str)
    assert_true(type(hex_str) == "string" and #hex_str == 6, "valid hex colour: " .. tostring(hex_str))
    return { 0.5, 0.5, 0.5, 1 }
end
localize = function(key)
    local dict = en_loc.misc and en_loc.misc.dictionary
    if dict and dict[key] then return dict[key] end
    return "ERROR"
end
ease_dollars = function(n) G.GAME.dollars = (G.GAME.dollars or 0) + n end
ease_discard = function(n) G.GAME.current_round.discards_left = (G.GAME.current_round.discards_left or 0) + n end
ease_hands_played = function(n) G.GAME.current_round.hands_left = (G.GAME.current_round.hands_left or 0) + n end

love = {
    system = {
        openURL = function(url) opened_urls[#opened_urls + 1] = url end,
    },
}

G = {
    play = { tag = "play" },
    hand = {
        tag = "hand",
        cards = {},
        highlighted = {},
        unhighlight_all = function(self)
            unhighlight_calls = unhighlight_calls + 1
            self.highlighted = {}
        end,
    },
    playing_cards = {},
    P_CENTERS = {
        m_stone = { key = "m_stone" },
        m_steel = { key = "m_steel" },
    },
    C = {
        BLACK = { 0, 0, 0, 1 }, GOLD = { 1, 0.8, 0.2, 1 }, ORANGE = { 0.9, 0.5, 0.1, 1 },
        BLUE = { 0.2, 0.5, 0.9, 1 }, GREY = { 0.6, 0.6, 0.6, 1 }, MULT = { 0.9, 0.3, 0.2, 1 },
        CHIPS = { 0.2, 0.7, 0.95, 1 }, GREEN = { 0.2, 0.8, 0.4, 1 }, PURPLE = { 0.6, 0.3, 0.9, 1 },
        UI = { TEXT_LIGHT = { 1, 1, 1, 1 } },
    },
    UIT = { ROOT = "ROOT", C = "C", R = "R", T = "T" },
    FUNCS = {},
    GAME = {
        dollars = 4,
        consumeable_buffer = 0,
        used_vouchers = {},
        round_resets = { ante = 1 },
        blind = { in_blind = true, disabled = false },
        current_round = { discards_left = 3, hands_left = 2 },
    },
    E_MANAGER = {
        add_event = function(self, ev) queued_events[#queued_events + 1] = ev end,
    },
    jokers = {
        config = { card_limit = 5 },
        cards = {},
        emplace = function(self, card) self.cards[#self.cards + 1] = card end,
    },
    consumeables = {
        config = { card_limit = 2 },
        cards = {},
        emplace = function(self, card) self.cards[#self.cards + 1] = card end,
    },
}

SMODS = {
    current_mod = { id = "sr_balatro", prefix = "srm" },
    load_file = function(path) return loadfile(path) end,
    Atlas = function(def) registered.atlases[def.key] = def; return def end,
    Joker = function(def) registered.jokers["j_srm_" .. def.key] = def; return def end,
    Back = function(def) registered.backs["b_srm_" .. def.key] = def; return def end,
    ConsumableType = function(def) registered.consumable_types[def.key] = def; return def end,
    UndiscoveredSprite = setmetatable({}, { __call = function(_, def) registered.undiscovered[def.key] = def; return def end }),
    Consumable = function(def) registered.consumables["c_srm_" .. def.key] = def; return def end,
    Voucher = function(def) registered.vouchers["v_srm_" .. def.key] = def; return def end,
    Blind = function(def) registered.blinds["bl_srm_" .. def.key] = def; return def end,
    Challenge = function(def) registered.challenges["c_srm_" .. def.key] = def; return def end,
    add_card = function(spec)
        added_cards[#added_cards + 1] = spec
        if spec.area and spec.area.cards then
            spec.area.cards[#spec.area.cards + 1] = spec
        end
        return spec
    end,
    destroy_cards = function(cards)
        destroyed_via_smods[#destroyed_via_smods + 1] = #cards
        SMODS.current_mod:calculate({ remove_playing_cards = true, removed = cards })
    end,
    recalc_debuff = function(card)
        recalc_debuff_calls = recalc_debuff_calls + 1
        local pf = registered.blinds.bl_srm_sr_permafrost_sovereign
        if pf then
            card.debuff = pf:recalc_debuff(card, true)
        end
    end,
}

local SRM = load_lua_file("main.lua")

run_test("B1: main.lua registers all 6 atlases, 15 jokers, 5 decks, 6 consumables, 4 vouchers, 3 blinds, 5 challenges", function()
    assert_eq(count_keys(registered.atlases), 6, "6 atlases registered")
    assert_eq(registered.atlases.sr_blinds.atlas_table, "ANIMATION_ATLAS", "sr_blinds uses ANIMATION_ATLAS")
    assert_eq(registered.atlases.sr_blinds.frames, 21, "sr_blinds has 21 frames")
    assert_eq(count_keys(registered.jokers), 15, "15 jokers registered")
    assert_eq(count_keys(registered.backs), 5, "5 decks registered")
    assert_true(registered.consumable_types.srm_Astral ~= nil, "srm_Astral consumable type exists")
    assert_true(registered.undiscovered.srm_Astral ~= nil, "srm_Astral UndiscoveredSprite exists")
    assert_eq(count_keys(registered.consumables), 6, "6 Astral consumables registered")
    assert_eq(count_keys(registered.vouchers), 4, "4 vouchers registered")
    assert_eq(count_keys(registered.blinds), 3, "3 boss blinds registered")
    assert_eq(count_keys(registered.challenges), 5, "5 challenges registered")

    for k, def in pairs(registered.jokers) do
        assert_eq(type(def.eternal_compat), "boolean", k .. " sets eternal_compat boolean")
        assert_eq(type(def.perishable_compat), "boolean", k .. " sets perishable_compat boolean")
    end
end)

run_test("B2: All 15 Jokers calculate, loc_vars, Blueprint card attribution, remove_default_message & audit fixes", function()
    G.GAME.selected_back = nil
    G.GAME.used_vouchers = {}
    G.GAME.consumeable_buffer = 0
    G.GAME.current_round.discards_left = 3
    G.GAME.current_round.hands_left = 1
    SMODS.current_mod.reset_game_globals(true)
    local st = SRM.get_state()

    local h_ace = make_card_obj("Hearts", 14)
    local s_king = make_card_obj("Spades", 13)
    local c_low2 = make_card_obj("Clubs", 2)
    local d_low3 = make_card_obj("Diamonds", 3)
    local stone_card = make_card_obj("Spades", 10, "m_stone")
    local bp_card = { key = "j_blueprint" }

    -- 1. Hakuto (Frost Mirror + remove_default_message + Blueprint card attribution)
    local hakuto_def = registered.jokers.j_srm_sr_hakuto
    local hakuto = make_joker_instance(hakuto_def, "j_srm_sr_hakuto")
    hakuto_def:calculate(hakuto, { individual = true, cardarea = G.play, other_card = s_king })
    local h_bp = hakuto_def:calculate(hakuto, { individual = true, cardarea = G.play, other_card = s_king, blueprint = true, blueprint_card = bp_card })
    assert_eq(h_bp.card, bp_card, "Blueprint Hakuto attributes effect to context.blueprint_card")
    assert_eq(st.frost_stacks, 1, "blueprint Hakuto does not mutate frost_stacks")
    hakuto_def:calculate(hakuto, { individual = true, cardarea = G.play, other_card = c_low2 })
    local h_shatter = hakuto_def:calculate(hakuto, { individual = true, cardarea = G.play, other_card = c_low2 })
    assert_eq(h_shatter.chips, 120, "Hakuto 3-stack shatter chips=120")
    assert_near(h_shatter.xmult, 1.5, 1e-6, "Hakuto 3-stack shatter xmult=1.5")
    assert_true(h_shatter.remove_default_message == true, "Hakuto custom XMult shatter suppresses duplicate default popup")

    -- 2. Sekien (Phoenix Flame + CRITICAL Finding #1: Phoenix Rebirth strict end_of_round + game_over + main_eval guard!)
    local sekien_def = registered.jokers.j_srm_sr_sekien
    local sekien = make_joker_instance(sekien_def, "j_srm_sr_sekien")
    sekien_def:calculate(sekien, { individual = true, cardarea = G.play, other_card = h_ace })
    assert_eq(sekien.ability.extra.mult, 2, "Sekien gains +2 mult on Heart")
    engine.apply_mark(st, "vine", 1)
    local s_main = sekien_def:calculate(sekien, { joker_main = true })
    assert_near(s_main.xmult, 1.5, 1e-6, "Sekien detonates Vine for X1.5")
    assert_true(s_main.remove_default_message == true, "Sekien Vine Burn sets remove_default_message")

    -- Regression for Finding #1: non-main_eval / repetition / individual game_over contexts MUST NOT consume Phoenix Rebirth!
    assert_eq(sekien_def:calculate(sekien, { end_of_round = true, game_over = true, repetition = true }), nil,
        "Sekien ignores repetition=true game_over")
    assert_eq(sekien_def:calculate(sekien, { end_of_round = true, game_over = true, individual = true }), nil,
        "Sekien ignores individual=true game_over")
    assert_eq(sekien_def:calculate(sekien, { game_over = true }), nil,
        "Sekien ignores bare game_over without end_of_round+main_eval")
    assert_true(not sekien.ability.extra.rebirth_used and not st.phoenix_rebirth_used,
        "Phoenix Rebirth unconsumed after non-main_eval game_over calls")

    local rebirth = sekien_def:calculate(sekien, { end_of_round = true, game_over = true, main_eval = true })
    assert_true(rebirth and rebirth.saved == true, "Sekien Phoenix Rebirth saves on end_of_round + game_over + main_eval")
    local rebirth2 = sekien_def:calculate(sekien, { end_of_round = true, game_over = true, main_eval = true })
    assert_eq(rebirth2, nil, "Sekien Phoenix Rebirth cannot trigger twice")

    -- 3. Shadow
    local shadow_def = registered.jokers.j_srm_sr_shadow
    local shadow = make_joker_instance(shadow_def, "j_srm_sr_shadow")
    G.jokers.cards = { shadow, hakuto }
    shadow_def:calculate(shadow, { before = true, full_hand = { h_ace }, scoring_hand = { h_ace }, scoring_name = "High Card" })
    assert_true(st.marks.rift >= 1 and st.marks.frost >= 1, "Shadow applies rift & copies rightmost frost")
    local sh_main = shadow_def:calculate(shadow, { joker_main = true, full_hand = { h_ace }, scoring_hand = { h_ace }, scoring_name = "High Card" })
    assert_near(sh_main.xmult, 1.5, 1e-6, "Shadow X1.5 mult echoing rightmost frost")
    assert_true(sh_main.remove_default_message == true, "Shadow sets remove_default_message")

    -- 4. Aoiro (+ Finding #8 debuff guard!)
    local aoiro_def = registered.jokers.j_srm_sr_aoiro
    local aoiro = make_joker_instance(aoiro_def, "j_srm_sr_aoiro")
    G.GAME.current_round.discards_left = 1
    local debuffed_low = make_card_obj("Clubs", 2)
    debuffed_low.debuff = true
    aoiro_def:calculate(aoiro, { before = true, scoring_hand = { debuffed_low, debuffed_low } })
    assert_eq(aoiro.ability.extra.chips, 0, "Aoiro ignores debuffed low-rank cards")
    assert_eq(G.GAME.current_round.discards_left, 1, "Aoiro does not heal discard from debuffed cards")
    aoiro_def:calculate(aoiro, { before = true, scoring_hand = { c_low2, d_low3 } })
    assert_eq(aoiro.ability.extra.chips, 16, "Aoiro +16 chips from 2 non-debuffed low ranks")
    assert_eq(G.GAME.current_round.discards_left, 2, "Aoiro heals +1 discard")

    -- 5. Kaijin
    local kaijin_def = registered.jokers.j_srm_sr_kaijin
    local kaijin = make_joker_instance(kaijin_def, "j_srm_sr_kaijin")
    kaijin_def:calculate(kaijin, { pre_discard = true, full_hand = { h_ace, s_king } })
    assert_near(kaijin.ability.extra.xmult, 1.1, 1e-6, "Kaijin scales XMult on 2+ suit discard")
    local k_main = kaijin_def:calculate(kaijin, { joker_main = true })
    assert_eq(k_main.mult, 6, "Kaijin pays stored mult")

    -- 6. Glacial Bridge (+ Finding #11 frost_stacks cap at 3!)
    local gb_def = registered.jokers.j_srm_sr_glacial_bridge
    local gb = make_joker_instance(gb_def, "j_srm_sr_glacial_bridge")
    st.frost_stacks = 3
    local marks_before = st.marks.frost
    gb_def:calculate(gb, { before = true, scoring_name = "Flush" })
    assert_eq(st.frost_stacks, 3, "Glacial Bridge caps frost_stacks at 3")
    assert_eq(st.marks.frost, marks_before + 1, "Glacial Bridge still adds a round frost mark at cap")

    -- 7. Wildfire Engine (+ Finding #8 debuff guard!)
    local we_def = registered.jokers.j_srm_sr_wildfire_engine
    local we = make_joker_instance(we_def, "j_srm_sr_wildfire_engine")
    local debuffed_heart = make_card_obj("Hearts", 10)
    debuffed_heart.debuff = true
    local streak_before = st.flame_streak
    we_def:calculate(we, { before = true, scoring_hand = { debuffed_heart, debuffed_heart, debuffed_heart } })
    assert_eq(st.flame_streak, streak_before, "Wildfire Engine ignores debuffed red cards")
    we_def:calculate(we, { before = true, scoring_hand = { h_ace, d_low3, h_ace } })
    assert_eq(st.flame_streak, streak_before + 1, "Wildfire Engine ignites on 3+ non-debuffed red cards")

    -- 8. Steam Vent (+ Finding #8 debuff guard + Finding #11 toned-down suit fallback vs full mark collision!)
    local sv_def = registered.jokers.j_srm_sr_steam_vent
    local sv = make_joker_instance(sv_def, "j_srm_sr_steam_vent")
    st.marks.flame = 0
    st.marks.frost = 0
    assert_eq(sv_def:calculate(sv, { joker_main = true, scoring_hand = { debuffed_heart, s_king } }), nil,
        "Steam Vent ignores debuffed red card in suit fallback")
    local sv_mist = sv_def:calculate(sv, { joker_main = true, scoring_hand = { h_ace, s_king } })
    assert_eq(sv_mist.chips, 40, "Steam Vent suit-only fallback gives +40 Chips")
    assert_eq(sv_mist.mult, 8, "Steam Vent suit-only fallback gives +8 Mult")
    assert_eq(sv_mist.xmult, nil, "Steam Vent suit-only fallback does NOT grant X1.75")
    engine.apply_mark(st, "flame", 1)
    engine.apply_mark(st, "frost", 1)
    local sv_full = sv_def:calculate(sv, { joker_main = true, scoring_hand = { h_ace } })
    assert_eq(sv_full.chips, 80, "Steam Vent Flame+Frost mark collision gives +80 Chips")
    assert_eq(sv_full.mult, 15, "Steam Vent Flame+Frost mark collision gives +15 Mult")
    assert_near(sv_full.xmult, 1.75, 1e-6, "Steam Vent Flame+Frost mark collision gives X1.75")
    assert_true(sv_full.remove_default_message == true, "Steam Vent full burst sets remove_default_message")

    -- 9. Tectonic Wall (+ Finding #8 debuff guard!)
    local tw_def = registered.jokers.j_srm_sr_tectonic_wall
    local tw = make_joker_instance(tw_def, "j_srm_sr_tectonic_wall")
    local debuffed_stone = make_card_obj("Spades", 10, "m_stone")
    debuffed_stone.debuff = true
    assert_eq(tw_def:calculate(tw, { individual = true, cardarea = G.play, other_card = debuffed_stone }), nil,
        "Tectonic Wall ignores debuffed Stone card")
    local tw_stone = tw_def:calculate(tw, { individual = true, cardarea = G.play, other_card = stone_card })
    assert_near(tw_stone.xmult, 1.25, 1e-6, "Tectonic Wall grants X1.25 on non-debuffed Stone card")
    assert_true(tw_stone.remove_default_message == true, "Tectonic Wall High Ground sets remove_default_message")

    -- 10. Rift Chasm (+ Finding #6 deduplicated dispatch regardless of order!)
    local rc_def = registered.jokers.j_srm_sr_rift_chasm
    local rc = make_joker_instance(rc_def, "j_srm_sr_rift_chasm")
    st.destroyed_cards = 0
    -- Case A: sr_rift_chasm runs BEFORE mod.calculate on the same context table
    local ctx_a = { remove_playing_cards = true, removed = { h_ace, s_king } }
    local rc_pop = rc_def:calculate(rc, ctx_a)
    assert_true(rc_pop and string.find(rc_pop.message, "X1.7", 1, true) ~= nil, "Rift Chasm popup reflects fresh X1.7 immediately")
    SMODS.current_mod:calculate(ctx_a)
    assert_eq(st.destroyed_cards, 2, "record_remove_context deduplicates Joker-then-mod dispatch (still 2)")
    -- Case B: mod.calculate runs BEFORE sr_rift_chasm on a new context table
    local ctx_b = { remove_playing_cards = true, removed = { c_low2 } }
    SMODS.current_mod:calculate(ctx_b)
    rc_def:calculate(rc, ctx_b)
    assert_eq(st.destroyed_cards, 3, "record_remove_context deduplicates mod-then-Joker dispatch (3 total)")

    -- 11. Starlight Conduit
    local sc_def = registered.jokers.j_srm_sr_starlight_conduit
    local sc = make_joker_instance(sc_def, "j_srm_sr_starlight_conduit")
    engine.apply_mark(st, "flame", 1)
    assert_eq(sc_def:calculate(sc, { repetition = true, cardarea = G.play, other_card = debuffed_heart, scoring_hand = { debuffed_heart } }), nil,
        "Starlight Conduit skips debuffed card")
    local sc_rep = sc_def:calculate(sc, { repetition = true, cardarea = G.play, other_card = h_ace, scoring_hand = { h_ace } })
    assert_eq(sc_rep.repetitions, 1, "Starlight Conduit retriggers Heart when flame active")

    -- 12. Shattered Realms Tree
    local tr_def = registered.jokers.j_srm_sr_tree
    local tr = make_joker_instance(tr_def, "j_srm_sr_tree")
    local tr_main = tr_def:calculate(tr, { joker_main = true })
    assert_true(tr_main and tr_main.xmult >= 4.0 and tr_main.remove_default_message == true,
        "Legendary Shattered Realms Tree scales & suppresses duplicate popup")

    -- 13. Briar Snare (+ Finding #11 Crucible scaling consistency!)
    local bs_def = registered.jokers.j_srm_sr_briar_snare
    local bs = make_joker_instance(bs_def, "j_srm_sr_briar_snare")
    G.hand.cards = { h_ace, s_king }
    st.vouchers.elemental_crucible = true
    assert_eq(sekien_def:loc_vars({}, sekien).vars[1], 3, "Sekien loc_vars reflects Crucible-scaled mult_gain (3)")
    assert_eq(aoiro_def:loc_vars({}, aoiro).vars[1], 10, "Aoiro loc_vars reflects Crucible-scaled chips_gain (10)")
    local bs_vars = bs_def:loc_vars({}, bs).vars
    assert_eq(bs_vars[2], 63, "Briar Snare loc_vars reflects Crucible-scaled chips (63)")
    assert_eq(bs_vars[3], 10, "Briar Snare loc_vars reflects Crucible-scaled mult (10)")
    local bs_main = bs_def:calculate(bs, { joker_main = true, full_hand = { c_low2, d_low3 } })
    assert_eq(bs_main.chips, 63, "Briar Snare calculate matches Crucible chips (63)")
    assert_eq(bs_main.mult, 16, "Briar Snare calculate matches Crucible mult (10 + 2*3 = 16)")
    st.vouchers.elemental_crucible = false

    -- 14. Eclipse Catalyst
    local ec_def = registered.jokers.j_srm_sr_eclipse_catalyst
    local ec = make_joker_instance(ec_def, "j_srm_sr_eclipse_catalyst")
    engine.apply_mark(st, "flame", 1)
    engine.apply_mark(st, "frost", 1)
    engine.apply_mark(st, "wall", 1)
    local ec_main = ec_def:calculate(ec, { joker_main = true })
    assert_near(ec_main.xmult, 2.5, 1e-6, "Eclipse Catalyst X2.5 on 3+ marks")
    assert_true(ec_main.remove_default_message == true, "Eclipse Catalyst sets remove_default_message")

    -- 15. Astral Forge (+ Finding #9 full-slot silence & consumeable_buffer reservation/release!)
    local af_def = registered.jokers.j_srm_sr_astral_forge
    local af = make_joker_instance(af_def, "j_srm_sr_astral_forge")
    G.consumeables.config.card_limit = 2
    G.consumeables.cards = { {}, {} }
    G.GAME.consumeable_buffer = 0
    queued_events = {}
    assert_eq(af_def:calculate(af, { end_of_round = true, main_eval = true, game_over = false }), nil,
        "Astral Forge returns nil (no phantom popup) when consumable slots full")
    assert_eq(#queued_events, 0, "Astral Forge queues 0 events when full")

    G.consumeables.cards = { {} }
    local af_ok = af_def:calculate(af, { end_of_round = true, main_eval = true, game_over = false })
    assert_true(af_ok ~= nil, "Astral Forge fires when room exists")
    assert_eq(G.GAME.consumeable_buffer, 1, "Astral Forge reserves consumeable_buffer before event runs")
    -- Second call while buffer occupies last slot must NOT spawn a 3rd card!
    assert_eq(af_def:calculate(af, { end_of_round = true, main_eval = true, game_over = false }), nil,
        "Astral Forge respects consumeable_buffer to prevent overspawning")
    flush_events()
    assert_eq(G.GAME.consumeable_buffer, 0, "Astral Forge releases consumeable_buffer after spawn")
    assert_eq(#G.consumeables.cards, 2, "Astral Forge spawned exactly 1 Astral card")
end)

run_test("B3: All 5 Elemental Realm Decks apply, priming & calculate hooks", function()
    -- Starting gifts per deck: { jokers, consumables }.
    local jokers_area, consumeables_area = G.jokers, G.consumeables
    for _, deck in ipairs({
        { "b_srm_sr_astrolabe", 1, 1 },
        { "b_srm_sr_glacial_mirror", 0, 1 },
        { "b_srm_sr_wildfire_forge", 0, 0 },
        { "b_srm_sr_rift_chasm", 1, 1 },
        { "b_srm_sr_tree_deck", 0, 1 },
    }) do
        local key = deck[1]
        local back = registered.backs[key]
        assert_true(back ~= nil, "deck registered: " .. key)
        G.jokers.cards = {}
        G.consumeables.cards = {}
        G.GAME.used_vouchers = {}
        queued_events = {}
        G.GAME.selected_back = { effect = { center = { key = key } } }
        SMODS.current_mod.reset_game_globals(true)
        -- A run applies its deck before the card areas exist; the gifts must wait for them.
        G.jokers, G.consumeables = nil, nil
        back:apply({})
        G.jokers, G.consumeables = jokers_area, consumeables_area
        flush_events()
        assert_eq(#G.jokers.cards, deck[2], key .. " starting jokers")
        assert_eq(#G.consumeables.cards, deck[3], key .. " starting consumables")
    end
    assert_eq(engine.distinct_mark_count(SRM.get_state()), 5, "Tree Deck primes all 5 marks")
    registered.backs.b_srm_sr_tree_deck:calculate({}, { setting_blind = true })
    assert_true(SRM.get_state().marks.flame >= 2, "Tree Deck calculate primes blind mark")
end)

run_test("B4: All 6 Astral Consumables (Finding #5 Storm Call blind gate, REMOVED/unhighlight, Finding #10 pseudorandom unowned)", function()
    G.GAME.selected_back = nil
    G.GAME.used_vouchers = {}
    SMODS.current_mod.reset_game_globals(true)
    local st = SRM.get_state()
    G.GAME.dollars = 4
    G.GAME.current_round.hands_left = 2
    G.GAME.blind.in_blind = true
    G.jokers.cards = {}
    unhighlight_calls = 0

    local c1 = make_card_obj("Hearts", 9)
    local c_removed = make_card_obj("Diamonds", 4)
    c_removed.REMOVED = true

    -- Frost Seal: capture stacks before event, skip REMOVED card, call unhighlight_all!
    local fs_def = registered.consumables.c_srm_sr_frost_seal
    local fs = make_consumable_instance(fs_def, "c_srm_sr_frost_seal")
    G.hand.highlighted = { c1, c_removed }
    assert_true(fs_def:can_use(fs), "Frost Seal usable with 2 cards")
    fs_def:use(fs)
    fs.ability = nil -- simulate consumable card already dissolved before event runs
    flush_events()
    assert_eq(c1.base.suit, "Spades", "Frost Seal converts live card to Spades")
    assert_eq(c_removed.base.suit, "Diamonds", "Frost Seal skips REMOVED card")
    assert_eq(st.frost_stacks, 2, "Frost Seal captured stacks before queue_event")
    assert_true(unhighlight_calls >= 1, "Frost Seal calls G.hand:unhighlight_all()")

    -- Wildfire Scroll
    local ws_def = registered.consumables.c_srm_sr_wildfire_scroll
    local ws = make_consumable_instance(ws_def, "c_srm_sr_wildfire_scroll")
    G.hand.highlighted = { c1 }
    ws_def:use(ws)
    ws.ability = nil
    flush_events()
    assert_eq(c1.base.suit, "Hearts", "Wildfire Scroll converts card to Hearts")
    assert_eq(st.flame_streak, 2, "Wildfire Scroll captured streak_gain before queue_event")

    -- Rift Shift
    local rs_def = registered.consumables.c_srm_sr_rift_shift
    local rs = make_consumable_instance(rs_def, "c_srm_sr_rift_shift")
    G.hand.highlighted = { c1 }
    rs_def:use(rs)
    flush_events()
    assert_eq(st.destroyed_cards, 1, "Rift Shift destroys card")
    assert_eq(G.GAME.dollars, 8, "Rift Shift grants +$4")

    -- Briar Bind
    local c2 = make_card_obj("Clubs", 7)
    local bb_def = registered.consumables.c_srm_sr_briar_bind
    local bb = make_consumable_instance(bb_def, "c_srm_sr_briar_bind")
    G.hand.highlighted = { c2 }
    bb_def:use(bb)
    bb.ability = nil
    flush_events()
    assert_eq(c2.ability.effect, "Stone Card", "Briar Bind enhances card to Stone Card")

    -- Storm Call: Finding #5 in_blind gate & Finding #6 repetition card+message!
    local sc_def = registered.consumables.c_srm_sr_storm_call
    local sc = make_consumable_instance(sc_def, "c_srm_sr_storm_call")
    G.GAME.blind.in_blind = false
    assert_true(not sc_def:can_use(sc), "Storm Call blocked outside Blind (shop safety)")
    G.GAME.blind.in_blind = true
    assert_true(sc_def:can_use(sc), "Storm Call usable inside Blind")
    sc_def:use(sc)
    flush_events()
    local mod_rep = SMODS.current_mod:calculate({ repetition = true, cardarea = G.play, other_card = c2, scoring_hand = { c1, c2 } })
    assert_eq(mod_rep.repetitions, 1, "Storm Call retrigger fires")
    assert_eq(mod_rep.card, c2, "Storm Call repetition sets card = context.other_card")
    assert_true(type(mod_rep.message) == "string" and #mod_rep.message > 0, "Storm Call repetition sets message")

    -- World Tree Seed: Finding #10 pseudorandom_element + unowned filtering!
    local wt_def = registered.consumables.c_srm_sr_world_tree_seed
    local wt = make_consumable_instance(wt_def, "c_srm_sr_world_tree_seed")
    G.jokers.config.card_limit = 15
    G.jokers.cards = {
        { key = "j_srm_sr_hakuto" }, { key = "j_srm_sr_sekien" }, { key = "j_srm_sr_shadow" },
        { key = "j_srm_sr_aoiro" }, { key = "j_srm_sr_kaijin" }, { key = "j_srm_sr_glacial_bridge" },
        { key = "j_srm_sr_wildfire_engine" }, { key = "j_srm_sr_steam_vent" }, { key = "j_srm_sr_tectonic_wall" },
        { key = "j_srm_sr_rift_chasm" }, { key = "j_srm_sr_starlight_conduit" }, { key = "j_srm_sr_briar_snare" },
        { key = "j_srm_sr_eclipse_catalyst" },
    }
    local pseudo_seed_seen = nil
    local pseudo_candidates_len = nil
    pseudoseed = function(tag) pseudo_seed_seen = tag; return 42 end
    pseudorandom_element = function(tbl, seed)
        pseudo_candidates_len = #tbl
        return tbl[1]
    end
    wt_def:use(wt)
    flush_events()
    pseudoseed = nil
    pseudorandom_element = nil
    assert_eq(pseudo_seed_seen, "srm_world_tree_seed", "World Tree Seed uses pseudoseed('srm_world_tree_seed')")
    assert_eq(pseudo_candidates_len, 1, "World Tree Seed filters out all 13 owned SR Jokers")
    assert_eq(G.jokers.cards[#G.jokers.cards].key, "j_srm_sr_astral_forge", "World Tree Seed spawns the unowned SR Joker")
    G.jokers.config.card_limit = 5
end)

run_test("B5: All 4 Elemental Vouchers (Finding #3 srm_astral_rate + Challenge used_vouchers sync + Finding #6 Observatory buffer)", function()
    G.GAME.selected_back = nil
    G.GAME.srm_astral_rate = nil
    G.GAME.srm_Astral_rate = nil
    G.GAME.consumeable_buffer = 0
    G.GAME.used_vouchers = { v_srm_sr_elemental_crucible = true }
    SMODS.current_mod.reset_game_globals(true)
    local st = SRM.get_state()
    assert_true(st.vouchers.elemental_crucible == true,
        "Challenge starting voucher in G.GAME.used_vouchers survives reset_game_globals(true)")

    G.consumeables.config.card_limit = 2
    G.consumeables.cards = {}
    local v1 = registered.vouchers.v_srm_sr_astrolabe_lens
    local v2 = registered.vouchers.v_srm_sr_celestial_observatory
    local v3 = registered.vouchers.v_srm_sr_elemental_crucible
    local v4 = registered.vouchers.v_srm_sr_catalyst_nexus

    assert_eq(v2.requires[1], "v_srm_sr_astrolabe_lens", "Celestial Observatory requires v_srm_sr_astrolabe_lens")
    assert_eq(v4.requires[1], "v_srm_sr_elemental_crucible", "Catalyst Nexus requires v_srm_sr_elemental_crucible")

    v1:redeem({})
    flush_events()
    assert_eq(G.consumeables.config.card_limit, 3, "Astrolabe Lens grants +1 consumable slot")
    assert_near(G.GAME.srm_astral_rate, 3.0, 1e-6, "Astrolabe Lens sets lowercase G.GAME.srm_astral_rate")
    assert_eq(G.GAME.srm_Astral_rate, nil, "Astrolabe Lens never writes wrong-case srm_Astral_rate")

    v2:redeem({})
    queued_events = {}
    SMODS.current_mod:calculate({ setting_blind = true })
    assert_eq(#queued_events, 1, "Celestial Observatory queues Astral card spawn in queue_event")
    assert_eq(G.GAME.consumeable_buffer, 1, "Celestial Observatory reserves consumeable_buffer")
    flush_events()
    assert_eq(G.GAME.consumeable_buffer, 0, "Celestial Observatory releases consumeable_buffer after event")
    assert_eq(#G.consumeables.cards, 1, "Celestial Observatory spawns 1 Astral card")

    v3:redeem({})
    v4:redeem({})
    assert_true(st.vouchers.elemental_crucible and st.vouchers.catalyst_nexus, "Crucible & Catalyst Nexus persisted")
    G.GAME.used_vouchers = {}
end)

run_test("B6: All 3 Boss Blinds (Finding #2 Pareidolia Joker guard + mid-blind Permafrost Flame thaw!)", function()
    G.GAME.selected_back = nil
    G.GAME.used_vouchers = {}
    SMODS.current_mod.reset_game_globals(true)
    local st = SRM.get_state()
    G.GAME.blind.disabled = false

    -- 1. Star Colossus
    local col = registered.blinds.bl_srm_sr_star_colossus
    col:set_blind()
    local m1, c1, mod1 = col:modify_hand({}, {}, "Pair", 10, 40)
    assert_eq(m1, 5, "Colossus halves mult before reaction")
    assert_eq(c1, 20, "Colossus halves chips before reaction")
    assert_true(mod1 == true, "Colossus returns modified=true")
    engine.trigger_flame(st, 1, 2, false)
    local m2, _, mod2 = col:modify_hand({}, {}, "Pair", 10, 40)
    assert_eq(m2, 10, "Colossus full mult after 1 reaction")
    assert_true(mod2 == false, "Colossus returns modified=false after reaction")
    col:disable()
    col:defeat()

    -- 2. Permafrost Sovereign (CRITICAL Finding #2 regression!)
    engine.reset_round(st)
    local pf = registered.blinds.bl_srm_sr_permafrost_sovereign
    pf:set_blind()
    local king = make_card_obj("Spades", 13)
    local five = make_card_obj("Spades", 5)
    local pareidolia_joker = make_joker_instance(registered.jokers.j_srm_sr_hakuto, "j_srm_sr_hakuto")
    pareidolia_joker.area = G.jokers
    G.playing_cards = { king, five }

    assert_true(not pf:recalc_debuff(pareidolia_joker, true),
        "Permafrost Sovereign NEVER debuffs Jokers even when Pareidolia makes is_face() true")
    SMODS.recalc_debuff(king)
    assert_true(king.debuff == true, "King is debuffed before Flame mark")

    -- Igniting Flame mid-blind via Wildfire Scroll MUST trigger refresh_blind_debuffs & thaw King!
    recalc_debuff_calls = 0
    local ws_def = registered.consumables.c_srm_sr_wildfire_scroll
    local ws = make_consumable_instance(ws_def, "c_srm_sr_wildfire_scroll")
    G.hand.highlighted = { five }
    ws_def:use(ws)
    flush_events()
    assert_true(recalc_debuff_calls >= 2, "refresh_blind_debuffs re-evaluated playing_cards mid-blind")
    assert_true(king.debuff == false, "King genuinely thawed mid-blind after Flame mark")

    -- Also verify Permafrost Sovereign calculate hook thaws on context.individual
    king.debuff = true
    recalc_debuff_calls = 0
    pf:calculate(G.GAME.blind, { individual = true })
    assert_true(recalc_debuff_calls >= 2 and king.debuff == false, "Permafrost Blind:calculate thaws Face cards")
    pf:disable()
    pf:defeat()

    -- 3. Eclipse Warden
    engine.reset_round(st)
    local ew = registered.blinds.bl_srm_sr_eclipse_warden
    ew:set_blind()
    local hands_before = st.boss_state.eclipse_hands
    assert_true(not ew:debuff_hand({ king, king, king, king }, {}, "Four of a Kind", true), "debuff_hand check=true pure")
    assert_eq(st.boss_state.eclipse_hands, hands_before, "debuff_hand check=true never mutates")
    local em1, _, emod1 = ew:modify_hand({ king, king, king, king }, {}, "Four of a Kind", 20, 60)
    assert_eq(em1, 15, "Eclipse Warden reduces 4+ card hand mult by 25%")
    assert_true(emod1 == true, "Eclipse Warden returns modified=true")
    engine.apply_mark(st, "rift", 1)
    ew:press_play()
    ew:press_play()
    assert_eq(st.marks.rift, 0, "Eclipse Warden drains 1 mark on 2nd hand")
    ew:disable()
    ew:defeat()
end)

run_test("B7: All 5 Challenges reference valid registered Jokers, consumeables & Vouchers", function()
    for ch_key, ch in pairs(registered.challenges) do
        assert_true(type(ch.consumeables) == "table", ch_key .. " uses Balatro spelling 'consumeables'")
        assert_true(ch.consumables == nil, ch_key .. " does not use misspelled 'consumables'")
        for _, j in ipairs(ch.jokers or {}) do
            assert_true(registered.jokers[j.id] ~= nil, ch_key .. " joker exists: " .. tostring(j.id))
        end
        for _, c in ipairs(ch.consumeables or {}) do
            assert_true(registered.consumables[c.id] ~= nil, ch_key .. " consumeable exists: " .. tostring(c.id))
        end
        for _, v in ipairs(ch.vouchers or {}) do
            assert_true(registered.vouchers[v.id] ~= nil, ch_key .. " voucher exists: " .. tostring(v.id))
        end
    end
end)

run_test("B8: Save/Continue persistence via G.GAME.srm_state", function()
    G.GAME.selected_back = nil
    G.GAME.used_vouchers = {}
    SMODS.current_mod.reset_game_globals(true)
    local st = SRM.get_state()
    engine.trigger_flame(st, 3, 2)
    st.vouchers.elemental_crucible = true
    SRM.reset_fallback_state()
    local reloaded = SRM.get_state()
    assert_eq(reloaded.flame_streak, 3, "flame_streak persisted")
    assert_true(reloaded.vouchers.elemental_crucible, "voucher flags persisted")
    assert_eq(engine.distinct_run_reaction_count(reloaded), 1, "run_reactions persisted")
end)

run_test("B9: extra_tabs UIBox preview refresh (Finding #7), compact 2x4 About grid & 8-link HTTPS Allowlist", function()
    opened_urls = {}
    local tabs = SMODS.current_mod.extra_tabs()
    assert_eq(#tabs, 2, "2 extra tabs returned")

    local matrix_ui = tabs[1].tab_definition_function()
    assert_eq(matrix_ui.n, G.UIT.ROOT, "matrix tab root valid")
    local preview_node = find_node_by_id(matrix_ui, "srm_sim_preview")
    assert_true(preview_node ~= nil, "matrix tab includes id='srm_sim_preview' text node")

    local update_text_called = 0
    local recalc_called = 0
    local mock_uibox = {
        get_UIE_by_ID = function(self, id)
            if id == "srm_sim_preview" then
                return {
                    config = {
                        object = {
                            update_text = function() update_text_called = update_text_called + 1 end,
                        },
                    },
                }
            end
            return nil
        end,
        recalculate = function() recalc_called = recalc_called + 1 end,
    }
    assert_true(G.FUNCS.srm_sim_pick_element({
        UIBox = mock_uibox,
        config = { ref_table = { slot = "a", element = "flame" } },
    }), "pick flame A with UIBox")
    assert_true(G.FUNCS.srm_sim_pick_element({
        UIBox = mock_uibox,
        config = { ref_table = { slot = "b", element = "frost" } },
    }), "pick frost B with UIBox")
    assert_eq(update_text_called, 2, "srm_sim_pick_element calls update_text() on srm_sim_preview")
    assert_eq(recalc_called, 2, "srm_sim_pick_element calls UIBox:recalculate()")
    assert_true(string.find(SRM.modules.ui_about.sim_state.preview, "Steam Vent", 1, true) ~= nil, "simulator previews Steam Vent")

    local about_ui = tabs[2].tab_definition_function()
    assert_eq(about_ui.n, G.UIT.ROOT, "about tab root valid")
    local link_buttons = {}
    collect_buttons(about_ui, "srm_open_url", link_buttons)
    assert_eq(#link_buttons, 8, "8 allowlisted link buttons rendered")
    for _, btn in ipairs(link_buttons) do
        assert_near(btn.config.minw, 3.6, 1e-6, "About 2x4 grid button minw=3.6")
        assert_true(G.FUNCS.srm_open_url(btn), "allowlisted URL opens")
    end
    assert_eq(#opened_urls, 8, "all 8 official URLs opened")
    assert_true(not G.FUNCS.srm_open_url({ config = { ref_table = { url = "https://evil.example/" } } }), "reject unknown https")
    assert_true(not G.FUNCS.srm_open_url({ config = { ref_table = { url = "http://sr.hoshivel.com/" } } }), "reject http")
    assert_true(not G.FUNCS.srm_open_url({ config = { ref_table = { url = "javascript:alert(1)" } } }), "reject javascript URI")
    assert_eq(#opened_urls, 8, "no untrusted URL opened")
end)

-- =========================================================================
-- Section C: Strict 4-Locale Parity, Balatro Tag Linter, Nil-Card loc_vars
-- =========================================================================
-- Finding #4: 'orange' intentionally excluded because Balatro loc_colour uses 'attention' (not 'orange').
local VALID_COLOURS = {
    mult = true, chips = true, money = true, attention = true, inactive = true,
    hearts = true, diamonds = true, spades = true, clubs = true,
    red = true, blue = true, green = true, purple = true, gold = true,
    tarot = true, planet = true, spectral = true, legendary = true,
    white = true, black = true, dark_edition = true, edition = true, filter = true,
    srm_astral = true,
}

local VALID_DIRECTIVES = {
    C = true, X = true, V = true, s = true, E = true, B = true, T = true,
}

local function lint_balatro_tags(str, where)
    local depth = 0
    local i = 1
    local len = #str
    while i <= len do
        local ch = string.sub(str, i, i)
        if ch == "{" then
            local close = string.find(str, "}", i + 1, true)
            assert_true(close ~= nil, "unclosed '{' at " .. where .. ": " .. str)
            local inner = string.sub(str, i + 1, close - 1)
            assert_true(string.find(inner, "{", 1, true) == nil, "nested '{' at " .. where .. ": " .. str)
            assert_true(string.find(inner, "%s") == nil, "whitespace inside Balatro tag '{" .. inner .. "}' at " .. where)
            if inner == "" then
                assert_true(depth > 0, "unexpected closing '{}' with no open tag at " .. where .. ": " .. str)
                depth = depth - 1
            else
                depth = depth + 1
                for part in string.gmatch(inner, "([^,]+)") do
                    local k, v = string.match(part, "^([A-Za-z]+):([A-Za-z0-9_%.]+)$")
                    assert_true(k ~= nil and VALID_DIRECTIVES[k], "invalid Balatro tag directive '" .. part .. "' at " .. where)
                    if k == "C" or k == "X" then
                        assert_true(VALID_COLOURS[v], "invalid Balatro colour '" .. tostring(v) .. "' at " .. where)
                    end
                end
            end
            i = close + 1
        elseif ch == "}" then
            error("ASSERTION FAILED: unmatched '}' at " .. where .. ": " .. str, 2)
        else
            i = i + 1
        end
    end
    assert_eq(depth, 0, "unclosed Balatro style tag (missing '{}') at " .. where .. ": " .. str)
end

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
    return table.concat(parts, ","), list[#list] or 0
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
            local bp = extract_placeholders(base_joined)
            local tp = extract_placeholders(target_joined)
            assert_eq(tp, bp, locale_name .. " placeholder mismatch in array at " .. path)
            for idx, line in ipairs(target) do
                lint_balatro_tags(line, locale_name .. ":" .. path .. "[" .. idx .. "]")
            end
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
        local bp = extract_placeholders(base)
        local tp = extract_placeholders(target)
        assert_eq(tp, bp, locale_name .. " placeholder mismatch at " .. path)
        lint_balatro_tags(target, locale_name .. ":" .. path)
    end
end

local function lint_all_strings(node, path, locale_name, extra_check)
    if type(node) == "table" then
        for k, v in pairs(node) do
            lint_all_strings(v, path .. "." .. tostring(k), locale_name, extra_check)
        end
    elseif type(node) == "string" then
        lint_balatro_tags(node, locale_name .. ":" .. path)
        if extra_check then
            extra_check(node, path)
        end
    end
end

run_test("C1: 4-locale parity, Balatro tag linting, ja wording, registered coverage & nil-card loc_vars (Finding #14)", function()
    local locales = {
        { name = "en-us", tbl = load_lua_file("localization/en-us.lua"), tree = "Shattered Realms Tree" },
        { name = "zh_CN", tbl = load_lua_file("localization/zh_CN.lua"), tree = "碎界树" },
        { name = "zh_TW", tbl = load_lua_file("localization/zh_TW.lua"), tree = "碎界樹" },
        { name = "ja",    tbl = load_lua_file("localization/ja.lua"),    tree = "碎界樹" },
    }
    local base = locales[1].tbl
    lint_all_strings(base, "root", "en-us")
    for i = 2, #locales do
        compare_locale_nodes(base, locales[i].tbl, "root", locales[i].name)
    end

    -- Finding #13: Japanese localization must use ディスカード rather than Chinese 棄牌.
    lint_all_strings(locales[4].tbl, "root", "ja", function(str, where)
        assert_true(string.find(str, "棄牌", 1, true) == nil,
            "ja.lua must use ディスカード instead of 棄牌 at " .. where)
    end)

    -- Verify canonical Shattered Realms Tree naming across all 4 locales.
    for _, loc in ipairs(locales) do
        local tree_name = loc.tbl.descriptions.Joker.j_srm_sr_tree.name
        assert_true(string.find(tree_name, loc.tree, 1, true) ~= nil,
            loc.name .. " j_srm_sr_tree name must contain '" .. loc.tree .. "', got: " .. tree_name)
        local deck_name = loc.tbl.descriptions.Back.b_srm_sr_tree_deck.name
        assert_true(string.find(deck_name, loc.tree, 1, true) ~= nil,
            loc.name .. " b_srm_sr_tree_deck name must contain '" .. loc.tree .. "', got: " .. deck_name)
    end

    -- Finding #14: Verify EVERY registered object exists in localization AND both instance & nil-card loc_vars match max #N#!
    for key, def in pairs(registered.jokers) do
        local entry = base.descriptions.Joker[key]
        assert_true(entry ~= nil, "missing Joker localization: " .. key)
        local _, max_ph = extract_placeholders(table.concat(entry.text, "\n"))
        local inst = make_joker_instance(def, key)
        assert_eq(#def:loc_vars({}, inst).vars, max_ph, key .. " #loc_vars(inst) matches #" .. max_ph .. "#")
        assert_eq(#def:loc_vars({}, nil).vars, max_ph, key .. " #loc_vars(nil) matches #" .. max_ph .. "#")
    end

    for key, def in pairs(registered.backs) do
        local entry = base.descriptions.Back[key]
        assert_true(entry ~= nil, "missing Back localization: " .. key)
        local _, max_ph = extract_placeholders(table.concat(entry.text, "\n"))
        assert_eq(#def:loc_vars({}, {}).vars, max_ph, key .. " #loc_vars(back) matches #" .. max_ph .. "#")
        assert_eq(#def:loc_vars({}, nil).vars, max_ph, key .. " #loc_vars(nil) matches #" .. max_ph .. "#")
    end

    for key, def in pairs(registered.consumables) do
        local entry = base.descriptions.srm_Astral[key]
        assert_true(entry ~= nil, "missing srm_Astral localization: " .. key)
        local _, max_ph = extract_placeholders(table.concat(entry.text, "\n"))
        local inst = make_consumable_instance(def, key)
        assert_eq(#def:loc_vars({}, inst).vars, max_ph, key .. " #loc_vars(inst) matches #" .. max_ph .. "#")
        assert_eq(#def:loc_vars({}, nil).vars, max_ph, key .. " #loc_vars(nil) matches #" .. max_ph .. "#")
    end

    for key, def in pairs(registered.vouchers) do
        local entry = base.descriptions.Voucher[key]
        assert_true(entry ~= nil, "missing Voucher localization: " .. key)
        local _, max_ph = extract_placeholders(table.concat(entry.text, "\n"))
        assert_eq(#def:loc_vars({}, {}).vars, max_ph, key .. " #loc_vars(card) matches #" .. max_ph .. "#")
        assert_eq(#def:loc_vars({}, nil).vars, max_ph, key .. " #loc_vars(nil) matches #" .. max_ph .. "#")
    end

    for key, def in pairs(registered.blinds) do
        local entry = base.descriptions.Blind[key]
        assert_true(entry ~= nil, "missing Blind localization: " .. key)
        local _, max_ph = extract_placeholders(table.concat(entry.text, "\n"))
        assert_eq(#def:loc_vars().vars, max_ph, key .. " Blind:loc_vars() matches #" .. max_ph .. "#")
        assert_eq(#def:collection_loc_vars().vars, max_ph, key .. " Blind:collection_loc_vars() matches #" .. max_ph .. "#")
    end

    for key, ch in pairs(registered.challenges) do
        assert_true(base.misc.challenge_names[key] ~= nil, "missing challenge_names: " .. key)
        for _, rule in ipairs(ch.rules.custom or {}) do
            assert_true(base.misc.v_text["ch_c_" .. rule.id] ~= nil, "missing v_text: ch_c_" .. rule.id)
        end
    end
end)

print(string.format("SUMMARY: %d assertions passed, %d failed", passed, failed))
if failed > 0 then
    os.exit(1)
end
