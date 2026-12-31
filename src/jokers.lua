-- 15 Elemental-Chain Jokers (5 Iconic SR Heroes + 10 Chain Engines) for sr-balatro v1.0.0.
-- Lua 5.1 / LuaJIT compatible, Steamodded v1.0.0~BETA conventions.

local mod = SMODS.current_mod
local SRM = mod.SRM
local engine = SRM.engine

local function get_state()
    return SRM.get_state()
end

local function effect_card(card, context)
    return (context and context.blueprint_card) or card
end

local function round_int(v)
    return math.floor(v + 0.5)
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

local function safe_card_suit(card_obj)
    if not card_obj then
        return nil
    end
    if safe_is_suit(card_obj, "Hearts") then return "Hearts" end
    if safe_is_suit(card_obj, "Diamonds") then return "Diamonds" end
    if safe_is_suit(card_obj, "Spades") then return "Spades" end
    if safe_is_suit(card_obj, "Clubs") then return "Clubs" end
    if card_obj.base and card_obj.base.suit then
        return card_obj.base.suit
    end
    return nil
end

local function safe_card_rank_id(card_obj)
    if not card_obj then
        return nil
    end
    if type(card_obj.get_id) == "function" then
        local ok, id = pcall(card_obj.get_id, card_obj)
        if ok and type(id) == "number" then
            return id
        end
    end
    if card_obj.base and type(card_obj.base.id) == "number" then
        return card_obj.base.id
    end
    return nil
end

local function safe_is_stone_or_steel(card_obj)
    if not card_obj then
        return false
    end
    if SMODS and type(SMODS.has_enhancement) == "function" then
        if SMODS.has_enhancement(card_obj, "m_stone") or SMODS.has_enhancement(card_obj, "m_steel") then
            return true
        end
    end
    if card_obj.ability then
        if card_obj.ability.effect == "Stone Card" or card_obj.ability.effect == "Steel Card" then
            return true
        end
        if card_obj.ability.name == "Stone Card" or card_obj.ability.name == "Steel Card" then
            return true
        end
    end
    if card_obj.config and card_obj.config.center then
        local k = card_obj.config.center.key
        if k == "m_stone" or k == "m_steel" then
            return true
        end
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

local function is_compact_displacement(context)
    if not context then
        return false
    end
    local hand = context.full_hand or context.scoring_hand
    if type(hand) ~= "table" or #hand < 1 or #hand > 2 then
        return false
    end
    if context.scoring_name then
        return context.scoring_name == "High Card" or context.scoring_name == "Pair"
    end
    return true
end

local function get_joker_key(j)
    if type(j) ~= "table" then
        return nil
    end
    if j.config and j.config.center and j.config.center.key then
        return j.config.center.key
    end
    if j.key then
        return j.key
    end
    if j.ability and j.ability.name then
        return j.ability.name
    end
    return nil
end

local JOKER_ELEMENT_MAP = {
    j_srm_sr_hakuto = "frost",
    j_srm_sr_glacial_bridge = "frost",
    j_srm_sr_sekien = "flame",
    j_srm_sr_wildfire_engine = "flame",
    j_srm_sr_steam_vent = "flame",
    j_srm_sr_shadow = "rift",
    j_srm_sr_rift_chasm = "rift",
    j_srm_sr_aoiro = "vine",
    j_srm_sr_briar_snare = "vine",
    j_srm_sr_kaijin = "wall",
    j_srm_sr_tectonic_wall = "wall",
}

local function resolve_rightmost_element(self_card, st)
    if G and G.jokers and type(G.jokers.cards) == "table" then
        for i = #G.jokers.cards, 1, -1 do
            local j = G.jokers.cards[i]
            if j ~= self_card then
                local elem = JOKER_ELEMENT_MAP[get_joker_key(j)]
                if elem then
                    return elem
                end
            end
        end
    end
    if st and engine.is_valid_element(st.active_element) then
        return st.active_element
    end
    return nil
end

local function element_label(elem)
    if not elem or not engine.is_valid_element(elem) then
        return safe_localize("srm_status_none", "None")
    end
    return safe_localize("srm_elem_" .. elem, elem)
end

local function queue_event(fn)
    if G and G.E_MANAGER and type(G.E_MANAGER.add_event) == "function" and type(Event) == "function" then
        G.E_MANAGER:add_event(Event({
            func = function()
                fn()
                return true
            end,
        }))
    else
        fn()
    end
end

