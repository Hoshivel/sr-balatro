-- Pure Lua elemental chain reaction engine for Shattered Realms: Elemental Chains v1.0.0.
-- Zero Love2D / Balatro / SMODS global dependencies; runs cleanly on Lua 5.1 and LuaJIT.

local M = {}

M.ELEMENTS = {
    { id = "flame", name_key = "srm_elem_flame", desc_key = "srm_elem_flame_desc", colour_hex = "E04F33" },
    { id = "frost", name_key = "srm_elem_frost", desc_key = "srm_elem_frost_desc", colour_hex = "38BDF8" },
    { id = "wall",  name_key = "srm_elem_wall",  desc_key = "srm_elem_wall_desc",  colour_hex = "D97706" },
    { id = "vine",  name_key = "srm_elem_vine",  desc_key = "srm_elem_vine_desc",  colour_hex = "22C55E" },
    { id = "rift",  name_key = "srm_elem_rift",  desc_key = "srm_elem_rift_desc",  colour_hex = "8B5CF6" },
}

M.HEROES = {
    { id = "hakuto", element = "frost", name_key = "srm_hero_hakuto", role_key = "srm_hero_hakuto_role", colour_hex = "38BDF8" },
    { id = "sekien", element = "flame", name_key = "srm_hero_sekien", role_key = "srm_hero_sekien_role", colour_hex = "EF4444" },
    { id = "shadow", element = "rift",  name_key = "srm_hero_shadow", role_key = "srm_hero_shadow_role", colour_hex = "A78BFA" },
    { id = "aoiro",  element = "vine",  name_key = "srm_hero_aoiro",  role_key = "srm_hero_aoiro_role",  colour_hex = "4ADE80" },
    { id = "kaijin", element = "wall",  name_key = "srm_hero_kaijin", role_key = "srm_hero_kaijin_role", colour_hex = "F59E0B" },
}

M.REACTIONS = {
    { id = "wildfire",            name_key = "srm_react_wildfire",            desc_key = "srm_react_wildfire_desc",            colour_hex = "F97316" },
    { id = "vine_burn",           name_key = "srm_react_vine_burn",           desc_key = "srm_react_vine_burn_desc",           colour_hex = "EF4444" },
    { id = "frost_shatter",       name_key = "srm_react_frost_shatter",       desc_key = "srm_react_frost_shatter_desc",       colour_hex = "38BDF8" },
    { id = "steam_vent",          name_key = "srm_react_steam_vent",          desc_key = "srm_react_steam_vent_desc",          colour_hex = "7DD3FC" },
    { id = "wall_bastion",        name_key = "srm_react_wall_bastion",        desc_key = "srm_react_wall_bastion_desc",        colour_hex = "D97706" },
    { id = "briar_growth",        name_key = "srm_react_briar_growth",        desc_key = "srm_react_briar_growth_desc",        colour_hex = "22C55E" },
    { id = "rift_knock",          name_key = "srm_react_rift_knock",          desc_key = "srm_react_rift_knock_desc",          colour_hex = "A78BFA" },
    { id = "eclipse_convergence", name_key = "srm_react_eclipse_convergence", desc_key = "srm_react_eclipse_convergence_desc", colour_hex = "FACC15" },
}

M.VINE_BURN_BASE_XMULT = 1.5
M.VINE_BURN_HIGH_BONUS = 0.25
M.VINE_BURN_STREAK_THRESHOLD = 6
M.FROST_SHATTER_BASE_CHIPS = 120
M.FROST_SHATTER_BASE_MULT = 12
M.FROST_SHATTER_BASE_XMULT = 1.5
M.STEAM_VENT_BASE_CHIPS = 80
M.STEAM_VENT_BASE_MULT = 15
M.STEAM_VENT_BASE_XMULT = 1.75
M.STEAM_FALLBACK_CHIPS = 40
M.STEAM_FALLBACK_MULT = 8
M.WALL_CHIPS_PER_DISCARD = 25
M.WALL_FINAL_HAND_SHIELD_CHIPS = 60
M.WALL_HIGHGROUND_XMULT = 1.25
M.CRUCIBLE_STAT_MULT = 1.25
M.CRUCIBLE_XMULT_BONUS = 0.25
M.CATALYST_TREE_XMULT_BONUS = 0.5

