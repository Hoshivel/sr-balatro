-- Shattered Realms: Elemental Chains (sr_balatro v1.0.0)
-- Steamodded v1.0.0~BETA entry point. Lua 5.1 / LuaJIT compatible.

local mod = SMODS.current_mod

-- Register dedicated 1x/2x sprite atlases for all v1.0.0 game objects.
SMODS.Atlas({
    key = "sr_jokers",
    path = "sr_jokers.png",
    px = 71,
    py = 95,
})

SMODS.Atlas({
    key = "sr_decks",
    path = "sr_decks.png",
    px = 71,
    py = 95,
})

SMODS.Atlas({
    key = "sr_consumables",
    path = "sr_consumables.png",
    px = 71,
    py = 95,
})

SMODS.Atlas({
    key = "sr_vouchers",
    path = "sr_vouchers.png",
    px = 71,
    py = 95,
})

SMODS.Atlas({
    key = "sr_blinds",
    path = "sr_blinds.png",
    atlas_table = "ANIMATION_ATLAS",
    px = 34,
    py = 34,
    frames = 21,
})

SMODS.Atlas({
    key = "modicon",
    path = "sr_icon.png",
    px = 34,
    py = 34,
})

-- Load pure Lua elemental chain engine without polluting unrelated globals.
local engine = assert(SMODS.load_file("src/chain_engine.lua"))()

-- Fallback state used only when G.GAME is unavailable (e.g. menu or standalone UI tests).
local fallback_state = engine.new_state()

-- Ephemeral module-local table (never stored inside G.GAME) used to deduplicate
-- remove_playing_cards dispatch between Joker calculate and mod.calculate.
local seen_remove_contexts = setmetatable({}, { __mode = "k" })

local function safe_localize(key, fallback)
    if type(localize) == "function" then
        local ok, value = pcall(localize, key)
        if ok and value and value ~= "ERROR" then
            return value
        end
    end
    return fallback or key
end

-- Event is a callable class table, so type(Event) is "table"; testing for "function"
-- would run everything immediately, before the card areas of a new run exist.
local function queue_event(fn)
    if G and G.E_MANAGER and type(G.E_MANAGER.add_event) == "function" and Event ~= nil then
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

local SRM = {
    version = "1.0.0",
    prefix = "srm",
    engine = engine,
    modules = {},
}

-- Mirror redeemed / challenge-starting vouchers from G.GAME.used_vouchers into st.vouchers.
function SRM.sync_vouchers_from_game(st)
    if not st then
        return nil
    end
    if not (G and G.GAME and type(G.GAME.used_vouchers) == "table") then
        return st
    end
    if type(st.vouchers) ~= "table" then
        st.vouchers = {
            astrolabe_lens = false,
            celestial_observatory = false,
            elemental_crucible = false,
            catalyst_nexus = false,
        }
    end
    if G.GAME.used_vouchers["v_srm_sr_astrolabe_lens"] then
        st.vouchers.astrolabe_lens = true
    end
    if G.GAME.used_vouchers["v_srm_sr_celestial_observatory"] then
        st.vouchers.celestial_observatory = true
    end
    if G.GAME.used_vouchers["v_srm_sr_elemental_crucible"] then
        st.vouchers.elemental_crucible = true
    end
    if G.GAME.used_vouchers["v_srm_sr_catalyst_nexus"] then
        st.vouchers.catalyst_nexus = true
    end
    return st
end

-- Return persistent per-run elemental state stored inside G.GAME.srm_state
-- so Balatro Save/Continue preserves stacks, streaks, marks, vouchers, and reactions.
function SRM.get_state()
    if G and G.GAME then
        if type(G.GAME.srm_state) ~= "table" then
            G.GAME.srm_state = engine.new_state()
        end
        SRM.sync_vouchers_from_game(G.GAME.srm_state)
        SRM.state = G.GAME.srm_state
        return G.GAME.srm_state
    end
    SRM.state = fallback_state
    return fallback_state
end

-- Clear only the module-local fallback (useful for Save/Continue tests).
function SRM.reset_fallback_state()
    fallback_state = engine.new_state()
    SRM.state = fallback_state
end

-- Re-evaluate active Blind debuffs across G.playing_cards so Permafrost Sovereign
-- genuinely thaws Face cards mid-blind as soon as any Flame mark is applied.
function SRM.refresh_blind_debuffs()
    local st = SRM.get_state()
    if not (st.boss_state and st.boss_state.permafrost_active) then
        return false
    end
    if not (G and G.GAME and G.GAME.blind and not G.GAME.blind.disabled) then
        return false
    end
    if type(G.playing_cards) ~= "table" then
        return false
    end
    for _, c in ipairs(G.playing_cards) do
        if c and not c.REMOVED then
            if SMODS and type(SMODS.recalc_debuff) == "function" then
                SMODS.recalc_debuff(c)
            elseif type(G.GAME.blind.debuff_card) == "function" then
                G.GAME.blind:debuff_card(c)
            end
        end
    end
    return true
