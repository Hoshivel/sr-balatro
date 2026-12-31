-- Upgraded Mod UI Tabs for sr-balatro v1.0.0:
--   Tab 1: Interactive Elemental Chain Simulator, Side-by-Side Synergy Matrix & 5 SR Heroes Reference
--   Tab 2: About & Allowlisted Official Ecosystem Links (2x4 compact grid)
-- Lua 5.1 / LuaJIT compatible, Steamodded v1.0.0~BETA conventions.

local mod = SMODS.current_mod
local SRM = mod.SRM
local engine = SRM.engine

local M = {}

M.LINKS = {
    {
        id = "demo",
        label_key = "srm_link_demo",
        url = "https://demo.sr.hoshivel.com/?utm_source=sr_balatro&utm_medium=mod_about",
        colour = "ORANGE",
    },
    {
        id = "portal",
        label_key = "srm_link_portal",
        url = "https://sr.hoshivel.com/?utm_source=sr_balatro&utm_medium=mod_about",
        colour = "GOLD",
    },
    {
        id = "hoshivel",
        label_key = "srm_link_hoshivel",
        url = "https://hoshivel.com/?utm_source=sr_balatro&utm_medium=mod_about",
        colour = "PURPLE",
    },
    {
        id = "repo",
        label_key = "srm_link_repo",
        url = "https://github.com/Hoshivel/sr-balatro",
        colour = "BLUE",
    },
    {
        id = "sr_mc",
        label_key = "srm_link_sr_mc",
        url = "https://github.com/Hoshivel/sr-mc",
        colour = "BLUE",
    },
    {
        id = "sr_mini",
        label_key = "srm_link_sr_mini",
        url = "https://github.com/Hoshivel/sr-mini",
        colour = "BLUE",
    },
    {
        id = "sr_wallpaper",
        label_key = "srm_link_sr_wallpaper",
        url = "https://github.com/Hoshivel/sr-wallpaper",
        colour = "BLUE",
    },
    {
        id = "issues",
        label_key = "srm_link_issues",
        url = "https://github.com/Hoshivel/sr-balatro/issues",
        colour = "GREY",
    },
}

local ALLOWED_URLS = {}
for _, link in ipairs(M.LINKS) do
    ALLOWED_URLS[link.url] = true
end

M.sim_state = {
    slot_a = "flame",
    slot_b = "vine",
    preview = "",
}

local function safe_colour(name, fallback)
    if G and G.C and G.C[name] then
        return G.C[name]
    end
    return fallback
end

local function safe_ui_text_light()
    if G and G.C and G.C.UI and G.C.UI.TEXT_LIGHT then
        return G.C.UI.TEXT_LIGHT
    end
    return { 1, 1, 1, 1 }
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

local function hex_to_colour(hex_str)
    if type(HEX) == "function" then
        local ok, col = pcall(HEX, hex_str)
        if ok and col then
            return col
        end
    end
    return { 0.85, 0.47, 0.02, 1 }
end

function M.update_sim_preview()
    local sim = engine.simulate_pair(M.sim_state.slot_a, M.sim_state.slot_b)
    if not sim then
        M.sim_state.preview = ""
        return nil
    end
    local name_a = safe_localize("srm_elem_" .. sim.elem_a, sim.elem_a)
    local name_b = safe_localize("srm_elem_" .. sim.elem_b, sim.elem_b)
    local react_name = safe_localize(sim.name_key, sim.reaction)
    local formula = safe_localize(sim.formula_key, sim.reaction)
    M.sim_state.preview = name_a .. " + " .. name_b .. " -> " .. react_name .. ": " .. formula
    return sim
end

function M.is_url_allowed(url)
    if type(url) ~= "string" then
        return false
    end
    if string.sub(url, 1, 8) ~= "https://" then
        return false
    end
    return ALLOWED_URLS[url] == true
end