local VALID_ELEMENTS = {
    flame = true,
    frost = true,
    wall = true,
    vine = true,
    rift = true,
}

local function make_marks()
    return {
        flame = 0,
        frost = 0,
        wall = 0,
        vine = 0,
        rift = 0,
    }
end

local function make_vouchers()
    return {
        astrolabe_lens = false,
        celestial_observatory = false,
        elemental_crucible = false,
        catalyst_nexus = false,
    }
end

local function make_boss_state()
    return {
        colossus_active = false,
        colossus_phase = 0,
        permafrost_active = false,
        eclipse_active = false,
        eclipse_hands = 0,
    }
end

local function make_result(reaction, chips, mult, xmult, retrigger, consumed, note_key, guarded, echoed)
    return {
        reaction = reaction,
        chips = chips or 0,
        mult = mult or 0,
        xmult = xmult or 1,
        retrigger = retrigger or 0,
        consumed = consumed,
        note_key = note_key,
        guarded = guarded and true or false,
        echoed = echoed and true or false,
    }
end

local function round_int(v)
    return math.floor(v + 0.5)
end

local function ensure_tables(state)
    if type(state.marks) ~= "table" then
        state.marks = make_marks()
    end
    if type(state.round_reactions) ~= "table" then
        state.round_reactions = {}
    end
    if type(state.run_reactions) ~= "table" then
        state.run_reactions = {}
    end
    if type(state.vouchers) ~= "table" then
        state.vouchers = make_vouchers()
    end
    if type(state.consumable_buffs) ~= "table" then
        state.consumable_buffs = { storm_retriggers = 0 }
    end
    if type(state.boss_state) ~= "table" then
        state.boss_state = make_boss_state()
    end
end

local function record_reaction(state, reaction_id)
    if not state or not reaction_id then
        return
    end
    ensure_tables(state)
    state.round_reactions[reaction_id] = true
    state.run_reactions[reaction_id] = true
    state.last_reaction = reaction_id
end

function M.new_state()
    return {
        marks = make_marks(),
        frost_stacks = 0,
        flame_streak = 0,
        active_element = nil,
        rift_bonus_mult = 0,
        destroyed_cards = 0,
        astral_used = 0,
        round_reactions = {},
        run_reactions = {},
        last_reaction = nil,
        wall_guard_used = false,
        aoiro_heal_used = false,
        echo_used_this_round = false,
        phoenix_rebirth_used = false,
        vouchers = make_vouchers(),
        consumable_buffs = {
            storm_retriggers = 0,
        },
        boss_state = make_boss_state(),
    }
end

function M.reset_round(state)
    if not state then
        return M.new_state()
    end
    ensure_tables(state)
    state.marks = make_marks()
    state.round_reactions = {}
    state.last_reaction = nil
    state.wall_guard_used = false
    state.aoiro_heal_used = false
    state.echo_used_this_round = false
    state.rift_bonus_mult = 0
    state.consumable_buffs.storm_retriggers = 0
    state.boss_state.eclipse_hands = 0
    return state
end

function M.reset_run(state)
    if not state then
        return M.new_state()
    end
    M.reset_round(state)
    state.frost_stacks = 0
    state.flame_streak = 0
    state.active_element = nil
    state.destroyed_cards = 0
    state.astral_used = 0
    state.run_reactions = {}
    state.phoenix_rebirth_used = false
    state.vouchers = make_vouchers()
    state.boss_state = make_boss_state()
    return state
end

function M.is_valid_element(element)
    return VALID_ELEMENTS[element] == true
end

function M.is_flame_suit(suit)
    return suit == "Hearts" or suit == "Diamonds"
end

function M.is_frost_suit(suit)
    return suit == "Spades" or suit == "Clubs"
end

function M.is_low_rank(rank_id)
    local n = tonumber(rank_id)
    return n ~= nil and n >= 2 and n <= 5
end