end

-- Record destroyed playing cards once per destruction event (scales Rift Chasm + applies Rift mark).
function SRM.on_cards_destroyed(count)
    local n = math.max(0, math.floor(tonumber(count) or 0))
    if n <= 0 then
        return 0
    end
    local st = SRM.get_state()
    st.destroyed_cards = (st.destroyed_cards or 0) + n
    engine.apply_mark(st, "rift", 1)
    return st.destroyed_cards
end

-- Deduplicated handler for context.remove_playing_cards called by both sr_rift_chasm
-- and mod.calculate so dispatch order never misses or double-counts destroyed cards.
function SRM.record_remove_context(context)
    if type(context) ~= "table" or not context.remove_playing_cards or context.blueprint then
        return 0
    end
    if seen_remove_contexts[context] then
        return 0
    end
    seen_remove_contexts[context] = true
    local removed = type(context.removed) == "table" and #context.removed or 0
    if removed > 0 then
        SRM.on_cards_destroyed(removed)
    end
    return removed
end

local function selected_back_key()
    if G and G.GAME and G.GAME.selected_back and G.GAME.selected_back.effect
        and G.GAME.selected_back.effect.center
    then
        return G.GAME.selected_back.effect.center.key
    end
    return nil
end

-- Idempotently prime starting elemental state for Elemental Realm Decks.
function SRM.prime_deck_state(deck_key, st)
    if not st then
        st = SRM.get_state()
    end
    if deck_key == "b_srm_sr_glacial_mirror" then
        if (st.frost_stacks or 0) < 2 then
            st.frost_stacks = 2
            engine.apply_mark(st, "frost", 1)
        end
    elseif deck_key == "b_srm_sr_wildfire_forge" then
        if (st.flame_streak or 0) < 2 then
            st.flame_streak = 2
            engine.apply_mark(st, "flame", 1)
        end
        st.vouchers.elemental_crucible = true
    elseif deck_key == "b_srm_sr_tree_deck" then
        if engine.distinct_mark_count(st) == 0 then
            for _, elem in ipairs(engine.ELEMENTS) do
                engine.apply_mark(st, elem.id, 1)
            end
        end
    end
    return st
end

SRM.state = SRM.get_state()
mod.SRM = SRM

-- Reset elemental chain state cleanly at run start and round start.
mod.reset_game_globals = function(run_start)
    local st = SRM.get_state()
    if run_start then
        engine.reset_run(st)
        SRM.sync_vouchers_from_game(st)
        local deck_key = selected_back_key()
        if deck_key then
            SRM.prime_deck_state(deck_key, st)
        end
    else
        engine.reset_round(st)
    end
end

-- Mod-level calculation hook powering Celestial Observatory, Storm Call retriggers & card destruction tracking.
mod.calculate = function(self, context)
    if not context then
        return nil
    end
    local st = SRM.get_state()

    if context.remove_playing_cards and not context.blueprint then
        SRM.record_remove_context(context)
    end

    if context.setting_blind and not context.blueprint then
        if st.vouchers and st.vouchers.celestial_observatory then
            local ante = (G and G.GAME and G.GAME.round_resets and G.GAME.round_resets.ante) or 1
            local elem = engine.ELEMENTS[((ante - 1) % #engine.ELEMENTS) + 1].id
            engine.apply_mark(st, elem, 1)
            if elem == "flame" then
                SRM.refresh_blind_debuffs()
            end
            if G and G.consumeables and G.consumeables.cards and G.consumeables.config then
                local limit = G.consumeables.config.card_limit or 2
                local buf = (G.GAME and G.GAME.consumeable_buffer) or 0
                if #G.consumeables.cards + buf < limit then
                    if G.GAME then
                        G.GAME.consumeable_buffer = buf + 1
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
                end
            end
        end
    end

    if context.repetition and context.cardarea == G.play and context.other_card then
        if st.consumable_buffs and (st.consumable_buffs.storm_retriggers or 0) > 0 then
            local hand = context.scoring_hand
            if type(hand) == "table" and #hand > 0 and hand[#hand] == context.other_card then
                return {
                    repetitions = st.consumable_buffs.storm_retriggers,
                    card = context.other_card,
                    message = safe_localize("srm_msg_rift_knock", "Again!"),
                }
            end
        end
    end

    return nil
end

-- Load all v1.0.0 gameplay content and UI modules.
SRM.modules.jokers = assert(SMODS.load_file("src/jokers.lua"))()
SRM.modules.consumables = assert(SMODS.load_file("src/consumables.lua"))()
SRM.modules.vouchers = assert(SMODS.load_file("src/vouchers.lua"))()
SRM.modules.decks = assert(SMODS.load_file("src/decks.lua"))()
SRM.modules.blinds = assert(SMODS.load_file("src/blinds.lua"))()
SRM.modules.challenges = assert(SMODS.load_file("src/challenges.lua"))()
SRM.modules.ui_about = assert(SMODS.load_file("src/ui_about.lua"))()

return SRM
