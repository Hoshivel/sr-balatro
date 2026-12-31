-- Custom ConsumableType (srm_Astral) & 6 Astral Terrain Consumables for sr-balatro v1.0.0.
-- Lua 5.1 / LuaJIT compatible, Steamodded v1.0.0~BETA conventions.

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

local function get_highlighted_cards()
    if G and G.hand and type(G.hand.highlighted) == "table" then
        return G.hand.highlighted
    end
    return {}
end

local function has_highlighted_in_range(min_n, max_n)
    local h = get_highlighted_cards()
    return #h >= min_n and #h <= max_n
end

local function unhighlight_hand()
    if G and G.hand and type(G.hand.unhighlight_all) == "function" then
        G.hand:unhighlight_all()
    end
end

local function change_card_suit(target, suit)
    if not target or target.REMOVED then return end
    if SMODS and type(SMODS.change_base) == "function" then
        SMODS.change_base(target, suit, nil)
    elseif type(target.change_suit) == "function" then
        target:change_suit(suit)
    elseif target.base then
        target.base.suit = suit
    end
end

local function enhance_card_stone(target)
    if not target or target.REMOVED then return end
    local stone_center = G and G.P_CENTERS and G.P_CENTERS.m_stone
    if type(target.set_ability) == "function" and stone_center then
        target:set_ability(stone_center, nil, true)
    else
        target.ability = target.ability or {}
        target.ability.effect = "Stone Card"
        target.config = target.config or {}
        target.config.center = { key = "m_stone" }
    end
end

local function record_astral_use(st)
    st.astral_used = (st.astral_used or 0) + 1
end

local function grant_dollars(amount)
    if type(ease_dollars) == "function" then
        ease_dollars(amount)
    elseif G and G.GAME then
        G.GAME.dollars = (G.GAME.dollars or 0) + amount
    end
end

local function get_owned_joker_keys()
    local owned = {}
    if G and G.jokers and type(G.jokers.cards) == "table" then
        for _, j in ipairs(G.jokers.cards) do
            if type(j) == "table" then
                local k = (j.config and j.config.center and j.config.center.key)
                    or j.key
                    or (j.ability and j.ability.name)
                if k then
                    owned[k] = true
                end
            end
        end
    end
    return owned
end

-- Register mod-scoped ConsumableType (SMODS does not auto-prefix ConsumableType keys).
SMODS.ConsumableType({
    key = "srm_Astral",
    primary_colour = hex_safe("0F172A", { 0.06, 0.09, 0.16, 1 }),
    secondary_colour = hex_safe("F59E0B", { 0.96, 0.62, 0.04, 1 }),
    collection_rows = { 3, 3 },
    shop_rate = 1.5,
    default = "c_srm_sr_frost_seal",
})

-- Register UndiscoveredSprite for srm_Astral using the Astrolabe Deck celestial card back.
if type(SMODS.UndiscoveredSprite) == "function" then
    SMODS.UndiscoveredSprite({
        key = "srm_Astral",
        atlas = "sr_decks",
        pos = { x = 0, y = 0 },
    })
end

-- 1. sr_frost_seal — Convert up to 2 selected cards to Spades & gain +2 Frost stacks + Frost mark
SMODS.Consumable({
    key = "sr_frost_seal",
    set = "srm_Astral",
    atlas = "sr_consumables",
    pos = { x = 0, y = 0 },
    cost = 3,
    unlocked = true,
    discovered = true,
    config = {
        max_highlighted = 2,
        extra = {
            frost_stacks = 2,
        },
    },
    loc_vars = function(self, info_queue, card)
        local max_h = (card and card.ability and card.ability.max_highlighted) or self.config.max_highlighted
        local stacks = (card and card.ability and card.ability.extra and card.ability.extra.frost_stacks) or self.config.extra.frost_stacks
        return { vars = { max_h, stacks } }
    end,
    can_use = function(self, card)
        local max_h = (card and card.ability and card.ability.max_highlighted) or self.config.max_highlighted
        return has_highlighted_in_range(1, max_h)
    end,
    use = function(self, card, area, copier)
        local st = SRM.get_state()
        record_astral_use(st)
        local stacks = (card and card.ability and card.ability.extra and card.ability.extra.frost_stacks) or self.config.extra.frost_stacks
        local targets = {}
        for i, c in ipairs(get_highlighted_cards()) do
            targets[i] = c
        end
        queue_event(function()
            for _, c in ipairs(targets) do
                if c and not c.REMOVED then
                    change_card_suit(c, "Spades")
                end
            end
            st.frost_stacks = (st.frost_stacks or 0) + stacks
            engine.apply_mark(st, "frost", 1)
            unhighlight_hand()
        end)
    end,
})

