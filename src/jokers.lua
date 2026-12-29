-- Elemental Chain Jokers for Shattered Realms: Elemental Chains.
-- Lua 5.1 / LuaJIT compatible, Steamodded v1.0.0~BETA conventions.

local mod = SMODS.current_mod
local SRM = mod.SRM
local engine = SRM.engine

local function get_state()
    return SRM.get_state()
end

local function safe_colour(name, fallback)
    if G and G.C and G.C[name] then
        return G.C[name]
    end
    return fallback
end

local function safe_localize(key, fallback)
    if type(localize) == "function" then
        local ok, value = pcall(localize, key)
        if ok and value and value ~= "ERROR" then
            return value
        end
    end
    return fallback or key
end

local function format_xmult_message(key, fallback, xmult)
    local label = safe_localize(key, fallback)
    return string.format("%s X%.2g", label, xmult)
end

local function safe_discards_left()
    if G and G.GAME and G.GAME.current_round and type(G.GAME.current_round.discards_left) == "number" then
        return math.max(0, G.GAME.current_round.discards_left)
    end
    return 0
end

local function is_final_hand_of_round()
    if G and G.GAME and G.GAME.current_round and type(G.GAME.current_round.hands_left) == "number" then
        return G.GAME.current_round.hands_left == 0
    end
    return false
end

local function safe_is_suit(card_obj, suit)
    if card_obj and type(card_obj.is_suit) == "function" then
        return card_obj:is_suit(suit) and true or false
    end
    if card_obj and card_obj.base and card_obj.base.suit then
        return card_obj.base.suit == suit
    end
    return false
end

local function get_extra(card, defaults)
    if card and card.ability and type(card.ability.extra) == "table" then
        return card.ability.extra
    end
    return defaults
end

local function is_final_scoring_card(context)
    if not context or not context.other_card or type(context.scoring_hand) ~= "table" then
        return false
    end
    local count = #context.scoring_hand
    if count <= 0 then
        return false
    end
    return context.scoring_hand[count] == context.other_card
end

local function has_joker_key(target_key)
    if not (G and G.jokers and type(G.jokers.cards) == "table") then
        return false
    end
    for _, j in ipairs(G.jokers.cards) do
        if type(j) == "table" then
            if j.key == target_key then
                return true
            end
            if j.config and j.config.center and j.config.center.key == target_key then
                return true
            end
            if j.ability and j.ability.name == target_key then
                return true
            end
        end
    end
    return false
end

