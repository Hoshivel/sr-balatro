-- Elemental Challenges for Shattered Realms: Elemental Chains.
-- Lua 5.1 / LuaJIT compatible, Steamodded v1.0.0~BETA conventions.

-- 1. sr_chain_trial — Flame + Vine eternal synergy challenge
SMODS.Challenge({
    key = "sr_chain_trial",
    rules = {
        custom = {
            { id = "srm_chain_trial" },
        },
        modifiers = {
            { id = "hands", value = 4 },
            { id = "discards", value = 4 },
            { id = "dollars", value = 4 },
        },
    },
    jokers = {
        { id = "j_srm_sr_flame", eternal = true },
        { id = "j_srm_sr_vine", eternal = true },
    },
    restrictions = {
        banned_cards = {},
        banned_tags = {},
        banned_other = {},
    },
})

-- 2. sr_glass_bridge — Tight-hand Frost + Rift survival challenge
SMODS.Challenge({
    key = "sr_glass_bridge",
    rules = {
        custom = {
            { id = "srm_glass_bridge" },
        },
        modifiers = {
            { id = "hands", value = 3 },
            { id = "discards", value = 3 },
            { id = "hand_size", value = 7 },
            { id = "dollars", value = 8 },
        },
    },
    jokers = {
        { id = "j_srm_sr_frost" },
        { id = "j_srm_sr_rift" },
    },
    restrictions = {
        banned_cards = {},
        banned_tags = {},
        banned_other = {},
    },
})

return {
    keys = {
        "c_srm_sr_chain_trial",
        "c_srm_sr_glass_bridge",
    },
}