-- 2. sr_wildfire_scroll — Convert up to 2 selected cards to Hearts & gain +2 Flame Streak + Flame mark
SMODS.Consumable({
    key = "sr_wildfire_scroll",
    set = "srm_Astral",
    atlas = "sr_consumables",
    pos = { x = 1, y = 0 },
    cost = 3,
    unlocked = true,
    discovered = true,
    config = {
        max_highlighted = 2,
        extra = {
            streak_gain = 2,
        },
    },
    loc_vars = function(self, info_queue, card)
        local max_h = (card and card.ability and card.ability.max_highlighted) or self.config.max_highlighted
        local streak = (card and card.ability and card.ability.extra and card.ability.extra.streak_gain) or self.config.extra.streak_gain
        return { vars = { max_h, streak } }
    end,
    can_use = function(self, card)
        local max_h = (card and card.ability and card.ability.max_highlighted) or self.config.max_highlighted
        return has_highlighted_in_range(1, max_h)
    end,
    use = function(self, card, area, copier)
        local st = SRM.get_state()
        record_astral_use(st)
        local streak = (card and card.ability and card.ability.extra and card.ability.extra.streak_gain) or self.config.extra.streak_gain
        local targets = {}
        for i, c in ipairs(get_highlighted_cards()) do
            targets[i] = c
        end
        queue_event(function()
            for _, c in ipairs(targets) do
                if c and not c.REMOVED then
                    change_card_suit(c, "Hearts")
                end
            end
            st.flame_streak = (st.flame_streak or 0) + streak
            engine.apply_mark(st, "flame", 1)
            SRM.refresh_blind_debuffs()
            unhighlight_hand()
        end)
    end,
})