-- Safe external URL handler & interactive Chain Simulator callbacks with live UIBox refresh.
if G and G.FUNCS then
    G.FUNCS.srm_open_url = function(e)
        local url = nil
        if e and e.config and type(e.config.ref_table) == "table" then
            url = e.config.ref_table.url
        elseif e and e.config and type(e.config.url) == "string" then
            url = e.config.url
        end
        if not M.is_url_allowed(url) then
            return false
        end
        if love and love.system and type(love.system.openURL) == "function" then
            love.system.openURL(url)
            return true
        end
        return false
    end

    G.FUNCS.srm_sim_pick_element = function(e)
        if not (e and e.config and type(e.config.ref_table) == "table") then
            return false
        end
        local slot = e.config.ref_table.slot
        local elem = e.config.ref_table.element
        if not engine.is_valid_element(elem) then
            return false
        end
        if slot == "a" then
            M.sim_state.slot_a = elem
        elseif slot == "b" then
            M.sim_state.slot_b = elem
        else
            return false
        end
        M.update_sim_preview()
        if e.UIBox and type(e.UIBox.get_UIE_by_ID) == "function" then
            local preview_node = e.UIBox:get_UIE_by_ID("srm_sim_preview")
            if preview_node then
                if preview_node.config and preview_node.config.object
                    and type(preview_node.config.object.update_text) == "function"
                then
                    preview_node.config.object:update_text()
                elseif type(preview_node.update_text) == "function" then
                    preview_node:update_text()
                end
            end
            if type(e.UIBox.recalculate) == "function" then
                e.UIBox:recalculate()
            end
        end
        return true
    end
end

local function build_sim_row(slot)
    local buttons = {}
    for _, elem in ipairs(engine.ELEMENTS) do
        buttons[#buttons + 1] = {
            n = G.UIT.C,
            config = {
                align = "cm",
                padding = 0.03,
                r = 0.06,
                minw = 1.05,
                minh = 0.32,
                colour = hex_to_colour(elem.colour_hex),
                button = "srm_sim_pick_element",
                hover = true,
                focus_args = { snap_to = true },
                ref_table = { slot = slot, element = elem.id },
            },
            nodes = {
                {
                    n = G.UIT.T,
                    config = {
                        text = safe_localize(elem.name_key, elem.id),
                        scale = 0.23,
                        colour = safe_ui_text_light(),
                    },
                },
            },
        }
    end
    return {
        n = G.UIT.R,
        config = { align = "cm", padding = 0.02 },
        nodes = buttons,
    }
end

local function build_matrix_tab()
    M.update_sim_preview()

    local reaction_rows = {
        {
            n = G.UIT.R,
            config = { align = "cl", padding = 0.02 },
            nodes = {
                {
                    n = G.UIT.T,
                    config = {
                        text = safe_localize("srm_guide_reactions_heading", "8 Elemental Chain Reactions"),
                        scale = 0.26,
                        colour = safe_ui_text_light(),
                    },
                },
            },
        },
    }
    for _, react in ipairs(engine.REACTIONS) do
        reaction_rows[#reaction_rows + 1] = {
            n = G.UIT.R,
            config = { align = "cl", padding = 0.015 },
            nodes = {
                {
                    n = G.UIT.T,
                    config = {
                        text = safe_localize(react.name_key, react.id) .. " — " .. safe_localize(react.desc_key, react.id),
                        scale = 0.22,
                        colour = hex_to_colour(react.colour_hex),
                    },
                },
            },
        }
    end

    local hero_rows = {
        {
            n = G.UIT.R,
            config = { align = "cl", padding = 0.02 },
            nodes = {
                {
                    n = G.UIT.T,
                    config = {
                        text = safe_localize("srm_guide_heroes_heading", "5 Shattered Realms Heroes"),
                        scale = 0.26,
                        colour = safe_ui_text_light(),
                    },
                },
            },
        },
    }
    for _, hero in ipairs(engine.HEROES) do
        hero_rows[#hero_rows + 1] = {
            n = G.UIT.R,
            config = { align = "cl", padding = 0.018 },
            nodes = {
                {
                    n = G.UIT.T,
                    config = {
                        text = safe_localize(hero.name_key, hero.id) .. " — " .. safe_localize(hero.role_key, hero.id),
                        scale = 0.22,
                        colour = hex_to_colour(hero.colour_hex),
                    },
                },
            },
        }
    end

    return {
        n = G.UIT.ROOT,
        config = { align = "cm", padding = 0.10, r = 0.1, colour = safe_colour("BLACK", { 0.08, 0.08, 0.1, 0.92 }) },
        nodes = {
            {
                n = G.UIT.C,
                config = { align = "cm", padding = 0.04 },
                nodes = {
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.03 },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = safe_localize("srm_guide_title", "Elemental Chain Simulator & Matrix"),
                                    scale = 0.36,
                                    colour = safe_colour("GOLD", { 0.95, 0.75, 0.25, 1 }),
                                },
                            },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.02 },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = safe_localize("srm_sim_heading", "Pick Element A + B to preview Chain Reaction"),
                                    scale = 0.24,
                                    colour = safe_ui_text_light(),
                                },
                            },
                        },
                    },
                    build_sim_row("a"),
                    build_sim_row("b"),
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.04, r = 0.08, colour = { 0.12, 0.15, 0.25, 0.95 } },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    id = "srm_sim_preview",
                                    ref_table = M.sim_state,
                                    ref_value = "preview",
                                    scale = 0.24,
                                    colour = safe_colour("GOLD", { 0.98, 0.84, 0.35, 1 }),
                                },
                            },
                        },
                    },
                    -- Compact side-by-side 2-column layout (Reactions | Heroes) to fit Balatro overlay cleanly.
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.05 },
                        nodes = {
                            {
                                n = G.UIT.C,
                                config = { align = "tl", padding = 0.03, minw = 4.6 },
                                nodes = reaction_rows,
                            },
                            {
                                n = G.UIT.C,
                                config = { align = "tl", padding = 0.03, minw = 4.4 },
                                nodes = hero_rows,
                            },
                        },
                    },
                },
            },
        },
    }
