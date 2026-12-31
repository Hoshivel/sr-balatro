return {
    descriptions = {
        Joker = {
            j_srm_sr_hakuto = {
                name = "Hakuto, Frost Mirror",
                text = {
                    "Scored {C:spades}Spades{} and {C:clubs}Clubs{} add",
                    "{C:chips}Frost{} stacks {C:inactive}(#1#/3){}",
                    "At 3 stacks, trigger {C:chips}Frost Shatter{}",
                    "for {C:chips}+#2#{} Chips, {C:mult}+#3#{} Mult, {X:mult,C:white}X#4#{} Mult",
                },
            },
            j_srm_sr_sekien = {
                name = "Sekien, Phoenix Flame",
                text = {
                    "Scored {C:hearts}Hearts{} and {C:diamonds}Diamonds{} gain",
                    "{C:mult}+#1#{} Mult {C:inactive}(Currently {}{C:mult}+#2#{}{C:inactive}){}",
                    "Detonates {C:green}Vine{} for {X:mult,C:white}X#3#{} Mult",
                    "{C:attention}Phoenix Rebirth{} saves fatal loss once {C:inactive}(#4#){}",
                },
            },
            j_srm_sr_shadow = {
                name = "Shadow, Rift Stalker",
                text = {
                    "1-2 card {C:attention}High Card{} or {C:attention}Pair{} gives",
                    "{C:mult}+#1#{} Mult and retriggers final card",
                    "Copies rightmost element {C:inactive}(#3#){}",
                    "for {X:mult,C:white}X#2#{} Mult on displacement",
                },
            },
            j_srm_sr_aoiro = {
                name = "Aoiro, Briar Warden",
                text = {
                    "Marks hands {C:green}Vine{}; scored {C:attention}2-5{} cards",
                    "gain {C:chips}+#1#{} Chips and {C:mult}+#2#{} Mult",
                    "{C:inactive}(Currently {}{C:chips}+#3#{}{C:inactive} Chips, {}{C:mult}+#4#{}{C:inactive} Mult){}",
                    "2+ low cards heal {C:red}+1{} Discard once/round {C:inactive}(#5#){}",
                },
            },
            j_srm_sr_kaijin = {
                name = "Kaijin, Ash Alchemist",
                text = {
                    "Each discard charges {C:mult}+#1#{} Mult {C:inactive}(Stored +#4#){}",
                    "and transmutes discarded suits into marks",
                    "Discarding {C:attention}2+{} suits gains {X:mult,C:white}+X#2#{} Mult",
                    "{C:inactive}(Currently {}{X:mult,C:white}X#3#{}{C:inactive} Mult){}",
                },
            },
            j_srm_sr_glacial_bridge = {
                name = "Glacial Bridge",
                text = {
                    "{C:chips}+#1#{} Chips per active {C:chips}Frost{}",
                    "mark and stack {C:inactive}(Currently {}{C:chips}+#2#{}{C:inactive}){}",
                    "Playing a {C:attention}Straight{} or {C:attention}Flush{}",
                    "adds {C:chips}+1{} Frost mark and stack {C:inactive}(max 3){}",
                },
            },
            j_srm_sr_wildfire_engine = {
                name = "Wildfire Engine",
                text = {
                    "{C:mult}+#1#{} Mult for each point of",
                    "{C:red}Flame Streak{} {C:inactive}(Streak #3#, {}{C:mult}+#2#{}{C:inactive} Mult){}",
                    "Scoring {C:attention}3+{} red suit cards ignites",
                    "an extra {C:red}Wildfire{} streak",
                },
            },
            j_srm_sr_steam_vent = {
                name = "Steam Vent",
                text = {
                    "When {C:red}Flame{} and {C:chips}Frost{} marks collide,",
                    "trigger {C:chips}+#1#{} Chips, {C:mult}+#2#{} Mult, {X:mult,C:white}X#3#{} Mult",
                    "Otherwise, scoring red+black suits",
                    "grants {C:chips}+#4#{} Chips and {C:mult}+#5#{} Mult",
                },
            },
            j_srm_sr_tectonic_wall = {
                name = "Tectonic Wall",
                text = {
                    "{C:chips}+#1#{} Chips/discard {C:inactive}(+#2#){}; final hand {C:chips}+#3#{} {C:inactive}(#5#){}",
                    "Each scored or held {C:attention}Stone{} or {C:attention}Steel{}",
                    "card triggers High-Ground {X:mult,C:white}X#4#{} Mult",
                    "and applies a {C:attention}Wall{} mark",
                },
            },
            j_srm_sr_rift_chasm = {
                name = "Rift Chasm",
                text = {
                    "Gains {X:mult,C:white}+X#1#{} Mult permanently",
                    "whenever any playing card is",
                    "{C:purple}destroyed{} this run",
                    "{C:inactive}(Currently {}{X:mult,C:white}X#2#{}{C:inactive} Mult){}",
                },
            },
            j_srm_sr_starlight_conduit = {
                name = "Starlight Conduit",
                text = {
                    "Retriggers scored cards matching",
                    "the active chain element {C:attention}#1#{} time",
                    "{C:inactive}(Active element: {}{C:attention}#2#{}{C:inactive}){}",
                },
            },
            j_srm_sr_tree = {
                name = "Shattered Realms Tree",
                text = {
                    "{X:mult,C:white}+X#1#{} Mult per unique reaction this run",
                    "and {X:mult,C:white}+X#2#{} Mult per reaction this round",
                    "{C:inactive}(Currently {}{X:mult,C:white}X#3#{}{C:inactive} Mult){}",
                    "{C:inactive}(Run: #4#/8, Round: #5#){}",
                },
            },
            j_srm_sr_briar_snare = {
                name = "Briar Snare",
                text = {
                    "If played hand has {C:attention}#1#{} or fewer cards,",
                    "gain {C:chips}+#2#{} Chips, {C:mult}+#3#{} Mult, and {C:green}Vine{}",
                    "While {C:green}Vine{} is active, gain {C:mult}+#4#{} Mult",
                    "per card held in hand",
                },
            },
            j_srm_sr_eclipse_catalyst = {
                name = "Eclipse Catalyst",
                text = {
                    "With {C:attention}2{} distinct marks active,",
                    "gain {X:mult,C:white}X#1#{} Mult; with {C:attention}3+{} marks,",
                    "gain {X:mult,C:white}X#2#{} Mult without consuming marks",
                    "{C:inactive}(Active distinct marks: #3#){}",
                },
            },
            j_srm_sr_astral_forge = {
                name = "Astral Forge",
                text = {
                    "{C:chips}+#1#{} Chips per {C:purple}Astral{} card",
                    "used this run {C:inactive}(Currently {}{C:chips}+#2#{}{C:inactive}){}",
                    "Forges {C:attention}1{} free {C:purple}Astral{} card at end",
                    "of round if a reaction triggered",
                },
            },
        },
        Back = {
            b_srm_sr_astrolabe = {
                name = "Astrolabe Deck",
                text = {
                    "{C:red}+#1#{} discard every round",
                    "Start with {C:money}$#2#{} extra,",
                    "{C:green}Aoiro{} and {C:purple}Briar Bind{}",
                },
            },
            b_srm_sr_glacial_mirror = {
                name = "Glacial Mirror Deck",
                text = {
                    "{C:blue}+#1#{} hand every round",
                    "Start primed with {C:chips}2 Frost{} stacks",
                    "and {C:purple}Frost Seal{}",
                },
            },
            b_srm_sr_wildfire_forge = {
                name = "Wildfire Forge Deck",
                text = {
                    "Start with {C:money}$#1#{} extra,",
                    "{C:red}Flame Streak 2{}, and",
                    "{C:attention}Elemental Crucible{} voucher",
                },
            },
            b_srm_sr_rift_chasm = {
                name = "Rift Chasm Deck",
                text = {
                    "{C:red}+#1#{} discard, {C:attention}-#2#{} hand size",
                    "Start with {C:purple}Rift Chasm{}",
                    "and {C:purple}Rift Shift{}",
                },
            },
            b_srm_sr_tree_deck = {
                name = "Shattered Realms Tree Deck",
                text = {
                    "Start with {C:money}$#1#{}, all 5 marks,",
                    "and {C:purple}World Tree Seed{}",
                    "Primes 1 mark each Blind",
                },
            },
        },
        srm_Astral = {
            c_srm_sr_frost_seal = {
                name = "Frost Seal",
                text = {
                    "Convert up to {C:attention}#1#{} selected cards",
                    "to {C:spades}Spades{} and gain",
                    "{C:chips}+#2#{} Frost stacks and a Frost mark",
                },
            },
            c_srm_sr_wildfire_scroll = {
                name = "Wildfire Scroll",
                text = {
                    "Convert up to {C:attention}#1#{} selected cards",
                    "to {C:hearts}Hearts{} and gain",
                    "{C:red}+#2#{} Flame Streak and a Flame mark",
                },
            },
            c_srm_sr_rift_shift = {
                name = "Rift Shift",
                text = {
                    "Destroy {C:attention}#1#{} selected card,",
                    "apply {C:purple}2 Rift{} marks,",
                    "and gain {C:money}$#2#{}",
                },
            },
            c_srm_sr_briar_bind = {
                name = "Briar Bind",
                text = {
                    "Enhance up to {C:attention}#1#{} selected cards",
                    "into {C:attention}Stone Cards{} and apply",
                    "{C:green}+#2# Vine{} and {C:attention}+1 Wall{} marks",
                },
            },
            c_srm_sr_storm_call = {
                name = "Storm Call",
                text = {
                    "Apply {C:red}Flame{} and {C:chips}Frost{} marks,",
                    "retrigger final scored card this round,",
                    "and gain {C:blue}+#1#{} hand in Blind",
                },
            },
            c_srm_sr_world_tree_seed = {
                name = "World Tree Seed",
                text = {
                    "Apply {C:attention}1{} mark of all 5 Elements",
                    "and summon a random SR Joker",
                    "{C:inactive}(Grants {}{C:money}$#1#{}{C:inactive} if Joker slots full){}",
                },
            },
        },
        Voucher = {
            v_srm_sr_astrolabe_lens = {
                name = "Astrolabe Lens",
                text = {
                    "{C:attention}+#1#{} consumable slot",
                    "{C:purple}Astral{} cards appear {C:attention}#2#X{}",
                    "more frequently in the shop",
                },
            },
            v_srm_sr_celestial_observatory = {
                name = "Celestial Observatory",
                text = {
                    "At the start of each Blind, create",
                    "{C:attention}#1#{} free {C:purple}Astral{} card {C:inactive}(if room){}",
                    "and prime {C:attention}#2#{} Elemental Mark",
                },
            },
            v_srm_sr_elemental_crucible = {
                name = "Elemental Crucible",
                text = {
                    "Elemental Chain Reactions gain",
                    "{C:attention}+#1#%{} bonus Chips and Mult,",
                    "plus {X:mult,C:white}+X#2#{} reaction XMult",
                },
            },
            v_srm_sr_catalyst_nexus = {
                name = "Catalyst Nexus",
                text = {
                    "First {C:attention}#1#{} mark consumed each round",
                    "echoes free; {C:attention}Shattered Realms Tree{}",
                    "and {C:purple}Eclipse{} gain {X:mult,C:white}+X#2#{} Mult",
                },
            },
        },
        Blind = {
            bl_srm_sr_star_colossus = {
                name = "Star Colossus",
                text = {
                    "Halves base Chips & Mult until",
                    "#1# Elemental Reaction triggers",
                },
            },
            bl_srm_sr_permafrost_sovereign = {
                name = "Permafrost Sovereign",
                text = {
                    "All Face cards are debuffed",
                    "until a Flame mark thaws them",
                },
            },
            bl_srm_sr_eclipse_warden = {
                name = "Eclipse Warden",
                text = {
                    "Hands with #1#+ cards lose #2#% Mult",
                    "without Rift or Vine; drains marks",
                },
            },
        },
    },
    misc = {
        challenge_names = {
            c_srm_sr_frozen_bridge = "Frozen Bridge",
            c_srm_sr_wildfire_chain = "Wildfire Chain",
            c_srm_sr_rift_architect = "Rift Architect",
            c_srm_sr_five_heroes = "Five-Hero Convergence",
            c_srm_sr_colossus_gauntlet = "Colossus Gauntlet",
        },
        v_text = {
            ch_c_srm_frozen_bridge = {
                "Tight hand size trial with eternal Hakuto and Glacial Bridge.",
            },
            ch_c_srm_wildfire_chain = {
                "Ignite Vine Burn chains with eternal Sekien, Aoiro, and Elemental Crucible.",
            },
            ch_c_srm_rift_architect = {
                "Sculpt a lean deck with Shadow, Rift Chasm, and two Rift Shifts.",
            },
            ch_c_srm_five_heroes = {
                "Command all five iconic Shattered Realms Heroes from Ante 1.",
            },
            ch_c_srm_colossus_gauntlet = {
                "Master multi-element chains with the Legendary Shattered Realms Tree.",
            },
        },
        labels = {
            srm_astral = "Astral",
        },
        dictionary = {
            k_srm_astral = "Astral",
            b_srm_astral_cards = "Astral Cards",
            srm_tab_guide = "Chain Matrix",
            srm_tab_about = "About SR",
            srm_guide_title = "Elemental Chain Simulator & Synergy Matrix",
            srm_sim_heading = "Pick Element A + B to preview Chain Reaction",
            srm_guide_reactions_heading = "8 Elemental Chain Reactions",
            srm_guide_heroes_heading = "5 Shattered Realms Heroes",
            srm_about_title = "Shattered Realms: Elemental Chains (v1.0.0)",
            srm_about_desc = "Balatro Steamodded v1.0.0~BETA mod inspired by Shattered Realms.",
            srm_about_scope = "Runs locally with zero telemetry or network calls until you click a link.",
            srm_elem_flame = "Flame",
            srm_elem_flame_desc = "Hearts & Diamonds build wildfire Mult streaks.",
            srm_elem_frost = "Frost",
            srm_elem_frost_desc = "Spades & Clubs stack frost toward XMult shatters.",
            srm_elem_wall = "Wall",
            srm_elem_wall_desc = "Stone/Steel high-ground & remaining discards fortify Chips.",
            srm_elem_vine = "Vine",
            srm_elem_vine_desc = "Low ranks & compact hands grow briars and prime detonations.",
            srm_elem_rift = "Rift",
            srm_elem_rift_desc = "Displacement, discards & destroyed cards trigger echoes.",
            srm_hero_hakuto = "Hakuto (Frost Mirror)",
            srm_hero_hakuto_role = "Clubs/Spades stack Frost -> 3-stack X1.5 Shatter burst.",
            srm_hero_sekien = "Sekien (Phoenix Flame)",
            srm_hero_sekien_role = "Red-suit Wildfire + Vine Burn + 1x Phoenix Rebirth save.",
            srm_hero_shadow = "Shadow (Rift Stalker)",
            srm_hero_shadow_role = "1-2 card High Card/Pair retrigger + copies rightmost element.",
            srm_hero_aoiro = "Aoiro (Briar Warden)",
            srm_hero_aoiro_role = "Low ranks (2-5) scale Chips/Mult + heals +1 Discard/round.",
            srm_hero_kaijin = "Kaijin (Ash Alchemist)",
            srm_hero_kaijin_role = "Discards transmute suits into marks & scale Alchemy XMult.",
            srm_react_wildfire = "Wildfire",
            srm_react_wildfire_desc = "Red suits build permanent Mult and Flame Streak.",
            srm_react_vine_burn = "Vine Burn",
            srm_react_vine_burn_desc = "Flame detonates Vine for X1.5 Mult (X1.75 at streak 6+).",
            srm_react_frost_shatter = "Frost Shatter",
            srm_react_frost_shatter_desc = "3 Frost stacks burst for +120 Chips, +12 Mult, X1.5 Mult.",
            srm_react_steam_vent = "Steam Vent",
            srm_react_steam_vent_desc = "Flame + Frost collide for +80 Chips, +15 Mult, X1.75 Mult.",
            srm_react_wall_bastion = "Wall Bastion",
            srm_react_wall_bastion_desc = "Discard Chips + final-hand Shield + Stone/Steel X1.25.",
            srm_react_briar_growth = "Briar Growth",
            srm_react_briar_growth_desc = "Low ranks/hands grow permanent stats & heal discards.",
            srm_react_rift_knock = "Rift Knock",
            srm_react_rift_knock_desc = "Discard Mult charge, card-destruction scaling & retriggers.",
            srm_react_eclipse_convergence = "Eclipse Convergence",
            srm_react_eclipse_convergence_desc = "2+ distinct marks resonate for X2.0-X2.5 without spending.",
            srm_sim_wildfire = "Red suits escalate Flame Streak & Wildfire Mult.",
            srm_sim_vine_burn = "Detonates Vine mark for X1.5 Mult (X1.75 at streak 6+).",
            srm_sim_steam_vent = "Thermal burst: +80 Chips, +15 Mult, X1.75 Mult.",
            srm_sim_forge_wall = "Flame + Wall sustain 2 distinct marks for Eclipse X2.0.",
            srm_sim_rift_flare = "Rift retriggers final Flame card to double Wildfire scaling.",
            srm_sim_frost_shatter = "3 Frost stacks shatter for +120 Chips, +12 Mult, X1.5 Mult.",
            srm_sim_glacial_wall = "Frost + Wall fortify Chips while keeping discards high.",
            srm_sim_frost_briar = "Low-rank Spades/Clubs trigger both Frost stacks & Briar growth.",
            srm_sim_frost_rift = "Rift retriggers final Spade/Club for instant double Frost stack.",
            srm_sim_wall_bastion = "Remaining discards + Stone/Steel high-ground grant X1.25 each.",
            srm_sim_briar_wall = "Briar Bind turns cards into Stone + Vine to fuel Tectonic Wall.",
            srm_sim_tectonic_rift = "Wall + Rift marks ignite Eclipse Convergence without spending.",
            srm_sim_briar_growth = "Low-rank 2-5 hands scale Aoiro and heal +1 Discard/round.",
            srm_sim_rift_snare = "Compact 1-2 card hands trigger Shadow & Briar Snare together.",
            srm_sim_rift_eclipse = "Rift Shift destroys cards for Rift Chasm +X0.35 XMult.",
            srm_msg_wildfire = "Wildfire!",
            srm_msg_vine_burn = "Vine Burn!",
            srm_msg_frost_shatter = "Frost Shatter!",
            srm_msg_frost_bridge = "Frost +1",
            srm_msg_steam_vent = "Steam Vent!",
            srm_msg_wall_bastion = "Bastion!",
            srm_msg_wall_shield = "Bastion Shield!",
            srm_msg_highground = "High Ground!",
            srm_msg_vine_mark = "Vine Mark",
            srm_msg_briar_heal = "+1 Discard!",
            srm_msg_rift_charge = "Rift +Mult",
            srm_msg_rift_knock = "Rift Knock!",
            srm_msg_rift_step = "Rift Step!",
            srm_msg_rift_chasm = "Rift Chasm!",
            srm_msg_ash_alchemy = "Ash Alchemy!",
            srm_msg_phoenix_rebirth = "Phoenix Rebirth!",
            srm_msg_starlight_echo = "Starlight!",
            srm_msg_eclipse = "Eclipse!",
            srm_msg_astral_forged = "+1 Astral!",
            srm_msg_tree_resonance = "Resonance!",
            srm_status_ready = "Ready",
            srm_status_used = "Used",
            srm_status_none = "None",
            srm_link_demo = "Play Offline Tactical Demo",
            srm_link_portal = "Visit Shattered Realms Portal",
            srm_link_hoshivel = "Visit Hoshivel Official Site",
            srm_link_repo = "View sr-balatro on GitHub",
            srm_link_sr_mc = "Explore sr-mc (Minecraft)",
            srm_link_sr_mini = "Explore sr-mini (Mini Tactics)",
            srm_link_sr_wallpaper = "Explore sr-wallpaper",
            srm_link_issues = "Report Issues on GitHub",
        },
    },
}