local function has_consumable_room()
    if not (G and G.consumeables and G.consumeables.cards and G.consumeables.config) then
        return false
    end
    local limit = G.consumeables.config.card_limit or 2
    local buf = (G.GAME and G.GAME.consumeable_buffer) or 0
    return (#G.consumeables.cards + buf) < limit
end

-- =========================================================================
-- ROW 0: 5 ICONIC SHATTERED REALMS HERO JOKERS
-- =========================================================================

-- 1. sr_hakuto — Hakuto, Frost Mirror (Rare): stacks Frost on Clubs/Spades; 3 stacks trigger xMult Shatter
SMODS.Joker({
    key = "sr_hakuto",
    atlas = "sr_jokers",
    pos = { x = 0, y = 0 },
    rarity = 3,
    cost = 8,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            chips_per_stack = 15,
            shatter_chips = engine.FROST_SHATTER_BASE_CHIPS,
            shatter_mult = engine.FROST_SHATTER_BASE_MULT,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, {
            chips_per_stack = 15,
            shatter_chips = engine.FROST_SHATTER_BASE_CHIPS,
            shatter_mult = engine.FROST_SHATTER_BASE_MULT,
        })
        local st = get_state()
        local scale = engine.stat_multiplier(st)
        return {
            vars = {
                st.frost_stacks or 0,
                round_int((extra.shatter_chips or engine.FROST_SHATTER_BASE_CHIPS) * scale),
                round_int((extra.shatter_mult or engine.FROST_SHATTER_BASE_MULT) * scale),
                engine.get_frost_shatter_xmult(st),
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, { chips_per_stack = 15 })
        local st = get_state()

        if context.individual and context.cardarea == G.play and context.other_card and not context.other_card.debuff then
            local is_frost = safe_is_suit(context.other_card, "Spades")
                or safe_is_suit(context.other_card, "Clubs")
            if is_frost then
                if not context.blueprint then
                    local res = engine.trigger_frost(st, 1)
                    if res.reaction == "frost_shatter" then
                        return {
                            chips = res.chips,
                            mult = res.mult,
                            xmult = res.xmult,
                            message = format_xmult_message("srm_msg_frost_shatter", "Frost Shatter!", res.xmult),
                            remove_default_message = true,
                            colour = safe_colour("CHIPS", { 0.25, 0.72, 0.96, 1 }),
                            card = effect_card(card, context),
                        }
                    end
                    return {
                        chips = res.chips,
                        colour = safe_colour("CHIPS", { 0.25, 0.72, 0.96, 1 }),
                        card = effect_card(card, context),
                    }
                end
                return {
                    chips = extra.chips_per_stack or 15,
                    colour = safe_colour("CHIPS", { 0.25, 0.72, 0.96, 1 }),
                    card = effect_card(card, context),
                }
            end
        end
        return nil
    end,
})

-- 2. sr_sekien — Sekien, Phoenix Flame (Rare): Heart/Diamond Wildfire scaling + Vine Burn + 1x Phoenix Rebirth save
SMODS.Joker({
    key = "sr_sekien",
    atlas = "sr_jokers",
    pos = { x = 1, y = 0 },
    rarity = 3,
    cost = 8,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            mult = 0,
            mult_gain = 2,
            rebirth_used = false,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { mult = 0, mult_gain = 2, rebirth_used = false })
        local st = get_state()
        local scale = engine.stat_multiplier(st)
        local used = extra.rebirth_used or st.phoenix_rebirth_used
        local rebirth_label = used
            and safe_localize("srm_status_used", "Used")
            or safe_localize("srm_status_ready", "Ready")
        return {
            vars = {
                round_int((extra.mult_gain or 2) * scale),
                extra.mult or 0,
                engine.get_vine_xmult(st),
                rebirth_label,
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, { mult = 0, mult_gain = 2, rebirth_used = false })
        local st = get_state()

        if context.individual and context.cardarea == G.play and context.other_card and not context.other_card.debuff then
            local is_flame = safe_is_suit(context.other_card, "Hearts")
                or safe_is_suit(context.other_card, "Diamonds")
            if is_flame and not context.blueprint then
                local res = engine.trigger_flame(st, 1, extra.mult_gain or 2, false)
                extra.mult = (extra.mult or 0) + (res.mult > 0 and res.mult or (extra.mult_gain or 2))
                SRM.refresh_blind_debuffs()
                return {
                    message = safe_localize("srm_msg_wildfire", "Wildfire!"),
                    colour = safe_colour("MULT", { 0.9, 0.35, 0.2, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        -- Once-per-run Phoenix Rebirth prevents a fatal game over strictly on main end_of_round evaluation.
        if context.end_of_round and context.game_over and context.main_eval and not context.blueprint then
            if not extra.rebirth_used and not st.phoenix_rebirth_used then
                extra.rebirth_used = true
                st.phoenix_rebirth_used = true
                engine.apply_mark(st, "flame", 2)
                SRM.refresh_blind_debuffs()
                return {
                    message = safe_localize("srm_msg_phoenix_rebirth", "Phoenix Rebirth!"),
                    saved = true,
                    colour = safe_colour("ORANGE", { 0.96, 0.5, 0.1, 1 }),
                    card = effect_card(card, context),
                }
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
            elseif context.blueprint and (st.marks.vine or 0) > 0 then
                result_xmult = engine.get_vine_xmult(st)
            end

            if bonus_mult > 0 or result_xmult then
                local out = {
                    card = effect_card(card, context),
                    colour = safe_colour("MULT", { 0.9, 0.35, 0.2, 1 }),
                }
                if bonus_mult > 0 then out.mult = bonus_mult end
                if result_xmult then out.xmult = result_xmult end
                if msg then
                    out.message = msg
                    out.remove_default_message = true
                end
                return out
            end
        end

        return nil
    end,
})

-- 3. sr_shadow — Shadow, Rift Stalker (Uncommon): 1-2 card High Card/Pair displacement + copies rightmost element
SMODS.Joker({
    key = "sr_shadow",
    atlas = "sr_jokers",
    pos = { x = 2, y = 0 },
    rarity = 2,
    cost = 7,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            mult_bonus = 12,
            echo_xmult = 1.5,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { mult_bonus = 12, echo_xmult = 1.5 })
        local st = get_state()
        local elem = resolve_rightmost_element(card, st)
        return {
            vars = {
                extra.mult_bonus or 12,
                extra.echo_xmult or 1.5,
                element_label(elem),
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, { mult_bonus = 12, echo_xmult = 1.5 })
        local st = get_state()

        if context.before and not context.blueprint and is_compact_displacement(context) then
            local copied = resolve_rightmost_element(card, st)
            engine.apply_mark(st, "rift", 1)
            if copied and copied ~= "rift" then
                engine.apply_mark(st, copied, 1)
                if copied == "flame" then
                    SRM.refresh_blind_debuffs()
                end
            end
            return {
                message = safe_localize("srm_msg_rift_step", "Rift Step!"),
                colour = safe_colour("PURPLE", { 0.55, 0.36, 0.96, 1 }),
                card = effect_card(card, context),
            }
        end

        if context.repetition and context.cardarea == G.play and is_final_scoring_card(context) then
            if is_compact_displacement(context) then
                return {
                    repetitions = 1,
                    message = safe_localize("srm_msg_rift_knock", "Rift Knock!"),
                    colour = safe_colour("PURPLE", { 0.55, 0.36, 0.96, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        if context.joker_main and is_compact_displacement(context) then
            local copied = resolve_rightmost_element(card, st)
            local out = {
                mult = extra.mult_bonus or 12,
                colour = safe_colour("PURPLE", { 0.55, 0.36, 0.96, 1 }),
                card = effect_card(card, context),
            }
            if copied and copied ~= "rift" then
                out.xmult = extra.echo_xmult or 1.5
                out.message = format_xmult_message("srm_msg_rift_step", "Rift Step!", out.xmult)
                out.remove_default_message = true
            end
            return out
        end

        return nil
    end,
})

-- 4. sr_aoiro — Aoiro, Briar Warden (Uncommon): grows Chips/Mult on non-debuffed low ranks (2-5) & heals +1 Discard once/round
SMODS.Joker({
    key = "sr_aoiro",
    atlas = "sr_jokers",
    pos = { x = 3, y = 0 },
    rarity = 2,
    cost = 6,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            chips_gain = 8,
            mult_gain = 1,
            chips = 0,
            mult = 0,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { chips_gain = 8, mult_gain = 1, chips = 0, mult = 0 })
        local st = get_state()
        local scale = engine.stat_multiplier(st)
        local heal_label = st.aoiro_heal_used
            and safe_localize("srm_status_used", "Used")
            or safe_localize("srm_status_ready", "Ready")
        return {
            vars = {
                round_int((extra.chips_gain or 8) * scale),
                round_int((extra.mult_gain or 1) * scale),
                extra.chips or 0,
                extra.mult or 0,
                heal_label,
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, { chips_gain = 8, mult_gain = 1, chips = 0, mult = 0 })
        local st = get_state()

        if context.before and not context.blueprint then
            local low_count = 0
            local hand = context.scoring_hand or context.full_hand or {}
            for _, c in ipairs(hand) do
                if c and not c.debuff and engine.is_low_rank(safe_card_rank_id(c)) then
                    low_count = low_count + 1
                end
            end
            local res = engine.trigger_briar_growth(st, low_count)
            if low_count > 0 then
                local scale = engine.stat_multiplier(st)
                extra.chips = (extra.chips or 0) + (low_count * round_int((extra.chips_gain or 8) * scale))
                extra.mult = (extra.mult or 0) + (low_count * round_int((extra.mult_gain or 1) * scale))
            end
            if res.guarded then
                if type(ease_discard) == "function" then
                    ease_discard(1)
                elseif G and G.GAME and G.GAME.current_round then
                    G.GAME.current_round.discards_left = (G.GAME.current_round.discards_left or 0) + 1
                end
                return {
                    message = safe_localize("srm_msg_briar_heal", "+1 Discard!"),
                    colour = safe_colour("GREEN", { 0.13, 0.77, 0.37, 1 }),
                    card = effect_card(card, context),
                }
            end
            return {
                message = safe_localize("srm_msg_vine_mark", "Vine Mark"),
                colour = safe_colour("GREEN", { 0.13, 0.77, 0.37, 1 }),
                card = effect_card(card, context),
            }
        end

        if context.joker_main then
            local chips = extra.chips or 0
            local mult = extra.mult or 0
            if chips > 0 or mult > 0 then
                return {
                    chips = chips > 0 and chips or nil,
                    mult = mult > 0 and mult or nil,
                    colour = safe_colour("GREEN", { 0.13, 0.77, 0.37, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        return nil
    end,
})

-- 5. sr_kaijin — Kaijin, Ash Alchemist (Uncommon): transmutes discarded suits into Elemental Resonance & XMult
SMODS.Joker({
    key = "sr_kaijin",
    atlas = "sr_jokers",
    pos = { x = 4, y = 0 },
    rarity = 2,
    cost = 7,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            discard_mult = 6,
            xmult_gain = 0.1,
            xmult = 1.0,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { discard_mult = 6, xmult_gain = 0.1, xmult = 1.0 })
        local st = get_state()
        return {
            vars = {
                round_int((extra.discard_mult or 6) * engine.stat_multiplier(st)),
                extra.xmult_gain or 0.1,
                extra.xmult or 1.0,
                st.rift_bonus_mult or 0,
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, { discard_mult = 6, xmult_gain = 0.1, xmult = 1.0 })
        local st = get_state()

        -- Fire once per discard action on pre_discard: transmute discarded suits into marks.
        if context.pre_discard and not context.blueprint then
            engine.trigger_rift(st, true, false)
            local distinct_suits = {}
            local suit_count = 0
            local applied_flame = false
            local cards_list = context.full_hand or (G and G.hand and G.hand.highlighted) or {}
            for _, dc in ipairs(cards_list) do
                local suit = safe_card_suit(dc)
                if suit and not distinct_suits[suit] then
                    distinct_suits[suit] = true
                    suit_count = suit_count + 1
                end
                if engine.is_flame_suit(suit) then
                    engine.apply_mark(st, "flame", 1)
                    applied_flame = true
                elseif engine.is_frost_suit(suit) then
                    engine.apply_mark(st, "frost", 1)
                end
                if safe_is_stone_or_steel(dc) then
                    engine.apply_mark(st, "wall", 1)
                elseif engine.is_low_rank(safe_card_rank_id(dc)) then
                    engine.apply_mark(st, "vine", 1)
                end
            end
            if applied_flame then
                SRM.refresh_blind_debuffs()
            end
            if suit_count >= 2 then
                extra.xmult = (extra.xmult or 1.0) + (extra.xmult_gain or 0.1)
                return {
                    message = format_xmult_message("srm_msg_ash_alchemy", "Ash Alchemy!", extra.xmult),
                    colour = safe_colour("ORANGE", { 0.9, 0.55, 0.15, 1 }),
                    card = effect_card(card, context),
                }
            end
            return {
                message = safe_localize("srm_msg_rift_charge", "Rift +Mult"),
                colour = safe_colour("ORANGE", { 0.9, 0.55, 0.15, 1 }),
                card = effect_card(card, context),
            }
        end

        if context.end_of_round and context.main_eval and not context.game_over and not context.blueprint then
            st.rift_bonus_mult = 0
            return nil
        end

        if context.joker_main then
            local payout = st.rift_bonus_mult or 0
            local xmult = extra.xmult or 1.0
            if payout > 0 and not context.blueprint then
                st.rift_bonus_mult = 0
            end
            if payout > 0 or xmult > 1 then
                return {
                    mult = payout > 0 and payout or nil,
                    xmult = xmult > 1 and xmult or nil,
                    colour = safe_colour("ORANGE", { 0.9, 0.55, 0.15, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        return nil
    end,
})

-- =========================================================================
-- ROW 1: ELEMENTAL TERRAIN & CHAIN ENGINE JOKERS
-- =========================================================================

-- 6. sr_glacial_bridge — Glacial Bridge (Common): +40 Chips per active Frost mark/stack; Straight/Flush adds Frost (stacks capped at 3)
SMODS.Joker({
    key = "sr_glacial_bridge",
    atlas = "sr_jokers",
    pos = { x = 0, y = 1 },
    rarity = 1,
    cost = 5,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            chips_per_frost = 40,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { chips_per_frost = 40 })
        local st = get_state()
        local total_frost = (st.marks.frost or 0) + (st.frost_stacks or 0)
        return {
            vars = {
                extra.chips_per_frost or 40,
                total_frost * (extra.chips_per_frost or 40),
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, { chips_per_frost = 40 })
        local st = get_state()

        if context.before and not context.blueprint then
            local ph = context.poker_hands or {}
            local is_bridge = (ph["Straight"] and next(ph["Straight"]) ~= nil)
                or (ph["Flush"] and next(ph["Flush"]) ~= nil)
                or context.scoring_name == "Straight"
                or context.scoring_name == "Flush"
                or context.scoring_name == "Straight Flush"
            if is_bridge then
                if (st.frost_stacks or 0) < 3 then
                    st.frost_stacks = (st.frost_stacks or 0) + 1
                end
                engine.apply_mark(st, "frost", 1)
                return {
                    message = safe_localize("srm_msg_frost_bridge", "Frost +1"),
                    colour = safe_colour("CHIPS", { 0.25, 0.72, 0.96, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        if context.joker_main then
            local total_frost = (st.marks.frost or 0) + (st.frost_stacks or 0)
            local chips = total_frost * (extra.chips_per_frost or 40)
            if chips > 0 then
                return {
                    chips = chips,
                    colour = safe_colour("CHIPS", { 0.25, 0.72, 0.96, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        return nil
    end,
})

-- 7. sr_wildfire_engine — Wildfire Engine (Uncommon): +3 Mult per Flame Streak; 3+ non-debuffed red suits ignite extra Flame
SMODS.Joker({
    key = "sr_wildfire_engine",
    atlas = "sr_jokers",
    pos = { x = 1, y = 1 },
    rarity = 2,
    cost = 6,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            mult_per_streak = 3,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { mult_per_streak = 3 })
        local st = get_state()
        local streak = st.flame_streak or 0
        return {
            vars = {
                extra.mult_per_streak or 3,
                streak * (extra.mult_per_streak or 3),
                streak,
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, { mult_per_streak = 3 })
        local st = get_state()

        if context.before and not context.blueprint then
            local reds = 0
            local hand = context.scoring_hand or context.full_hand or {}
            for _, c in ipairs(hand) do
                if c and not c.debuff and (safe_is_suit(c, "Hearts") or safe_is_suit(c, "Diamonds")) then
                    reds = reds + 1
                end
            end
            if reds >= 3 then
                engine.trigger_flame(st, 1, 2, false)
                SRM.refresh_blind_debuffs()
                return {
                    message = safe_localize("srm_msg_wildfire", "Wildfire!"),
                    colour = safe_colour("MULT", { 0.95, 0.35, 0.15, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        if context.joker_main then
            local mult = (st.flame_streak or 0) * (extra.mult_per_streak or 3)
            if mult > 0 then
                return {
                    mult = mult,
                    colour = safe_colour("MULT", { 0.95, 0.35, 0.15, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        return nil
    end,
})

-- 8. sr_steam_vent — Steam Vent (Uncommon): Flame+Frost marks trigger full X1.75 Steam Vent; red+black suits give mist fallback
SMODS.Joker({
    key = "sr_steam_vent",
    atlas = "sr_jokers",
    pos = { x = 2, y = 1 },
    rarity = 2,
    cost = 6,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            chips = engine.STEAM_VENT_BASE_CHIPS,
            mult = engine.STEAM_VENT_BASE_MULT,
            fallback_chips = engine.STEAM_FALLBACK_CHIPS,
            fallback_mult = engine.STEAM_FALLBACK_MULT,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, {
            chips = engine.STEAM_VENT_BASE_CHIPS,
            mult = engine.STEAM_VENT_BASE_MULT,
            fallback_chips = engine.STEAM_FALLBACK_CHIPS,
            fallback_mult = engine.STEAM_FALLBACK_MULT,
        })
        local st = get_state()
        local scale = engine.stat_multiplier(st)
        return {
            vars = {
                round_int((extra.chips or engine.STEAM_VENT_BASE_CHIPS) * scale),
                round_int((extra.mult or engine.STEAM_VENT_BASE_MULT) * scale),
                engine.get_steam_vent_xmult(st),
                round_int((extra.fallback_chips or engine.STEAM_FALLBACK_CHIPS) * scale),
                round_int((extra.fallback_mult or engine.STEAM_FALLBACK_MULT) * scale),
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, {
            fallback_chips = engine.STEAM_FALLBACK_CHIPS,
            fallback_mult = engine.STEAM_FALLBACK_MULT,
        })
        local st = get_state()

        if context.joker_main then
            local has_marks = (st.marks.flame or 0) > 0 and (st.marks.frost or 0) > 0
            if has_marks then
                if not context.blueprint then
                    local res = engine.trigger_steam_vent(st, true)
                    return {
                        chips = res.chips,
                        mult = res.mult,
                        xmult = res.xmult,
                        message = format_xmult_message("srm_msg_steam_vent", "Steam Vent!", res.xmult),
                        remove_default_message = true,
                        colour = safe_colour("CHIPS", { 0.5, 0.85, 0.98, 1 }),
                        card = effect_card(card, context),
                    }
                else
                    local scale = engine.stat_multiplier(st)
                    local xm = engine.get_steam_vent_xmult(st)
                    return {
                        chips = round_int(engine.STEAM_VENT_BASE_CHIPS * scale),
                        mult = round_int(engine.STEAM_VENT_BASE_MULT * scale),
                        xmult = xm,
                        colour = safe_colour("CHIPS", { 0.5, 0.85, 0.98, 1 }),
                        card = effect_card(card, context),
                    }
                end
            end

            -- Toned-down mist synergy when non-debuffed red & black suits score together without both marks.
            local has_red, has_black = false, false
            local hand = context.scoring_hand or context.full_hand or {}
            for _, c in ipairs(hand) do
                if c and not c.debuff then
                    if safe_is_suit(c, "Hearts") or safe_is_suit(c, "Diamonds") then
                        has_red = true
                    elseif safe_is_suit(c, "Spades") or safe_is_suit(c, "Clubs") then
                        has_black = true
                    end
                end
            end
            if has_red and has_black then
                local scale = engine.stat_multiplier(st)
                return {
                    chips = round_int((extra.fallback_chips or engine.STEAM_FALLBACK_CHIPS) * scale),
                    mult = round_int((extra.fallback_mult or engine.STEAM_FALLBACK_MULT) * scale),
                    colour = safe_colour("CHIPS", { 0.5, 0.85, 0.98, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        return nil
    end,
})

-- 9. sr_tectonic_wall — Tectonic Wall (Common): Discard Bastion Chips + non-debuffed Stone/Steel High-Ground X1.25 Mult
SMODS.Joker({
    key = "sr_tectonic_wall",
    atlas = "sr_jokers",
    pos = { x = 3, y = 1 },
    rarity = 1,
    cost = 5,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            chips_per_discard = engine.WALL_CHIPS_PER_DISCARD,
            shield_chips = engine.WALL_FINAL_HAND_SHIELD_CHIPS,
            highground_xmult = engine.WALL_HIGHGROUND_XMULT,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, {
            chips_per_discard = engine.WALL_CHIPS_PER_DISCARD,
            shield_chips = engine.WALL_FINAL_HAND_SHIELD_CHIPS,
            highground_xmult = engine.WALL_HIGHGROUND_XMULT,
        })
        local st = get_state()
        local scale = engine.stat_multiplier(st)
        local per_discard = round_int((extra.chips_per_discard or engine.WALL_CHIPS_PER_DISCARD) * scale)
        local shield = round_int((extra.shield_chips or engine.WALL_FINAL_HAND_SHIELD_CHIPS) * scale)
        local current_chips = safe_discards_left() * per_discard
        local shield_label = st.wall_guard_used
            and safe_localize("srm_status_used", "Used")
            or safe_localize("srm_status_ready", "Ready")
        return {
            vars = {
                per_discard,
                current_chips,
                shield,
                extra.highground_xmult or engine.WALL_HIGHGROUND_XMULT,
                shield_label,
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, {
            chips_per_discard = engine.WALL_CHIPS_PER_DISCARD,
            shield_chips = engine.WALL_FINAL_HAND_SHIELD_CHIPS,
            highground_xmult = engine.WALL_HIGHGROUND_XMULT,
        })
        local st = get_state()

        -- High-ground +25% XMult on non-debuffed Stone or Steel cards scored or held in hand.
        if context.individual and context.other_card and not context.other_card.debuff
            and (context.cardarea == G.play or (context.cardarea == G.hand and not context.end_of_round))
            and safe_is_stone_or_steel(context.other_card)
        then
            if not context.blueprint then
                engine.apply_mark(st, "wall", 1)
            end
            local hg = extra.highground_xmult or engine.WALL_HIGHGROUND_XMULT
            return {
                xmult = hg,
                message = format_xmult_message("srm_msg_highground", "High Ground!", hg),
                remove_default_message = true,
                colour = safe_colour("GOLD", { 0.85, 0.55, 0.1, 1 }),
                card = effect_card(card, context),
            }
        end

        if context.joker_main then
            local discards = safe_discards_left()
            local is_final = is_final_hand_of_round()
            if not context.blueprint then
                local res = engine.trigger_wall(st, discards, is_final)
                if res.chips and res.chips > 0 then
                    local msg_key = res.guarded and "srm_msg_wall_shield" or "srm_msg_wall_bastion"
                    local msg_fallback = res.guarded and "Bastion Shield!" or "Bastion!"
                    return {
                        chips = res.chips,
                        message = safe_localize(msg_key, msg_fallback),
                        colour = safe_colour("CHIPS", { 0.85, 0.47, 0.02, 1 }),
                        card = effect_card(card, context),
                    }
                end
            else
                local scale = engine.stat_multiplier(st)
                local bp_chips = round_int(discards * (extra.chips_per_discard or engine.WALL_CHIPS_PER_DISCARD) * scale)
                if is_final and not st.wall_guard_used then
                    bp_chips = bp_chips + round_int((extra.shield_chips or engine.WALL_FINAL_HAND_SHIELD_CHIPS) * scale)
                end
                if bp_chips > 0 then
                    return {
                        chips = bp_chips,
                        colour = safe_colour("CHIPS", { 0.85, 0.47, 0.02, 1 }),
                        card = effect_card(card, context),
                    }
                end
            end
        end

        return nil
    end,
})

-- 10. sr_rift_chasm — Rift Chasm (Rare): gains +X0.35 Mult permanently for every card destroyed this run
SMODS.Joker({
    key = "sr_rift_chasm",
    atlas = "sr_jokers",
    pos = { x = 4, y = 1 },
    rarity = 3,
    cost = 8,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            xmult_gain = 0.35,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { xmult_gain = 0.35 })
        local st = get_state()
        local xmult = 1 + (extra.xmult_gain or 0.35) * (st.destroyed_cards or 0)
        return {
            vars = {
                extra.xmult_gain or 0.35,
                xmult,
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, { xmult_gain = 0.35 })
        local st = get_state()

        if context.remove_playing_cards and not context.blueprint then
            -- Deduplicated recording ensures destroyed_cards is incremented exactly once
            -- regardless of whether sr_rift_chasm or mod.calculate runs first.
            SRM.record_remove_context(context)
            local removed = type(context.removed) == "table" and #context.removed or 0
            if removed > 0 then
                local xmult = 1 + (extra.xmult_gain or 0.35) * (st.destroyed_cards or 0)
                return {
                    message = format_xmult_message("srm_msg_rift_chasm", "Rift Chasm!", xmult),
                    colour = safe_colour("PURPLE", { 0.6, 0.3, 0.95, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        if context.joker_main then
            local xmult = 1 + (extra.xmult_gain or 0.35) * (st.destroyed_cards or 0)
            if xmult > 1 then
                return {
                    xmult = xmult,
                    colour = safe_colour("PURPLE", { 0.6, 0.3, 0.95, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        return nil
    end,
})

-- =========================================================================
-- ROW 2: CONDUIT, LEGENDARY TREE, SNARE, ECLIPSE & ASTRAL FORGE
-- =========================================================================

-- 11. sr_starlight_conduit — Starlight Conduit (Rare): retriggers non-debuffed scored cards matching active chain element
SMODS.Joker({
    key = "sr_starlight_conduit",
    atlas = "sr_jokers",
    pos = { x = 0, y = 2 },
    rarity = 3,
    cost = 8,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            retriggers = 1,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { retriggers = 1 })
        local st = get_state()
        return {
            vars = {
                extra.retriggers or 1,
                element_label(st.active_element),
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, { retriggers = 1 })
        local st = get_state()

        if context.repetition and context.cardarea == G.play and context.other_card
            and not context.other_card.debuff and st.active_element
        then
            local matches = engine.card_matches_element(
                st.active_element,
                safe_card_suit(context.other_card),
                safe_card_rank_id(context.other_card),
                safe_is_stone_or_steel(context.other_card),
                is_final_scoring_card(context)
            )
            if matches then
                return {
                    repetitions = extra.retriggers or 1,
                    message = safe_localize("srm_msg_starlight_echo", "Starlight!"),
                    colour = safe_colour("GOLD", { 0.96, 0.8, 0.25, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        return nil
    end,
})

-- 12. sr_tree — Shattered Realms Tree (LEGENDARY): escalates XMult per unique reaction triggered this run + round
SMODS.Joker({
    key = "sr_tree",
    atlas = "sr_jokers",
    pos = { x = 1, y = 2 },
    rarity = 4,
    cost = 20,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = false,
    config = {
        extra = {
            xmult_per_run = 0.5,
            xmult_per_round = 0.25,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { xmult_per_run = 0.5, xmult_per_round = 0.25 })
        local st = get_state()
        local run_count = engine.distinct_run_reaction_count(st)
        local round_count = engine.distinct_reaction_count(st)
        local current_xmult = engine.get_tree_xmult(st, extra.xmult_per_run, extra.xmult_per_round)
        return {
            vars = {
                extra.xmult_per_run or 0.5,
                extra.xmult_per_round or 0.25,
                current_xmult,
                run_count,
                round_count,
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, { xmult_per_run = 0.5, xmult_per_round = 0.25 })
        local st = get_state()

        if context.joker_main then
            local xmult = engine.get_tree_xmult(st, extra.xmult_per_run, extra.xmult_per_round)
            if xmult > 1 then
                return {
                    xmult = xmult,
                    message = format_xmult_message("srm_msg_tree_resonance", "Resonance!", xmult),
                    remove_default_message = true,
                    colour = safe_colour("GOLD", { 0.92, 0.72, 0.2, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        return nil
    end,
})

-- 13. sr_briar_snare — Briar Snare (Common): <= 3-card hands gain +Chips/+Mult (Crucible scaled); Vine adds +Mult per held card
SMODS.Joker({
    key = "sr_briar_snare",
    atlas = "sr_jokers",
    pos = { x = 2, y = 2 },
    rarity = 1,
    cost = 4,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            max_cards = 3,
            chips = 50,
            mult = 8,
            hand_mult = 2,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { max_cards = 3, chips = 50, mult = 8, hand_mult = 2 })
        local scale = engine.stat_multiplier(get_state())
        return {
            vars = {
                extra.max_cards or 3,
                round_int((extra.chips or 50) * scale),
                round_int((extra.mult or 8) * scale),
                round_int((extra.hand_mult or 2) * scale),
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, { max_cards = 3, chips = 50, mult = 8, hand_mult = 2 })
        local st = get_state()

        if context.joker_main then
            local played = 0
            if type(context.full_hand) == "table" then
                played = #context.full_hand
            elseif type(context.scoring_hand) == "table" then
                played = #context.scoring_hand
            end
            local scale = engine.stat_multiplier(st)
            local chips = 0
            local mult = 0
            if played > 0 and played <= (extra.max_cards or 3) then
                if not context.blueprint then
                    local res = engine.trigger_vine(st, played)
                    chips = res.chips > 0 and res.chips or round_int((extra.chips or 50) * scale)
                else
                    chips = round_int((extra.chips or 50) * scale)
                end
                mult = round_int((extra.mult or 8) * scale)
            end
            if (st.marks.vine or 0) > 0 and G and G.hand and type(G.hand.cards) == "table" then
                mult = mult + (#G.hand.cards * round_int((extra.hand_mult or 2) * scale))
            end
            if chips > 0 or mult > 0 then
                return {
                    chips = chips > 0 and chips or nil,
                    mult = mult > 0 and mult or nil,
                    colour = safe_colour("GREEN", { 0.13, 0.77, 0.37, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        return nil
    end,
})

-- 14. sr_eclipse_catalyst — Eclipse Catalyst (Rare): X2.0 / X2.5 Mult when 2+ / 3+ distinct marks are active
SMODS.Joker({
    key = "sr_eclipse_catalyst",
    atlas = "sr_jokers",
    pos = { x = 3, y = 2 },
    rarity = 3,
    cost = 8,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {},
    },
    loc_vars = function(self, info_queue, card)
        local st = get_state()
        return {
            vars = {
                engine.get_eclipse_xmult(st, 2),
                engine.get_eclipse_xmult(st, 3),
                engine.distinct_mark_count(st),
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local st = get_state()

        if context.joker_main then
            local distinct = engine.distinct_mark_count(st)
            if distinct >= 2 then
                local xmult
                if not context.blueprint then
                    local res = engine.trigger_eclipse(st)
                    xmult = res.xmult
                else
                    xmult = engine.get_eclipse_xmult(st, distinct)
                end
                if xmult and xmult > 1 then
                    return {
                        xmult = xmult,
                        message = format_xmult_message("srm_msg_eclipse", "Eclipse!", xmult),
                        remove_default_message = true,
                        colour = safe_colour("PURPLE", { 0.65, 0.35, 0.95, 1 }),
                        card = effect_card(card, context),
                    }
                end
            end
        end

        return nil
    end,
})

-- 15. sr_astral_forge — Astral Forge (Uncommon): +20 Chips per Astral used; forges 1 Astral at round end if room
SMODS.Joker({
    key = "sr_astral_forge",
    atlas = "sr_jokers",
    pos = { x = 4, y = 2 },
    rarity = 2,
    cost = 6,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            chips_per_astral = 20,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = get_extra(card, { chips_per_astral = 20 })
        local st = get_state()
        local chips = (st.astral_used or 0) * (extra.chips_per_astral or 20)
        return {
            vars = {
                extra.chips_per_astral or 20,
                chips,
            },
        }
    end,
    calculate = function(self, card, context)
        if not context then return nil end
        local extra = get_extra(card, { chips_per_astral = 20 })
        local st = get_state()

        if context.joker_main then
            local chips = (st.astral_used or 0) * (extra.chips_per_astral or 20)
            if chips > 0 then
                return {
                    chips = chips,
                    colour = safe_colour("GOLD", { 0.95, 0.72, 0.2, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        if context.end_of_round and context.main_eval and not context.game_over and not context.blueprint then
            if engine.distinct_reaction_count(st) >= 1 and has_consumable_room() then
                if G and G.GAME then
                    G.GAME.consumeable_buffer = (G.GAME.consumeable_buffer or 0) + 1
                end
                queue_event(function()
                    if SMODS and type(SMODS.add_card) == "function" then
                        SMODS.add_card({
                            set = "srm_Astral",
                            area = G.consumeables,
                        })
                    end
                    if G and G.GAME then
                        G.GAME.consumeable_buffer = math.max(0, (G.GAME.consumeable_buffer or 1) - 1)
                    end
                end)
                return {
                    message = safe_localize("srm_msg_astral_forged", "+1 Astral!"),
                    colour = safe_colour("GOLD", { 0.95, 0.72, 0.2, 1 }),
                    card = effect_card(card, context),
                }
            end
        end

        return nil
    end,
})

return {
    keys = {
        "j_srm_sr_hakuto",
        "j_srm_sr_sekien",
        "j_srm_sr_shadow",
        "j_srm_sr_aoiro",
        "j_srm_sr_kaijin",
        "j_srm_sr_glacial_bridge",
        "j_srm_sr_wildfire_engine",
        "j_srm_sr_steam_vent",
        "j_srm_sr_tectonic_wall",
        "j_srm_sr_rift_chasm",
        "j_srm_sr_starlight_conduit",
        "j_srm_sr_tree",
        "j_srm_sr_briar_snare",
        "j_srm_sr_eclipse_catalyst",
        "j_srm_sr_astral_forge",
    },
}