function M.stat_multiplier(state)
    if state and state.vouchers and state.vouchers.elemental_crucible then
        return M.CRUCIBLE_STAT_MULT
    end
    return 1.0
end

function M.xmult_bonus(state)
    if state and state.vouchers and state.vouchers.elemental_crucible then
        return M.CRUCIBLE_XMULT_BONUS
    end
    return 0
end

function M.apply_mark(state, element, amount)
    if not state or not VALID_ELEMENTS[element] then
        return 0
    end
    ensure_tables(state)
    local delta = tonumber(amount)
    if delta == nil then
        delta = 1
    end
    if delta < 0 then
        delta = 0
    end
    local next_val = (state.marks[element] or 0) + delta
    state.marks[element] = next_val
    if delta > 0 then
        state.active_element = element
    end
    return next_val
end

-- Consumes 1 mark. With Catalyst Nexus voucher, the first consumption per round echoes for free.
function M.consume_mark(state, element)
    if not state or not VALID_ELEMENTS[element] then
        return false, false
    end
    ensure_tables(state)
    local current = state.marks[element] or 0
    if current <= 0 then
        return false, false
    end
    if state.vouchers.catalyst_nexus and not state.echo_used_this_round then
        state.echo_used_this_round = true
        return true, true
    end
    state.marks[element] = current - 1
    return true, false
end

function M.has_any_mark(state)
    if not state or not state.marks then
        return false
    end
    for element, _ in pairs(VALID_ELEMENTS) do
        if (state.marks[element] or 0) > 0 then
            return true
        end
    end
    return false
end

function M.distinct_mark_count(state)
    if not state or not state.marks then
        return 0
    end
    local count = 0
    for element, _ in pairs(VALID_ELEMENTS) do
        if (state.marks[element] or 0) > 0 then
            count = count + 1
        end
    end
    return count
end

function M.distinct_reaction_count(state)
    if not state or not state.round_reactions then
        return 0
    end
    local count = 0
    for _, active in pairs(state.round_reactions) do
        if active then
            count = count + 1
        end
    end
    return count
end

function M.distinct_run_reaction_count(state)
    if not state or not state.run_reactions then
        return 0
    end
    local count = 0
    for _, active in pairs(state.run_reactions) do
        if active then
            count = count + 1
        end
    end
    return count
end

function M.get_vine_xmult(state)
    local streak = (state and state.flame_streak) or 0
    local base = M.VINE_BURN_BASE_XMULT
    if streak >= M.VINE_BURN_STREAK_THRESHOLD then
        base = base + M.VINE_BURN_HIGH_BONUS
    end
    return base + M.xmult_bonus(state)
end

function M.get_frost_shatter_xmult(state)
    return M.FROST_SHATTER_BASE_XMULT + M.xmult_bonus(state)
end

function M.get_steam_vent_xmult(state)
    return M.STEAM_VENT_BASE_XMULT + M.xmult_bonus(state)
end

function M.get_eclipse_xmult(state, distinct_marks)
    local marks = tonumber(distinct_marks) or M.distinct_mark_count(state)
    if marks < 2 then
        return 1
    end
    local base = (marks >= 3) and 2.5 or 2.0
    if state and state.vouchers and state.vouchers.catalyst_nexus then
        base = base + M.CATALYST_TREE_XMULT_BONUS
    end
    return base
end

function M.get_tree_xmult(state, per_run, per_round)
    local run_step = tonumber(per_run) or 0.5
    local round_step = tonumber(per_round) or 0.25
    local run_count = M.distinct_run_reaction_count(state)
    local round_count = M.distinct_reaction_count(state)
    local total = 1 + (run_count * run_step) + (round_count * round_step)
    if run_count > 0 and state and state.vouchers and state.vouchers.catalyst_nexus then
        total = total + M.CATALYST_TREE_XMULT_BONUS
    end
    return total
end

