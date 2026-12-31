-- 5 Elemental Realm Decks for Shattered Realms: Elemental Chains v1.0.0.
-- Lua 5.1 / LuaJIT compatible, Steamodded v1.0.0~BETA conventions.

local mod = SMODS.current_mod
local SRM = mod.SRM
local engine = SRM.engine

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

local function add_starting_joker(joker_key)
    if not (G and G.jokers) then
        return false
    end
    local limit = (G.jokers.config and G.jokers.config.card_limit) or 5
    local count = (G.jokers.cards and #G.jokers.cards) or 0
    if count >= limit then
        return false
    end

    if SMODS and type(SMODS.add_card) == "function" then
        SMODS.add_card({
            set = "Joker",
            area = G.jokers,
            key = joker_key,
            no_edition = true,
        })
        return true
    end

    if type(create_card) == "function" and type(G.jokers.emplace) == "function" then
        local card = create_card("Joker", G.jokers, nil, nil, nil, nil, joker_key, "srm_deck")
        if card then
            if type(card.add_to_deck) == "function" then
                card:add_to_deck()
            end
            G.jokers:emplace(card)
            return true
        end
    end
    return false
end

local function add_starting_consumable(cons_key)
    if not (G and G.consumeables) then
        return false
    end
    local limit = (G.consumeables.config and G.consumeables.config.card_limit) or 2
    local count = (G.consumeables.cards and #G.consumeables.cards) or 0
    if count >= limit then
        return false
    end
    if SMODS and type(SMODS.add_card) == "function" then
        SMODS.add_card({
            set = "srm_Astral",
            area = G.consumeables,
            key = cons_key,
        })
        return true
    end
    return false
end

-- 1. sr_astrolabe — Astrolabe Deck (+1 discard, +$4, starts with Aoiro & Briar Bind)
SMODS.Back({
    key = "sr_astrolabe",
    atlas = "sr_decks",
    pos = { x = 0, y = 0 },
    unlocked = true,
    discovered = true,
    config = {
        discards = 1,
        dollars = 4,
    },
    loc_vars = function(self, info_queue, back)
        return { vars = { self.config.discards, self.config.dollars } }
    end,
    apply = function(self, back)
        queue_event(function()
            add_starting_joker("j_srm_sr_aoiro")
            add_starting_consumable("c_srm_sr_briar_bind")
        end)
    end,
})

-- 2. sr_glacial_mirror — Glacial Mirror Deck (+1 hand, primed with 2 Frost stacks & Frost Seal)
SMODS.Back({
    key = "sr_glacial_mirror",
    atlas = "sr_decks",
    pos = { x = 1, y = 0 },
    unlocked = true,
    discovered = true,
    config = {
        hands = 1,
    },
    loc_vars = function(self, info_queue, back)
        return { vars = { self.config.hands } }
    end,
    apply = function(self, back)
        SRM.prime_deck_state("b_srm_sr_glacial_mirror", SRM.get_state())
        queue_event(function()
            add_starting_consumable("c_srm_sr_frost_seal")
        end)
    end,
})

-- 3. sr_wildfire_forge — Wildfire Forge Deck (+$6, primed Flame Streak 2 & Elemental Crucible voucher)
SMODS.Back({
    key = "sr_wildfire_forge",
    atlas = "sr_decks",
    pos = { x = 2, y = 0 },
    unlocked = true,
    discovered = true,
    config = {
        dollars = 6,
        vouchers = { "v_srm_sr_elemental_crucible" },
    },
    loc_vars = function(self, info_queue, back)
        return { vars = { self.config.dollars } }
    end,
    apply = function(self, back)
        SRM.prime_deck_state("b_srm_sr_wildfire_forge", SRM.get_state())
    end,
})

-- 4. sr_rift_chasm — Rift Chasm Deck (+1 discard, -1 hand size, starts with Rift Chasm & Rift Shift)
SMODS.Back({
    key = "sr_rift_chasm",
    atlas = "sr_decks",
    pos = { x = 3, y = 0 },
    unlocked = true,
    discovered = true,
    config = {
        discards = 1,
        hand_size = -1,
    },
    loc_vars = function(self, info_queue, back)
        return { vars = { self.config.discards, math.abs(self.config.hand_size) } }
    end,
    apply = function(self, back)
        queue_event(function()
            add_starting_joker("j_srm_sr_rift_chasm")
            add_starting_consumable("c_srm_sr_rift_shift")
        end)
    end,
})

-- 5. sr_tree_deck — Shattered Realms Tree Deck (+$4, starts with all 5 marks & World Tree Seed; primes 1 mark each Blind)
SMODS.Back({
    key = "sr_tree_deck",
    atlas = "sr_decks",
    pos = { x = 4, y = 0 },
    unlocked = true,
    discovered = true,
    config = {
        dollars = 4,
    },
    loc_vars = function(self, info_queue, back)
        return { vars = { self.config.dollars } }
    end,
    apply = function(self, back)
        SRM.prime_deck_state("b_srm_sr_tree_deck", SRM.get_state())
        queue_event(function()
            add_starting_consumable("c_srm_sr_world_tree_seed")
        end)
    end,
    calculate = function(self, back, context)
        if context and context.setting_blind and not context.blueprint then
            local st = SRM.get_state()
            local idx = ((G and G.GAME and G.GAME.round_resets and G.GAME.round_resets.ante) or 1)
            local elem = engine.ELEMENTS[((idx - 1) % #engine.ELEMENTS) + 1].id
            engine.apply_mark(st, elem, 1)
        end
        return nil
    end,
})

return {
    keys = {
        "b_srm_sr_astrolabe",
        "b_srm_sr_glacial_mirror",
        "b_srm_sr_wildfire_forge",
        "b_srm_sr_rift_chasm",
        "b_srm_sr_tree_deck",
    },
}
