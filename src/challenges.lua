-- 5 Curated Challenges for Shattered Realms: Elemental Chains v1.0.0.
-- Lua 5.1 / LuaJIT compatible, Steamodded v1.0.0~BETA conventions.
-- Note: Balatro / SMODS requires the exact spelling `consumeables`.

-- 1. sr_frozen_bridge — Tight-hand Hakuto + Glacial Bridge Frost Shatter trial
SMODS.Challenge({
    key = "sr_frozen_bridge",
    rules = {
        custom = {
            { id = "srm_frozen_bridge" },
        },
        modifiers = {
            { id = "hands", value = 3 },
            { id = "discards", value = 3 },
            { id = "hand_size", value = 7 },
            { id = "dollars", value = 6 },
        },
    },
    jokers = {
        { id = "j_srm_sr_hakuto", eternal = true },
        { id = "j_srm_sr_glacial_bridge" },
    },
    consumeables = {
        { id = "c_srm_sr_frost_seal" },
    },
    vouchers = {},
    restrictions = {
        banned_cards = {},
        banned_tags = {},
        banned_other = {},
    },
})

-- 2. sr_wildfire_chain — Sekien + Aoiro + Wildfire Engine Vine Burn combo trial
SMODS.Challenge({
    key = "sr_wildfire_chain",
    rules = {
        custom = {
            { id = "srm_wildfire_chain" },
        },
        modifiers = {
            { id = "hands", value = 4 },
            { id = "discards", value = 3 },
            { id = "dollars", value = 4 },
        },
    },
    jokers = {
        { id = "j_srm_sr_sekien", eternal = true },
        { id = "j_srm_sr_aoiro", eternal = true },
        { id = "j_srm_sr_wildfire_engine" },
    },
    consumeables = {
        { id = "c_srm_sr_wildfire_scroll" },
    },
    vouchers = {
        { id = "v_srm_sr_elemental_crucible" },
    },
    restrictions = {
        banned_cards = {},
        banned_tags = {},
        banned_other = {},
    },
})

-- 3. sr_rift_architect — Shadow + Rift Chasm compact deck-thinning trial
SMODS.Challenge({
    key = "sr_rift_architect",
    rules = {
        custom = {
            { id = "srm_rift_architect" },
        },
        modifiers = {
            { id = "hands", value = 4 },
            { id = "discards", value = 4 },
            { id = "dollars", value = 6 },
        },
    },
    jokers = {
        { id = "j_srm_sr_shadow", eternal = true },
        { id = "j_srm_sr_rift_chasm", eternal = true },
    },
    consumeables = {
        { id = "c_srm_sr_rift_shift" },
        { id = "c_srm_sr_rift_shift" },
    },
    vouchers = {},
    restrictions = {
        banned_cards = {},
        banned_tags = {},
        banned_other = {},
    },
})

-- 4. sr_five_heroes — All 5 Iconic Shattered Realms Heroes united in a 5-slot squad
SMODS.Challenge({
    key = "sr_five_heroes",
    rules = {
        custom = {
            { id = "srm_five_heroes" },
        },
        modifiers = {
            { id = "hands", value = 3 },
            { id = "discards", value = 3 },
            { id = "joker_slots", value = 5 },
            { id = "dollars", value = 0 },
        },
    },
    jokers = {
        { id = "j_srm_sr_hakuto" },
        { id = "j_srm_sr_sekien" },
        { id = "j_srm_sr_shadow" },
        { id = "j_srm_sr_aoiro" },
        { id = "j_srm_sr_kaijin" },
    },
    consumeables = {},
    vouchers = {},
    restrictions = {
        banned_cards = {},
        banned_tags = {},
        banned_other = {},
    },
})

-- 5. sr_colossus_gauntlet — Legendary Shattered Realms Tree multi-reaction endgame gauntlet
SMODS.Challenge({
    key = "sr_colossus_gauntlet",
    rules = {
        custom = {
            { id = "srm_colossus_gauntlet" },
        },
        modifiers = {
            { id = "hands", value = 3 },
            { id = "discards", value = 2 },
            { id = "dollars", value = 4 },
        },
    },
    jokers = {
        { id = "j_srm_sr_tree", eternal = true },
        { id = "j_srm_sr_tectonic_wall" },
        { id = "j_srm_sr_steam_vent" },
    },
    consumeables = {
        { id = "c_srm_sr_world_tree_seed" },
    },
    vouchers = {
        { id = "v_srm_sr_astrolabe_lens" },
    },
    restrictions = {
        banned_cards = {},
        banned_tags = {},
        banned_other = {},
    },
})

return {
    keys = {
        "c_srm_sr_frozen_bridge",
        "c_srm_sr_wildfire_chain",
        "c_srm_sr_rift_architect",
        "c_srm_sr_five_heroes",
        "c_srm_sr_colossus_gauntlet",
    },
}