-- Flame: builds wildfire scaling streak on Hearts/Diamonds and detonates active vine marks.
function M.trigger_flame(state, suit_count, base_gain, allow_detonate)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false, false)
    end
    ensure_tables(state)
    local count = math.max(0, math.floor(tonumber(suit_count) or 0))
    local gain = tonumber(base_gain)
    if gain == nil then
        gain = 2
    end
    local should_detonate = (allow_detonate ~= false)

    local mult_gain = 0
    local reaction = nil
    local note_key = nil
    if count > 0 then
        state.flame_streak = (state.flame_streak or 0) + count
        M.apply_mark(state, "flame", 1)
        mult_gain = round_int(gain * count * M.stat_multiplier(state))
        record_reaction(state, "wildfire")
        reaction = "wildfire"
        note_key = "srm_react_wildfire"
    end

    local xmult = 1
    local consumed = nil
    local echoed = false
    if should_detonate and (state.marks.vine or 0) > 0 then
        local ok, was_echoed = M.consume_mark(state, "vine")
        if ok then
            consumed = "vine"
            echoed = was_echoed
            xmult = M.get_vine_xmult(state)
            record_reaction(state, "vine_burn")
            reaction = "vine_burn"
            note_key = "srm_react_vine_burn"
        end
    end

    return make_result(reaction, 0, mult_gain, xmult, 0, consumed, note_key, false, echoed)
end

-- Frost: accumulates stacks on Spades/Clubs; 3+ stacks trigger frost_shatter burst (+Chips, +Mult, XMult).
function M.trigger_frost(state, suit_count)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false, false)
    end
    ensure_tables(state)
    local count = math.max(0, math.floor(tonumber(suit_count) or 0))
    if count <= 0 then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false, false)
    end

    state.frost_stacks = (state.frost_stacks or 0) + count
    M.apply_mark(state, "frost", 1)

    if state.frost_stacks >= 3 then
        state.frost_stacks = state.frost_stacks - 3
        local echoed = false
        if state.frost_stacks <= 0 then
            if state.vouchers.catalyst_nexus and not state.echo_used_this_round then
                state.echo_used_this_round = true
                state.marks.frost = 1
                echoed = true
            else
                state.marks.frost = 0
            end
        else
            local _, was_echoed = M.consume_mark(state, "frost")
            echoed = was_echoed
            if not echoed and (state.marks.frost or 0) > state.frost_stacks then
                state.marks.frost = state.frost_stacks
            end
        end
        record_reaction(state, "frost_shatter")
        local scale = M.stat_multiplier(state)
        return make_result(
            "frost_shatter",
            round_int(M.FROST_SHATTER_BASE_CHIPS * scale),
            round_int(M.FROST_SHATTER_BASE_MULT * scale),
            M.get_frost_shatter_xmult(state),
            0,
            "frost",
            "srm_react_frost_shatter",
            false,
            echoed
        )
    end

    return make_result("frost_mark", count * 15, 0, 1, 0, nil, "srm_elem_frost", false, false)
end

-- Steam Vent: Flame + Frost thermal collision reaction.
function M.trigger_steam_vent(state, consume_marks)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false, false)
    end
    ensure_tables(state)
    local should_consume = (consume_marks == true)
    local echoed = false
    if should_consume then
        if (state.marks.flame or 0) > 0 then
            local _, e1 = M.consume_mark(state, "flame")
            echoed = echoed or e1
        end
        if (state.marks.frost or 0) > 0 then
            local _, e2 = M.consume_mark(state, "frost")
            echoed = echoed or e2
        end
    end
    record_reaction(state, "steam_vent")
    local scale = M.stat_multiplier(state)
    return make_result(
        "steam_vent",
        round_int(M.STEAM_VENT_BASE_CHIPS * scale),
        round_int(M.STEAM_VENT_BASE_MULT * scale),
        M.get_steam_vent_xmult(state),
        0,
        should_consume and "flame+frost" or nil,
        "srm_react_steam_vent",
        false,
        echoed
    )
end