-- 1. sr_flame — Wildfire scaling + Vine Burn detonation
SMODS.Joker({
    key = "sr_flame",
    atlas = "sr_atlas",
    pos = { x = 0, y = 0 },
    rarity = 2,
    cost = 6,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    config = {
        extra = {
            mult = 0,
            mult_gain = 2,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { mult = 0, mult_gain = 2 })
        local st = get_state()
        local vine_xmult = engine.get_vine_xmult(st)
        return { vars = { extra.mult_gain, extra.mult, vine_xmult, st.flame_streak or 0 } }
    end,
    calculate = function(self, card, context)
        if not context then
            return nil
        end
        local extra = get_extra(card, { mult = 0, mult_gain = 2 })
        local st = get_state()

        if context.individual and context.cardarea == G.play and context.other_card then
            local is_flame = safe_is_suit(context.other_card, "Hearts")
                or safe_is_suit(context.other_card, "Diamonds")
            if is_flame then
                if not context.blueprint then
                    extra.mult = (extra.mult or 0) + (extra.mult_gain or 2)
                    engine.trigger_flame(st, 1, extra.mult_gain or 2, false)
                    return {
                        message = safe_localize("srm_msg_wildfire", "Wildfire!"),
                        colour = safe_colour("MULT", { 0.9, 0.35, 0.2, 1 }),
                        card = card,
                    }
                end
                return nil
            end
        end

        if context.joker_main then
            local bonus_mult = extra.mult or 0
            local result_xmult = nil
            local msg = nil

            if not context.blueprint and (st.marks.vine or 0) > 0 then
                local res = engine.trigger_flame(st, 0, extra.mult_gain or 2, true)
                if res.xmult and res.xmult > 1 then
                    result_xmult = res.xmult
                    msg = format_xmult_message("srm_msg_vine_burn", "Vine Burn!", result_xmult)
                end
            end

            if bonus_mult > 0 or result_xmult then
                local out = {
                    card = card,
                    colour = safe_colour("MULT", { 0.9, 0.35, 0.2, 1 }),
                }
                if bonus_mult > 0 then
                    out.mult = bonus_mult
                end
                if result_xmult then
                    out.xmult = result_xmult
                end
                if msg then
                    out.message = msg
                end
                return out
            end
        end

        return nil
    end,
})

-- 2. sr_frost — Frost stack accumulation + 3-stack Shatter burst
SMODS.Joker({
    key = "sr_frost",
    atlas = "sr_atlas",
    pos = { x = 1, y = 0 },
    rarity = 2,
    cost = 6,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    config = {
        extra = {
            chips_per_stack = 15,
            shatter_chips = 120,
            shatter_mult = 12,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { chips_per_stack = 15, shatter_chips = 120, shatter_mult = 12 })
        local st = get_state()
        return { vars = { st.frost_stacks or 0, extra.shatter_chips, extra.shatter_mult } }
    end,
    calculate = function(self, card, context)
        if not context then
            return nil
        end
        local extra = get_extra(card, { chips_per_stack = 15, shatter_chips = 120, shatter_mult = 12 })
        local st = get_state()

        if context.individual and context.cardarea == G.play and context.other_card then
            local is_frost = safe_is_suit(context.other_card, "Spades")
                or safe_is_suit(context.other_card, "Clubs")
            if is_frost then
                if not context.blueprint then
                    local res = engine.trigger_frost(st, 1)
                    if res.reaction == "frost_shatter" then
                        return {
                            chips = res.chips,
                            mult = res.mult,
                            message = safe_localize("srm_msg_frost_shatter", "Frost Shatter!"),
                            colour = safe_colour("CHIPS", { 0.25, 0.72, 0.96, 1 }),
                            card = card,
                        }
                    end
                    return {
                        chips = res.chips,
                        card = card,
                        colour = safe_colour("CHIPS", { 0.25, 0.72, 0.96, 1 }),
                    }
                end
                return {
                    chips = extra.chips_per_stack or 15,
                    card = card,
                    colour = safe_colour("CHIPS", { 0.25, 0.72, 0.96, 1 }),
                }
            end
        end

        return nil
    end,
})

-- 3. sr_wall — Defensive Chips from remaining discards + final-hand Bastion Shield
SMODS.Joker({
    key = "sr_wall",
    atlas = "sr_atlas",
    pos = { x = 2, y = 0 },
    rarity = 1,
    cost = 5,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    config = {
        extra = {
            chips_per_discard = engine.WALL_CHIPS_PER_DISCARD,
            shield_chips = engine.WALL_FINAL_HAND_SHIELD_CHIPS,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, {
            chips_per_discard = engine.WALL_CHIPS_PER_DISCARD,
            shield_chips = engine.WALL_FINAL_HAND_SHIELD_CHIPS,
        })
        local st = get_state()
        local discards = safe_discards_left()
        local current_chips = discards * (extra.chips_per_discard or engine.WALL_CHIPS_PER_DISCARD)
        local shield_ready = not st.wall_guard_used
        local shield_label = shield_ready
            and safe_localize("srm_status_ready", "Ready")
            or safe_localize("srm_status_used", "Used")
        return { vars = { extra.chips_per_discard, current_chips, extra.shield_chips, shield_label } }
    end,
    calculate = function(self, card, context)
        if not context then
            return nil
        end
        local extra = get_extra(card, {
            chips_per_discard = engine.WALL_CHIPS_PER_DISCARD,
            shield_chips = engine.WALL_FINAL_HAND_SHIELD_CHIPS,
        })
        local st = get_state()

        if context.joker_main then
            local discards = safe_discards_left()
            local is_final_hand = is_final_hand_of_round()
            if not context.blueprint then
                local res = engine.trigger_wall(st, discards, is_final_hand)
                if res.chips and res.chips > 0 then
                    local msg_key = res.guarded and "srm_msg_wall_shield" or "srm_msg_wall_bastion"
                    local msg_fallback = res.guarded and "Bastion Shield!" or "Bastion!"
                    return {
                        chips = res.chips,
                        message = safe_localize(msg_key, msg_fallback),
                        colour = safe_colour("CHIPS", { 0.85, 0.47, 0.02, 1 }),
                        card = card,
                    }
                end
            else
                local bp_chips = discards * (extra.chips_per_discard or engine.WALL_CHIPS_PER_DISCARD)
                if is_final_hand and not st.wall_guard_used then
                    bp_chips = bp_chips + (extra.shield_chips or engine.WALL_FINAL_HAND_SHIELD_CHIPS)
                end
                if bp_chips > 0 then
                    return {
                        chips = bp_chips,
                        colour = safe_colour("CHIPS", { 0.85, 0.47, 0.02, 1 }),
                        card = card,
                    }
                end
            end
        end

        return nil
    end,
})

-- 4. sr_vine — Marks played hands with Vine + bonus Chips on low hands (<= 3 cards)
SMODS.Joker({
    key = "sr_vine",
    atlas = "sr_atlas",
    pos = { x = 3, y = 0 },
    rarity = 1,
    cost = 4,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    config = {
        extra = {
            low_hand_chips = 50,
            max_cards = 3,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { low_hand_chips = 50, max_cards = 3 })
        return { vars = { extra.max_cards, extra.low_hand_chips } }
    end,
    calculate = function(self, card, context)
        if not context then
            return nil
        end
        local extra = get_extra(card, { low_hand_chips = 50, max_cards = 3 })
        local st = get_state()

        if context.before and not context.blueprint then
            local played = 0
            if type(context.full_hand) == "table" then
                played = #context.full_hand
            elseif type(context.scoring_hand) == "table" then
                played = #context.scoring_hand
            end
            engine.trigger_vine(st, played)
            return {
                message = safe_localize("srm_msg_vine_mark", "Vine Mark"),
                colour = safe_colour("GREEN", { 0.13, 0.77, 0.37, 1 }),
                card = card,
            }
        end

        if context.joker_main then
            local played = 0
            if type(context.full_hand) == "table" then
                played = #context.full_hand
            elseif type(context.scoring_hand) == "table" then
                played = #context.scoring_hand
            end
            if played > 0 and played <= (extra.max_cards or 3) then
                return {
                    chips = extra.low_hand_chips or 50,
                    colour = safe_colour("CHIPS", { 0.13, 0.77, 0.37, 1 }),
                    card = card,
                }
            end
        end

        return nil
    end,
})

-- 5. sr_rift — Once-per-discard-action shockwave Mult + final card retrigger
-- Coordinates with sr_flame via preserve_vine so Vine Burn is never stolen.
SMODS.Joker({
    key = "sr_rift",
    atlas = "sr_atlas",
    pos = { x = 4, y = 0 },
    rarity = 2,
    cost = 6,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    config = {
        extra = {
            mult_gain = 6,
            stored_mult = 0,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { mult_gain = 6, stored_mult = 0 })
        local st = get_state()
        local stored = st.rift_bonus_mult or 0
        extra.stored_mult = stored
        return { vars = { extra.mult_gain, stored } }
    end,
    calculate = function(self, card, context)
        if not context then
            return nil
        end
        local extra = get_extra(card, { mult_gain = 6, stored_mult = 0 })
        local st = get_state()

        -- Fire once per discard action (pre_discard), never per discarded card.
        if context.pre_discard and not context.blueprint then
            local res = engine.trigger_rift(st, true, false)
            extra.stored_mult = st.rift_bonus_mult or 0
            return {
                message = safe_localize("srm_msg_rift_charge", "Rift +Mult"),
                colour = safe_colour("PURPLE", { 0.55, 0.36, 0.96, 1 }),
                card = card,
            }
        end

        if context.end_of_round and not context.blueprint then
            st.rift_bonus_mult = 0
            extra.stored_mult = 0
            return nil
        end

        if context.repetition and context.cardarea == G.play and is_final_scoring_card(context) then
            local preserve_vine = has_joker_key("j_srm_sr_flame")
            if not context.blueprint then
                local res = engine.trigger_rift(st, false, true, { preserve_vine = preserve_vine })
                if res.retrigger and res.retrigger > 0 then
                    return {
                        repetitions = res.retrigger,
                        message = safe_localize("srm_msg_rift_knock", "Rift Knock!"),
                        colour = safe_colour("PURPLE", { 0.55, 0.36, 0.96, 1 }),
                        card = card,
                    }
                end
            elseif engine.peek_rift_target(st, preserve_vine) ~= nil then
                return {
                    repetitions = 1,
                    message = safe_localize("srm_msg_rift_knock", "Rift Knock!"),
                    colour = safe_colour("PURPLE", { 0.55, 0.36, 0.96, 1 }),
                    card = card,
                }
            end
        end

        if context.joker_main then
            local payout = st.rift_bonus_mult or 0
            if payout > 0 then
                if not context.blueprint then
                    st.rift_bonus_mult = 0
                    extra.stored_mult = 0
                end
                return {
                    mult = payout,
                    colour = safe_colour("PURPLE", { 0.55, 0.36, 0.96, 1 }),
                    card = card,
                }
            end
        end

        return nil
    end,
})

-- 6. sr_tree — Rare synergy Joker scaling XMult per distinct elemental reaction this round
SMODS.Joker({
    key = "sr_tree",
    atlas = "sr_atlas",
    pos = { x = 5, y = 0 },
    rarity = 3,
    cost = 8,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    config = {
        extra = {
            xmult_per_reaction = 0.4,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { xmult_per_reaction = 0.4 })
        local count = engine.distinct_reaction_count(get_state())
        local current_xmult = 1 + ((extra.xmult_per_reaction or 0.4) * count)
        return { vars = { extra.xmult_per_reaction, current_xmult, count } }
    end,
    calculate = function(self, card, context)
        if not context then
            return nil
        end
        local extra = get_extra(card, { xmult_per_reaction = 0.4 })

        if context.joker_main then
            local count = engine.distinct_reaction_count(get_state())
            local xmult = 1 + ((extra.xmult_per_reaction or 0.4) * count)
            if xmult > 1 then
                return {
                    xmult = xmult,
                    message = format_xmult_message("srm_msg_tree_resonance", "Resonance!", xmult),
                    colour = safe_colour("GOLD", { 0.92, 0.72, 0.2, 1 }),
                    card = card,
                }
            end
        end

        return nil
    end,
})

return {
    keys = {
        "j_srm_sr_flame",
        "j_srm_sr_frost",
        "j_srm_sr_wall",
        "j_srm_sr_vine",
        "j_srm_sr_rift",
        "j_srm_sr_tree",
    },
}
