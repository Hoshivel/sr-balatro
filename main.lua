-- Shattered Realms: Elemental Chains (sr_balatro v0.1.0)
-- Steamodded v1.0.0~BETA entry point. Lua 5.1 / LuaJIT compatible.

local mod = SMODS.current_mod

-- Register sprite atlases for Jokers, Decks, and the mod icon.
SMODS.Atlas({
    key = "sr_atlas",
    path = "sr_atlas.png",
    px = 71,
    py = 95,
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

local SRM = {
    version = "0.1.0",
    prefix = "srm",
    engine = engine,
    modules = {},
}

-- Return persistent per-run elemental state stored inside G.GAME.srm_state
-- so Balatro Save/Continue preserves stacks, streaks, marks, and reactions.
function SRM.get_state()
    if G and G.GAME then
        if type(G.GAME.srm_state) ~= "table" then
            G.GAME.srm_state = engine.new_state()
        end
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

local function is_frostfire_deck_selected()
    return G
        and G.GAME
        and G.GAME.selected_back
        and G.GAME.selected_back.effect
        and G.GAME.selected_back.effect.center
        and G.GAME.selected_back.effect.center.key == "b_srm_sr_frostfire"
end

function SRM.prime_frostfire(st)
    if not st then
        st = SRM.get_state()
    end
    if (st.frost_stacks or 0) == 0 and (st.flame_streak or 0) == 0 then
        st.frost_stacks = 1
        st.flame_streak = 1
        engine.apply_mark(st, "frost", 1)
        engine.apply_mark(st, "flame", 1)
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
        if is_frostfire_deck_selected() then
            SRM.prime_frostfire(st)
        end
    else
        engine.reset_round(st)
    end
end

-- Load gameplay content and mod UI tabs.
SRM.modules.jokers = assert(SMODS.load_file("src/jokers.lua"))()
SRM.modules.decks = assert(SMODS.load_file("src/decks.lua"))()
SRM.modules.challenges = assert(SMODS.load_file("src/challenges.lua"))()
SRM.modules.ui_about = assert(SMODS.load_file("src/ui_about.lua"))()

return SRM