-- Wall: defensive Chips from remaining discards + once-per-round final-hand Bastion Shield.
function M.trigger_wall(state, discards_left, is_final_hand)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false, false)
    end
    ensure_tables(state)
    local discards = math.max(0, math.floor(tonumber(discards_left) or 0))
    local scale = M.stat_multiplier(state)
    local chips = round_int(discards * M.WALL_CHIPS_PER_DISCARD * scale)

    if is_final_hand and not state.wall_guard_used then
        state.wall_guard_used = true
        M.apply_mark(state, "wall", 1)
        record_reaction(state, "wall_bastion")
        local shield = round_int(M.WALL_FINAL_HAND_SHIELD_CHIPS * scale)
        return make_result("wall_bastion", chips + shield, 0, 1, 0, nil, "srm_react_wall_bastion", true, false)
    end

    if discards > 0 then
        M.apply_mark(state, "wall", 1)
        record_reaction(state, "wall_bastion")
        return make_result("wall_bastion", chips, 0, 1, 0, nil, "srm_react_wall_bastion", false, false)
    end

    return make_result(nil, 0, 0, 1, 0, nil, nil, false, false)
end

-- Vine / Briar: marks played hands with Vine and rewards low-card hands or low-rank synergy.
function M.trigger_vine(state, hand_size_played)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false, false)
    end
    ensure_tables(state)
    local size = math.max(0, math.floor(tonumber(hand_size_played) or 0))
    M.apply_mark(state, "vine", 1)
    local chips = 0
    if size > 0 and size <= 3 then
        chips = round_int(50 * M.stat_multiplier(state))
        record_reaction(state, "briar_growth")
    else
        state.last_reaction = "vine_mark"
    end
    return make_result(chips > 0 and "briar_growth" or "vine_mark", chips, 0, 1, 0, nil, "srm_elem_vine", false, false)
end

-- Briar Growth: Aoiro low-rank (2-5) scaling and once-per-round discard heal when 2+ low ranks score.
function M.trigger_briar_growth(state, low_rank_count)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false, false)
    end
    ensure_tables(state)
    local count = math.max(0, math.floor(tonumber(low_rank_count) or 0))
    M.apply_mark(state, "vine", 1)
    if count <= 0 then
        return make_result("vine_mark", 0, 0, 1, 0, nil, "srm_elem_vine", false, false)
    end
    record_reaction(state, "briar_growth")
    local heal_discard = false
    if count >= 2 and not state.aoiro_heal_used then
        state.aoiro_heal_used = true
        heal_discard = true
    end
    local scale = M.stat_multiplier(state)
    return make_result(
        "briar_growth",
        round_int(count * 8 * scale),
        count,
        1,
        0,
        nil,
        "srm_react_briar_growth",
        heal_discard,
        false
    )
end

-- Returns the highest-priority mark Rift would consume without mutating state.
function M.peek_rift_target(state, preserve_vine)
    if not state or not state.marks then
        return nil
    end
    if (state.marks.frost or 0) > 0 then
        return "frost"
    elseif (state.marks.wall or 0) > 0 then
        return "wall"
    elseif (state.marks.rift or 0) > 0 then
        return "rift"
    elseif (state.marks.flame or 0) > 0 then
        return "flame"
    elseif (not preserve_vine) and (state.marks.vine or 0) > 0 then
        return "vine"
    end
    return nil
end

-- Rift: shockwave mult on discard action; retriggers final scored card on active mark or displacement.
function M.trigger_rift(state, is_discard, is_final_card, opts)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false, false)
    end
    ensure_tables(state)

    if is_discard then
        local gain = round_int(6 * M.stat_multiplier(state))
        state.rift_bonus_mult = (state.rift_bonus_mult or 0) + gain
        M.apply_mark(state, "rift", 1)
        record_reaction(state, "rift_knock")
        return make_result("rift_knock", 0, gain, 1, 0, nil, "srm_react_rift_knock", false, false)
    end

    if is_final_card then
        local preserve_vine = type(opts) == "table" and opts.preserve_vine == true
        local chain_target = M.peek_rift_target(state, preserve_vine)
        if chain_target then
            local _, echoed = M.consume_mark(state, chain_target)
            record_reaction(state, "rift_knock")
            return make_result("rift_knock", 0, 0, 1, 1, chain_target, "srm_react_rift_knock", false, echoed)
        end
    end

    return make_result(nil, 0, 0, 1, 0, nil, nil, false, false)
end

