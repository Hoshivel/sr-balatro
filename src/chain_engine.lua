-- Pure Lua elemental chain reaction engine for Shattered Realms: Elemental Chains.
-- Zero Love2D / Balatro / SMODS global dependencies; runs cleanly on Lua 5.1 and LuaJIT.

local M = {}

M.ELEMENTS = {
    { id = "flame", name_key = "srm_elem_flame", desc_key = "srm_elem_flame_desc", colour_hex = "E04F33" },
    { id = "frost", name_key = "srm_elem_frost", desc_key = "srm_elem_frost_desc", colour_hex = "38BDF8" },
    { id = "wall",  name_key = "srm_elem_wall",  desc_key = "srm_elem_wall_desc",  colour_hex = "B47B44" },
    { id = "vine",  name_key = "srm_elem_vine",  desc_key = "srm_elem_vine_desc",  colour_hex = "22C55E" },
    { id = "rift",  name_key = "srm_elem_rift",  desc_key = "srm_elem_rift_desc",  colour_hex = "8B5CF6" },
}

M.REACTIONS = {
    { id = "wildfire",      name_key = "srm_react_wildfire",      desc_key = "srm_react_wildfire_desc",      colour_hex = "F97316" },
    { id = "vine_burn",     name_key = "srm_react_vine_burn",     desc_key = "srm_react_vine_burn_desc",     colour_hex = "EF4444" },
    { id = "frost_shatter", name_key = "srm_react_frost_shatter", desc_key = "srm_react_frost_shatter_desc", colour_hex = "38BDF8" },
    { id = "wall_bastion",  name_key = "srm_react_wall_bastion",  desc_key = "srm_react_wall_bastion_desc",  colour_hex = "D97706" },
    { id = "rift_knock",    name_key = "srm_react_rift_knock",    desc_key = "srm_react_rift_knock_desc",    colour_hex = "A78BFA" },
}

M.VINE_BURN_BASE_XMULT = 1.5
M.VINE_BURN_HIGH_BONUS = 0.25
M.VINE_BURN_STREAK_THRESHOLD = 6
M.WALL_CHIPS_PER_DISCARD = 25
M.WALL_FINAL_HAND_SHIELD_CHIPS = 60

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

local function make_result(reaction, chips, mult, xmult, retrigger, consumed, note_key, guarded)
    return {
        reaction = reaction,
        chips = chips or 0,
        mult = mult or 0,
        xmult = xmult or 1,
        retrigger = retrigger or 0,
        consumed = consumed,
        note_key = note_key,
        guarded = guarded and true or false,
    }
end

local function record_reaction(state, reaction_id)
    if not state or not reaction_id then
        return
    end
    state.round_reactions[reaction_id] = true
    state.last_reaction = reaction_id
end

function M.new_state()
    return {
        marks = make_marks(),
        frost_stacks = 0,
        flame_streak = 0,
        rift_bonus_mult = 0,
        round_reactions = {},
        last_reaction = nil,
        wall_guard_used = false,
    }
end

function M.reset_round(state)
    if not state then
        return M.new_state()
    end
    state.marks = make_marks()
    state.round_reactions = {}
    state.last_reaction = nil
    state.wall_guard_used = false
    state.rift_bonus_mult = 0
    return state
end

function M.reset_run(state)
    if not state then
        return M.new_state()
    end
    M.reset_round(state)
    state.frost_stacks = 0
    state.flame_streak = 0
    return state
end

function M.is_flame_suit(suit)
    return suit == "Hearts" or suit == "Diamonds"
end

function M.is_frost_suit(suit)
    return suit == "Spades" or suit == "Clubs"
end

function M.apply_mark(state, element, amount)
    if not state or not VALID_ELEMENTS[element] then
        return 0
    end
    local delta = tonumber(amount)
    if delta == nil then
        delta = 1
    end
    if delta < 0 then
        delta = 0
    end
    local next_val = (state.marks[element] or 0) + delta
    state.marks[element] = next_val
    return next_val
end

function M.consume_mark(state, element)
    if not state or not VALID_ELEMENTS[element] then
        return false
    end
    local current = state.marks[element] or 0
    if current <= 0 then
        return false
    end
    state.marks[element] = current - 1
    return true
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

-- Returns active Vine Burn XMult based on current flame streak.
function M.get_vine_xmult(state)
    local streak = (state and state.flame_streak) or 0
    if streak >= M.VINE_BURN_STREAK_THRESHOLD then
        return M.VINE_BURN_BASE_XMULT + M.VINE_BURN_HIGH_BONUS
    end
    return M.VINE_BURN_BASE_XMULT
end

