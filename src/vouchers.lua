-- 4 Elemental Vouchers (2 tiered pairs) for Shattered Realms: Elemental Chains v1.0.0.
-- Lua 5.1 / LuaJIT compatible, Steamodded v1.0.0~BETA conventions.

local mod = SMODS.current_mod
local SRM = mod.SRM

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

-- Pair 1 Tier 1: sr_astrolabe_lens — +1 consumable slot & 2x Astral shop frequency
SMODS.Voucher({
    key = "sr_astrolabe_lens",
    atlas = "sr_vouchers",
    pos = { x = 0, y = 0 },
    cost = 10,
    unlocked = true,
    discovered = true,
    config = {
        extra = {
            slot_bonus = 1,
            rate_mult = 2,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = (card and card.ability and card.ability.extra) or self.config.extra
        return { vars = { extra.slot_bonus or 1, extra.rate_mult or 2 } }
    end,
    redeem = function(self, card)
        local st = SRM.get_state()
        local extra = (card and card.ability and card.ability.extra) or self.config.extra
        st.vouchers.astrolabe_lens = true
        queue_event(function()
            if G and G.consumeables and G.consumeables.config then
                G.consumeables.config.card_limit = (G.consumeables.config.card_limit or 2) + (extra.slot_bonus or 1)
            end
            if G and G.GAME then
                G.GAME.srm_astral_rate = (G.GAME.srm_astral_rate or 1.5) * (extra.rate_mult or 2)
            end
        end)
    end,
})

-- Pair 1 Tier 2: sr_celestial_observatory — On Blind start, forge 1 Astral card (if room) & prime 1 mark
SMODS.Voucher({
    key = "sr_celestial_observatory",
    atlas = "sr_vouchers",
    pos = { x = 1, y = 0 },
    cost = 10,
    unlocked = true,
    discovered = true,
    requires = { "v_srm_sr_astrolabe_lens" },
    config = {
        extra = {
            astral_cards = 1,
            marks = 1,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = (card and card.ability and card.ability.extra) or self.config.extra
        return { vars = { extra.astral_cards or 1, extra.marks or 1 } }
    end,
    redeem = function(self, card)
        local st = SRM.get_state()
        st.vouchers.celestial_observatory = true
    end,
})

-- Pair 2 Tier 1: sr_elemental_crucible — +25% Chips/Mult and +X0.25 XMult on all Elemental Reactions
SMODS.Voucher({
    key = "sr_elemental_crucible",
    atlas = "sr_vouchers",
    pos = { x = 2, y = 0 },
    cost = 10,
    unlocked = true,
    discovered = true,
    config = {
        extra = {
            stat_pct = 25,
            xmult_bonus = 0.25,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = (card and card.ability and card.ability.extra) or self.config.extra
        return { vars = { extra.stat_pct or 25, extra.xmult_bonus or 0.25 } }
    end,
    redeem = function(self, card)
        local st = SRM.get_state()
        st.vouchers.elemental_crucible = true
    end,
})

-- Pair 2 Tier 2: sr_catalyst_nexus — First mark consumed per round echoes free; +X0.5 Tree & Eclipse XMult
SMODS.Voucher({
    key = "sr_catalyst_nexus",
    atlas = "sr_vouchers",
    pos = { x = 3, y = 0 },
    cost = 10,
    unlocked = true,
    discovered = true,
    requires = { "v_srm_sr_elemental_crucible" },
    config = {
        extra = {
            echo_count = 1,
            tree_xmult_bonus = 0.5,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra = (card and card.ability and card.ability.extra) or self.config.extra
        return { vars = { extra.echo_count or 1, extra.tree_xmult_bonus or 0.5 } }
    end,
    redeem = function(self, card)
        local st = SRM.get_state()
        st.vouchers.catalyst_nexus = true
    end,
})

return {
    keys = {
        "v_srm_sr_astrolabe_lens",
        "v_srm_sr_celestial_observatory",
        "v_srm_sr_elemental_crucible",
        "v_srm_sr_catalyst_nexus",
    },
}