-- Eclipse Convergence: multi-element resonance when 2+ distinct marks are active simultaneously.
function M.trigger_eclipse(state)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false, false)
    end
    ensure_tables(state)
    local distinct = M.distinct_mark_count(state)
    if distinct < 2 then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false, false)
    end
    record_reaction(state, "eclipse_convergence")
    return make_result(
        "eclipse_convergence",
        0,
        0,
        M.get_eclipse_xmult(state, distinct),
        0,
        nil,
        "srm_react_eclipse_convergence",
        false,
        false
    )
end

-- Checks whether a scored playing card aligns with the active chain element (for Starlight Conduit).
function M.card_matches_element(element, suit, rank_id, is_stone_or_steel, is_final_card)
    if element == "flame" then
        return M.is_flame_suit(suit)
    elseif element == "frost" then
        return M.is_frost_suit(suit)
    elseif element == "wall" then
        local n = tonumber(rank_id)
        return (is_stone_or_steel == true) or (n ~= nil and n >= 11 and n <= 13)
    elseif element == "vine" then
        return M.is_low_rank(rank_id)
    elseif element == "rift" then
        local n = tonumber(rank_id)
        return (is_final_card == true) or (n == 14)
    end
    return false
end

-- Deterministic pair simulator powering the Mod Menu Interactive Chain Matrix.
local PAIR_MATRIX = {
    ["flame+flame"] = { reaction = "wildfire",            formula_key = "srm_sim_wildfire",      colour_hex = "F97316" },
    ["flame+vine"]  = { reaction = "vine_burn",           formula_key = "srm_sim_vine_burn",     colour_hex = "EF4444" },
    ["flame+frost"] = { reaction = "steam_vent",          formula_key = "srm_sim_steam_vent",    colour_hex = "7DD3FC" },
    ["flame+wall"]  = { reaction = "eclipse_convergence", formula_key = "srm_sim_forge_wall",    colour_hex = "F59E0B" },
    ["flame+rift"]  = { reaction = "rift_knock",          formula_key = "srm_sim_rift_flare",    colour_hex = "C084FC" },
    ["frost+frost"] = { reaction = "frost_shatter",       formula_key = "srm_sim_frost_shatter", colour_hex = "38BDF8" },
    ["frost+wall"]  = { reaction = "wall_bastion",        formula_key = "srm_sim_glacial_wall",  colour_hex = "60A5FA" },
    ["frost+vine"]  = { reaction = "briar_growth",        formula_key = "srm_sim_frost_briar",   colour_hex = "34D399" },
    ["frost+rift"]  = { reaction = "rift_knock",          formula_key = "srm_sim_frost_rift",    colour_hex = "818CF8" },
    ["wall+wall"]   = { reaction = "wall_bastion",        formula_key = "srm_sim_wall_bastion",  colour_hex = "D97706" },
    ["wall+vine"]   = { reaction = "briar_growth",        formula_key = "srm_sim_briar_wall",    colour_hex = "4ADE80" },
    ["wall+rift"]   = { reaction = "eclipse_convergence", formula_key = "srm_sim_tectonic_rift", colour_hex = "FACC15" },
    ["vine+vine"]   = { reaction = "briar_growth",        formula_key = "srm_sim_briar_growth",  colour_hex = "22C55E" },
    ["vine+rift"]   = { reaction = "rift_knock",          formula_key = "srm_sim_rift_snare",    colour_hex = "A78BFA" },
    ["rift+rift"]   = { reaction = "eclipse_convergence", formula_key = "srm_sim_rift_eclipse",  colour_hex = "A855F7" },
}

function M.simulate_pair(elem_a, elem_b)
    if not VALID_ELEMENTS[elem_a] or not VALID_ELEMENTS[elem_b] then
        return nil
    end
    local key = elem_a .. "+" .. elem_b
    local entry = PAIR_MATRIX[key] or PAIR_MATRIX[elem_b .. "+" .. elem_a]
    if not entry then
        return nil
    end
    return {
        elem_a = elem_a,
        elem_b = elem_b,
        reaction = entry.reaction,
        name_key = "srm_react_" .. entry.reaction,
        formula_key = entry.formula_key,
        colour_hex = entry.colour_hex,
    }
end

return M