end

local function make_link_button(link)
    return {
        n = G.UIT.C,
        config = {
            align = "cm",
            padding = 0.05,
            r = 0.08,
            minw = 3.6,
            minh = 0.42,
            colour = safe_colour(link.colour, { 0.25, 0.45, 0.8, 1 }),
            button = "srm_open_url",
            hover = true,
            shadow = true,
            focus_args = { snap_to = true },
            ref_table = { id = link.id, url = link.url },
        },
        nodes = {
            {
                n = G.UIT.T,
                config = {
                    text = safe_localize(link.label_key, link.id),
                    scale = 0.26,
                    colour = safe_ui_text_light(),
                },
            },
        },
    }
end

local function build_about_tab()
    -- Lay out the 8 official ecosystem buttons in a compact 2x4 grid (4 rows x 2 columns).
    local grid_rows = {}
    for i = 1, #M.LINKS, 2 do
        local row_cells = { make_link_button(M.LINKS[i]) }
        if M.LINKS[i + 1] then
            row_cells[#row_cells + 1] = make_link_button(M.LINKS[i + 1])
        end
        grid_rows[#grid_rows + 1] = {
            n = G.UIT.R,
            config = { align = "cm", padding = 0.05 },
            nodes = row_cells,
        }
    end

    return {
        n = G.UIT.ROOT,
        config = { align = "cm", padding = 0.12, r = 0.1, colour = safe_colour("BLACK", { 0.08, 0.08, 0.1, 0.92 }) },
        nodes = {
            {
                n = G.UIT.C,
                config = { align = "cm", padding = 0.06 },
                nodes = {
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.04 },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = safe_localize("srm_about_title", "Shattered Realms: Elemental Chains (v1.0.0)"),
                                    scale = 0.40,
                                    colour = safe_colour("GOLD", { 0.95, 0.75, 0.25, 1 }),
                                },
                            },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.03 },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = safe_localize("srm_about_desc", "Unofficial Balatro / Steamodded mod inspired by Shattered Realms."),
                                    scale = 0.27,
                                    colour = safe_ui_text_light(),
                                },
                            },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.03 },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = safe_localize("srm_about_scope", "Runs locally with no accounts or network calls unless you click a link."),
                                    scale = 0.23,
                                    colour = { 0.85, 0.87, 0.92, 1 },
                                },
                            },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.06 },
                        nodes = {
                            {
                                n = G.UIT.C,
                                config = { align = "cm", padding = 0.04 },
                                nodes = grid_rows,
                            },
                        },
                    },
                },
            },
        },
    }
end

mod.extra_tabs = function()
    return {
        {
            label = safe_localize("srm_tab_guide", "Chain Matrix"),
            tab_definition_function = build_matrix_tab,
        },
        {
            label = safe_localize("srm_tab_about", "About SR"),
            tab_definition_function = build_about_tab,
        },
    }
end

SRM.links = M.LINKS
return M
