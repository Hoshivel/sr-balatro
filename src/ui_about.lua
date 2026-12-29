-- Mod UI Tabs (Elemental Chain Guide + About & Navigation) with allowlisted URL opener.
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

function M.is_url_allowed(url)
    if type(url) ~= "string" then
        return false
    end
    if string.sub(url, 1, 8) ~= "https://" then
        return false
    end
    return ALLOWED_URLS[url] == true
end

-- Safe external URL handler restricted to the explicit HTTPS allowlist above.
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
end

local function build_guide_tab()
    local element_rows = {}
    for _, elem in ipairs(engine.ELEMENTS) do
        element_rows[#element_rows + 1] = {
            n = G.UIT.R,
            config = { align = "cl", padding = 0.04 },
            nodes = {
                {
                    n = G.UIT.T,
                    config = {
                        text = safe_localize(elem.name_key, elem.id) .. " — " .. safe_localize(elem.desc_key, elem.id),
                        scale = 0.30,
                        colour = hex_to_colour(elem.colour_hex),
                    },
                },
            },
        }
    end

    local reaction_rows = {}
    for _, react in ipairs(engine.REACTIONS) do
        reaction_rows[#reaction_rows + 1] = {
            n = G.UIT.R,
            config = { align = "cl", padding = 0.04 },
            nodes = {
                {
                    n = G.UIT.T,
                    config = {
                        text = safe_localize(react.name_key, react.id) .. " — " .. safe_localize(react.desc_key, react.id),
                        scale = 0.30,
                        colour = hex_to_colour(react.colour_hex),
                    },
                },
            },
        }
    end

    return {
        n = G.UIT.ROOT,
        config = { align = "cm", padding = 0.15, r = 0.1, colour = safe_colour("BLACK", { 0.08, 0.08, 0.1, 0.92 }) },
        nodes = {
            {
                n = G.UIT.C,
                config = { align = "cl", padding = 0.1 },
                nodes = {
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.06 },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = safe_localize("srm_guide_title", "Elemental Chain Guide"),
                                    scale = 0.45,
                                    colour = safe_colour("GOLD", { 0.95, 0.75, 0.25, 1 }),
                                },
                            },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = { align = "cl", padding = 0.05 },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = safe_localize("srm_guide_elements_heading", "Elemental Marks"),
                                    scale = 0.36,
                                    colour = safe_ui_text_light(),
                                },
                            },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = { align = "cl", padding = 0.04 },
                        nodes = {
                            {
                                n = G.UIT.C,
                                config = { align = "cl", padding = 0.02 },
                                nodes = element_rows,
                            },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = { align = "cl", padding = 0.05 },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = safe_localize("srm_guide_reactions_heading", "Chain Reactions"),
                                    scale = 0.36,
                                    colour = safe_ui_text_light(),
                                },
                            },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = { align = "cl", padding = 0.04 },
                        nodes = {
                            {
                                n = G.UIT.C,
                                config = { align = "cl", padding = 0.02 },
                                nodes = reaction_rows,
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
        n = G.UIT.R,
        config = {
            align = "cm",
            padding = 0.06,
            r = 0.08,
            minw = 5.4,
            minh = 0.5,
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
                    scale = 0.32,
                    colour = safe_ui_text_light(),
                },
            },
        },
    }
end

local function build_about_tab()
    local button_rows = {}
    for _, link in ipairs(M.LINKS) do
        button_rows[#button_rows + 1] = make_link_button(link)
    end

    return {
        n = G.UIT.ROOT,
        config = { align = "cm", padding = 0.15, r = 0.1, colour = safe_colour("BLACK", { 0.08, 0.08, 0.1, 0.92 }) },
        nodes = {
            {
                n = G.UIT.C,
                config = { align = "cm", padding = 0.1 },
                nodes = {
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.06 },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = safe_localize("srm_about_title", "Shattered Realms: Elemental Chains"),
                                    scale = 0.45,
                                    colour = safe_colour("GOLD", { 0.95, 0.75, 0.25, 1 }),
                                },
                            },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.04 },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = safe_localize("srm_about_desc", "Unofficial Balatro / Steamodded mod inspired by Shattered Realms."),
                                    scale = 0.30,
                                    colour = safe_ui_text_light(),
                                },
                            },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.04 },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = safe_localize("srm_about_scope", "Runs completely locally with no external accounts or network calls unless you click a link."),
                                    scale = 0.26,
                                    colour = { 0.85, 0.87, 0.92, 1 },
                                },
                            },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = { align = "cm", padding = 0.08 },
                        nodes = {
                            {
                                n = G.UIT.C,
                                config = { align = "cm", padding = 0.06 },
                                nodes = button_rows,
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
            label = safe_localize("srm_tab_guide", "Elemental Guide"),
            tab_definition_function = build_guide_tab,
        },
        {
            label = safe_localize("srm_tab_about", "About SR"),
            tab_definition_function = build_about_tab,
        },
    }
end

SRM.links = M.LINKS
return M