-- 3. sr_rift_shift — Destroy 1 selected card, gain +2 Rift marks & +$4 (scales Rift Chasm)
SMODS.Consumable({
    key = "sr_rift_shift",
    set = "srm_Astral",
    atlas = "sr_consumables",
    pos = { x = 2, y = 0 },
    cost = 4,
    unlocked = true,
    discovered = true,
    config = {
        max_highlighted = 1,
        extra = {
            dollars = 4,
        },
    },
    loc_vars = function(self, info_queue, card)
        local max_h = (card and card.ability and card.ability.max_highlighted) or self.config.max_highlighted
        local dollars = (card and card.ability and card.ability.extra and card.ability.extra.dollars) or self.config.extra.dollars
        return { vars = { max_h, dollars } }
    end,
    can_use = function(self, card)
        local max_h = (card and card.ability and card.ability.max_highlighted) or self.config.max_highlighted
        return has_highlighted_in_range(1, max_h)
    end,
    use = function(self, card, area, copier)
        local st = SRM.get_state()
        record_astral_use(st)
        local dollars = (card and card.ability and card.ability.extra and card.ability.extra.dollars) or self.config.extra.dollars
        local targets = {}
        for i, c in ipairs(get_highlighted_cards()) do
            targets[i] = c
        end
        queue_event(function()
            local live_targets = {}
            for _, c in ipairs(targets) do
                if c and not c.REMOVED then
                    live_targets[#live_targets + 1] = c
                end
            end
            if #live_targets > 0 then
                if SMODS and type(SMODS.destroy_cards) == "function" then
                    SMODS.destroy_cards(live_targets)
                else
                    for _, c in ipairs(live_targets) do
                        if type(c.start_dissolve) == "function" then
                            c:start_dissolve()
                        end
                    end
                    SRM.on_cards_destroyed(#live_targets)
                end
            end
            engine.apply_mark(st, "rift", 2)
            grant_dollars(dollars)
            unhighlight_hand()
        end)
    end,
})

-- 4. sr_briar_bind — Enhance up to 2 selected cards into Stone Cards & apply +2 Vine and +1 Wall marks
SMODS.Consumable({
    key = "sr_briar_bind",
    set = "srm_Astral",
    atlas = "sr_consumables",
    pos = { x = 3, y = 0 },
    cost = 3,
    unlocked = true,
    discovered = true,
    config = {
        max_highlighted = 2,
        extra = {
            vine_marks = 2,
        },
    },
    loc_vars = function(self, info_queue, card)
        local max_h = (card and card.ability and card.ability.max_highlighted) or self.config.max_highlighted
        local marks = (card and card.ability and card.ability.extra and card.ability.extra.vine_marks) or self.config.extra.vine_marks
        return { vars = { max_h, marks } }
    end,
    can_use = function(self, card)
        local max_h = (card and card.ability and card.ability.max_highlighted) or self.config.max_highlighted
        return has_highlighted_in_range(1, max_h)
    end,
    use = function(self, card, area, copier)
        local st = SRM.get_state()
        record_astral_use(st)
        local marks = (card and card.ability and card.ability.extra and card.ability.extra.vine_marks) or self.config.extra.vine_marks
        local targets = {}
        for i, c in ipairs(get_highlighted_cards()) do
            targets[i] = c
        end
        queue_event(function()
            for _, c in ipairs(targets) do
                if c and not c.REMOVED then
                    enhance_card_stone(c)
                end
            end
            engine.apply_mark(st, "wall", 1)
            engine.apply_mark(st, "vine", marks)
            unhighlight_hand()
        end)
    end,
})

-- 5. sr_storm_call — Usable inside a Blind; primes Flame + Frost marks, +1 hand & +1 final-card retrigger
SMODS.Consumable({
    key = "sr_storm_call",
    set = "srm_Astral",
    atlas = "sr_consumables",
    pos = { x = 4, y = 0 },
    cost = 4,
    unlocked = true,
    discovered = true,
    config = {
        extra = {
            extra_hands = 1,
        },
    },
    loc_vars = function(self, info_queue, card)
        local extra_h = (card and card.ability and card.ability.extra and card.ability.extra.extra_hands) or self.config.extra.extra_hands
        return { vars = { extra_h } }
    end,
    can_use = function(self, card)
        return (G and G.GAME and G.GAME.blind and G.GAME.blind.in_blind) == true
    end,
    use = function(self, card, area, copier)
        local st = SRM.get_state()
        record_astral_use(st)
        local extra_h = (card and card.ability and card.ability.extra and card.ability.extra.extra_hands) or self.config.extra.extra_hands
        queue_event(function()
            engine.apply_mark(st, "flame", 1)
            engine.apply_mark(st, "frost", 1)
            SRM.refresh_blind_debuffs()
            st.consumable_buffs.storm_retriggers = (st.consumable_buffs.storm_retriggers or 0) + 1
            if G and G.GAME and G.GAME.blind and G.GAME.blind.in_blind then
                if type(ease_hands_played) == "function" then
                    ease_hands_played(extra_h)
                elseif G.GAME.current_round then
                    G.GAME.current_round.hands_left = (G.GAME.current_round.hands_left or 0) + extra_h
                end
            end
        end)
    end,
})

-- 6. sr_world_tree_seed — Apply +1 mark of all 5 Elements; summon 1 unowned SR Joker (or +$8 if full)
SMODS.Consumable({
    key = "sr_world_tree_seed",
    set = "srm_Astral",
    atlas = "sr_consumables",
    pos = { x = 5, y = 0 },
    cost = 5,
    unlocked = true,
    discovered = true,
    config = {
        extra = {
            fallback_dollars = 8,
        },
    },
    loc_vars = function(self, info_queue, card)
        local dollars = (card and card.ability and card.ability.extra and card.ability.extra.fallback_dollars) or self.config.extra.fallback_dollars
        return { vars = { dollars } }
    end,
    can_use = function(self, card)
        return true
    end,
    use = function(self, card, area, copier)
        local st = SRM.get_state()
        record_astral_use(st)
        local fallback_dollars = (card and card.ability and card.ability.extra and card.ability.extra.fallback_dollars) or self.config.extra.fallback_dollars
        queue_event(function()
            for _, elem in ipairs(engine.ELEMENTS) do
                engine.apply_mark(st, elem.id, 1)
            end
            SRM.refresh_blind_debuffs()
            local spawned = false
            if G and G.jokers and G.jokers.cards and G.jokers.config then
                local limit = G.jokers.config.card_limit or 5
                if #G.jokers.cards < limit and SMODS and type(SMODS.add_card) == "function" then
                    local pool = {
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
                        "j_srm_sr_briar_snare",
                        "j_srm_sr_eclipse_catalyst",
                        "j_srm_sr_astral_forge",
                    }
                    local owned = get_owned_joker_keys()
                    local candidates = {}
                    for _, k in ipairs(pool) do
                        if not owned[k] then
                            candidates[#candidates + 1] = k
                        end
                    end
                    if #candidates == 0 then
                        candidates = pool
                    end
                    local pick
                    if type(pseudorandom_element) == "function" and type(pseudoseed) == "function" then
                        pick = pseudorandom_element(candidates, pseudoseed("srm_world_tree_seed"))
                    else
                        pick = candidates[((st.astral_used - 1) % #candidates) + 1]
                    end
                    SMODS.add_card({
                        set = "Joker",
                        area = G.jokers,
                        key = pick,
                    })
                    spawned = true
                end
            end
            if not spawned then
                grant_dollars(fallback_dollars)
            end
        end)
    end,
})

return {
    type_key = "srm_Astral",
    keys = {
        "c_srm_sr_frost_seal",
        "c_srm_sr_wildfire_scroll",
        "c_srm_sr_rift_shift",
        "c_srm_sr_briar_bind",
        "c_srm_sr_storm_call",
        "c_srm_sr_world_tree_seed",
    },
}
