-- Elemental Decks for Shattered Realms: Elemental Chains.
-- Lua 5.1 / LuaJIT compatible, Steamodded v1.0.0~BETA conventions.

local mod = SMODS.current_mod
local SRM = mod.SRM
local engine = SRM.engine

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

-- 1. sr_astrolabe — +1 discard, +$2, starts with non-eternal sr_vine Joker
SMODS.Back({
    key = "sr_astrolabe",
    atlas = "sr_atlas",
    pos = { x = 0, y = 1 },
    unlocked = true,
    discovered = true,
    config = {
        discards = 1,
        dollars = 2,
    },
    loc_vars = function(self, info_queue, back)
        return { vars = { self.config.discards, self.config.dollars } }
    end,
    apply = function(self, back)
        queue_event(function()
            add_starting_joker("j_srm_sr_vine")
        end)
    end,
})

-- 2. sr_frostfire — +1 hand, +$6, primed alternating Frost/Flame momentum
SMODS.Back({
    key = "sr_frostfire",
    atlas = "sr_atlas",
    pos = { x = 1, y = 1 },
    unlocked = true,
    discovered = true,
    config = {
        hands = 1,
        dollars = 6,
    },
    loc_vars = function(self, info_queue, back)
        return { vars = { self.config.hands, self.config.dollars } }
    end,
    apply = function(self, back)
        SRM.prime_frostfire(SRM.get_state())
    end,
})

return {
    keys = {
        "b_srm_sr_astrolabe",
        "b_srm_sr_frostfire",
    },
}
