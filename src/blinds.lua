-- 3 Elemental Boss Blinds for Shattered Realms: Elemental Chains v1.0.0.
-- Uses ANIMATION_ATLAS sr_blinds (34x34, 21 frames per row).
-- Strictly obeys Steamodded v1.0.0~BETA Blind contracts:
--   * loc_vars(self) and collection_loc_vars(self) take ONLY (self)
--   * debuff_hand(..., check) NEVER mutates state when check is truthy
--   * disable(self) and defeat(self) NEVER double-undo set_blind(self)
--   * modify_hand returns (mult, hand_chips, modified_bool)

local mod = SMODS.current_mod
local SRM = mod.SRM
local engine = SRM.engine

local function hex_safe(str, fallback)
    if type(HEX) == "function" then
        local ok, col = pcall(HEX, str)
        if ok and col then
            return col
        end
    end
    return fallback
end

local function is_blind_disabled()
    return G and G.GAME and G.GAME.blind and G.GAME.blind.disabled == true
end

local function safe_is_face(card_obj)
    if not card_obj then return false end
    if type(card_obj.is_face) == "function" then
        local ok, res = pcall(card_obj.is_face, card_obj, true)
        if ok then return res and true or false end
    end
    if card_obj.base and type(card_obj.base.id) == "number" then
        return card_obj.base.id >= 11 and card_obj.base.id <= 13
    end
    return false
end

local function cleanup_blind_flag(flag_name)
    local st = SRM.get_state()
    if st.boss_state and st.boss_state[flag_name] then
        st.boss_state[flag_name] = false
        return true
    end
    return false
end

-- 1. bl_srm_sr_star_colossus (Row 0, Showdown Boss Blind)
-- Halves base Chips & Mult UNLESS at least 1 Elemental Reaction has triggered this round.
SMODS.Blind({
    key = "sr_star_colossus",
    atlas = "sr_blinds",
    pos = { x = 0, y = 0 },
    dollars = 8,
    mult = 2,
    discovered = true,
    boss = { showdown = true },
    boss_colour = hex_safe("D97706", { 0.85, 0.47, 0.02, 1 }),
    loc_vars = function(self)
        return { vars = { 1 } }
    end,
    collection_loc_vars = function(self)
        return { vars = { 1 } }
    end,
    set_blind = function(self)
        local st = SRM.get_state()
        st.boss_state.colossus_active = true
        st.boss_state.colossus_phase = 0
    end,
    modify_hand = function(self, cards, poker_hands, text, mult, hand_chips)
        if is_blind_disabled() then
            return mult, hand_chips, false
        end
        local st = SRM.get_state()
        if engine.distinct_reaction_count(st) >= 1 then
            return mult, hand_chips, false
        end
        local new_mult = math.max(1, math.floor(mult * 0.5))
        local new_chips = math.max(1, math.floor(hand_chips * 0.5))
        return new_mult, new_chips, true
    end,
    press_play = function(self)
        if is_blind_disabled() then return end
        local st = SRM.get_state()
        st.boss_state.colossus_phase = (st.boss_state.colossus_phase or 0) + 1
    end,
    disable = function(self)
        cleanup_blind_flag("colossus_active")
    end,
    defeat = function(self)
        cleanup_blind_flag("colossus_active")
    end,
})

-- 2. bl_srm_sr_permafrost_sovereign (Row 1, Ante 2+ Boss Blind)
-- All Face Cards are debuffed until a Flame mark thaws the field (fair counterplay: Flame or numbered cards).
SMODS.Blind({
    key = "sr_permafrost_sovereign",
    atlas = "sr_blinds",
    pos = { x = 0, y = 1 },
    dollars = 5,
    mult = 2,
    discovered = true,
    boss = { min = 2, max = 10 },
    boss_colour = hex_safe("0284C7", { 0.01, 0.52, 0.78, 1 }),
    loc_vars = function(self)
        return { vars = {} }
    end,
    collection_loc_vars = function(self)
        return { vars = {} }
    end,
    set_blind = function(self)
        local st = SRM.get_state()
        st.boss_state.permafrost_active = true
    end,
    recalc_debuff = function(self, card, from_blind)
        if not card or (G and card.area == G.jokers) then
            return false
        end
        if is_blind_disabled() then
            return false
        end
        local st = SRM.get_state()
        if (st.marks.flame or 0) > 0 then
            return false
        end
        return safe_is_face(card)
    end,
    calculate = function(self, blind, context)
        if not context or is_blind_disabled() then
            return nil
        end
        if context.before or context.individual or context.pre_discard or context.using_consumeable then
            local st = SRM.get_state()
            if (st.marks.flame or 0) > 0 then
                SRM.refresh_blind_debuffs()
            end
        end
        return nil
    end,
    disable = function(self)
        cleanup_blind_flag("permafrost_active")
    end,
    defeat = function(self)
        cleanup_blind_flag("permafrost_active")
    end,
})

-- 3. bl_srm_sr_eclipse_warden (Row 2, Ante 3+ Boss Blind)
-- Hands with 4+ cards lose 25% base Mult unless a Rift or Vine mark is active; drains 1 mark after every 2nd hand.
SMODS.Blind({
    key = "sr_eclipse_warden",
    atlas = "sr_blinds",
    pos = { x = 0, y = 2 },
    dollars = 5,
    mult = 2,
    discovered = true,
    boss = { min = 3, max = 10 },
    boss_colour = hex_safe("6D28D9", { 0.43, 0.16, 0.85, 1 }),
    loc_vars = function(self)
        return { vars = { 4, 25 } }
    end,
    collection_loc_vars = function(self)
        return { vars = { 4, 25 } }
    end,
    set_blind = function(self)
        local st = SRM.get_state()
        st.boss_state.eclipse_active = true
        st.boss_state.eclipse_hands = 0
    end,
    debuff_hand = function(self, cards, hand, handname, check)
        -- Pure predicate: never mutates state (especially when check is truthy).
        return false
    end,
    modify_hand = function(self, cards, poker_hands, text, mult, hand_chips)
        if is_blind_disabled() then
            return mult, hand_chips, false
        end
        local count = type(cards) == "table" and #cards or 0
        local st = SRM.get_state()
        if count >= 4 and (st.marks.rift or 0) <= 0 and (st.marks.vine or 0) <= 0 then
            local reduced = math.max(1, math.floor(mult * 0.75))
            return reduced, hand_chips, true
        end
        return mult, hand_chips, false
    end,
    press_play = function(self)
        if is_blind_disabled() then return end
        local st = SRM.get_state()
        st.boss_state.eclipse_hands = (st.boss_state.eclipse_hands or 0) + 1
        if st.boss_state.eclipse_hands % 2 == 0 then
            local target = engine.peek_rift_target(st, false)
            if target then
                st.marks[target] = math.max(0, (st.marks[target] or 0) - 1)
            end
        end
    end,
    disable = function(self)
        if cleanup_blind_flag("eclipse_active") then
            local st = SRM.get_state()
            st.boss_state.eclipse_hands = 0
        end
    end,
    defeat = function(self)
        if cleanup_blind_flag("eclipse_active") then
            local st = SRM.get_state()
            st.boss_state.eclipse_hands = 0
        end
    end,
})

return {
    keys = {
        "bl_srm_sr_star_colossus",
        "bl_srm_sr_permafrost_sovereign",
        "bl_srm_sr_eclipse_warden",
    },
}