-- Flame: builds wildfire scaling streak on Hearts/Diamonds and detonates active vine marks.
function M.trigger_flame(state, suit_count, base_gain, allow_detonate)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false)
    end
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
        mult_gain = gain * count
        record_reaction(state, "wildfire")
        reaction = "wildfire"
        note_key = "srm_react_wildfire"
    end

    local xmult = 1
    local consumed = nil
    if should_detonate and (state.marks.vine or 0) > 0 then
        M.consume_mark(state, "vine")
        consumed = "vine"
        -- Detonating a vine mark deals 1.5x Mult, scaling to 1.75x at streak >= 6.
        xmult = M.get_vine_xmult(state)
        record_reaction(state, "vine_burn")
        reaction = "vine_burn"
        note_key = "srm_react_vine_burn"
    end

    return make_result(reaction, 0, mult_gain, xmult, 0, consumed, note_key, false)
end

-- Frost: accumulates stacks on Spades/Clubs; 3+ stacks trigger frost_shatter burst.
function M.trigger_frost(state, suit_count)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false)
    end
    local count = math.max(0, math.floor(tonumber(suit_count) or 0))
    if count <= 0 then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false)
    end

    state.frost_stacks = (state.frost_stacks or 0) + count
    M.apply_mark(state, "frost", 1)

    if state.frost_stacks >= 3 then
        state.frost_stacks = state.frost_stacks - 3
        -- Keep marks.frost synchronized so no phantom frost mark lingers after shattering.
        if state.frost_stacks <= 0 then
            state.marks.frost = 0
        else
            M.consume_mark(state, "frost")
            if (state.marks.frost or 0) > state.frost_stacks then
                state.marks.frost = state.frost_stacks
            end
        end
        record_reaction(state, "frost_shatter")
        return make_result("frost_shatter", 120, 12, 1, 0, "frost", "srm_react_frost_shatter", false)
    end

    return make_result("frost_mark", count * 15, 0, 1, 0, nil, "srm_elem_frost", false)
end

-- Wall: grants defensive chips from remaining discards and grants a once-per-round
-- final-hand Bastion Shield bonus (+60 Chips) when is_final_hand is true.
function M.trigger_wall(state, discards_left, is_final_hand)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false)
    end
    local discards = math.max(0, math.floor(tonumber(discards_left) or 0))
    local chips = discards * M.WALL_CHIPS_PER_DISCARD

    if is_final_hand and not state.wall_guard_used then
        state.wall_guard_used = true
        M.apply_mark(state, "wall", 1)
        record_reaction(state, "wall_bastion")
        return make_result("wall_bastion", chips + M.WALL_FINAL_HAND_SHIELD_CHIPS, 0, 1, 0, nil, "srm_react_wall_bastion", true)
    end

    if discards > 0 then
        M.apply_mark(state, "wall", 1)
        record_reaction(state, "wall_bastion")
        return make_result("wall_bastion", chips, 0, 1, 0, nil, "srm_react_wall_bastion", false)
    end

    return make_result(nil, 0, 0, 1, 0, nil, nil, false)
end

-- Vine: sets a vine mark to prime Flame/Rift combos and rewards low hands (<= 3 cards played).
function M.trigger_vine(state, hand_size_played)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false)
    end
    local size = math.max(0, math.floor(tonumber(hand_size_played) or 0))
    M.apply_mark(state, "vine", 1)
    local chips = 0
    if size > 0 and size <= 3 then
        chips = 50
    end
    state.last_reaction = "vine_mark"
    return make_result("vine_mark", chips, 0, 1, 0, nil, "srm_elem_vine", false)
end

-- Returns the highest-priority mark Rift would consume without mutating state.
function M.peek_rift_target(state, preserve_vine)
    if not state or not state.marks then
        return nil
    end
    -- Consume non-vine marks first so Flame can detonate Vine Burn in the same hand.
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

-- Rift: shockwave mult on discard action; retriggers the final scored card when chaining
-- with an active mark. Prefers non-vine marks and honors opts.preserve_vine.
function M.trigger_rift(state, is_discard, is_final_card, opts)
    if not state then
        return make_result(nil, 0, 0, 1, 0, nil, nil, false)
    end

    if is_discard then
        state.rift_bonus_mult = (state.rift_bonus_mult or 0) + 6
        M.apply_mark(state, "rift", 1)
        record_reaction(state, "rift_knock")
        return make_result("rift_knock", 0, 6, 1, 0, nil, "srm_react_rift_knock", false)
    end

    if is_final_card then
        local preserve_vine = type(opts) == "table" and opts.preserve_vine == true
        local chain_target = M.peek_rift_target(state, preserve_vine)
        if chain_target then
            M.consume_mark(state, chain_target)
            record_reaction(state, "rift_knock")
            return make_result("rift_knock", 0, 0, 1, 1, chain_target, "srm_react_rift_knock", false)
        end
    end

    return make_result(nil, 0, 0, 1, 0, nil, nil, false)
end

return M
