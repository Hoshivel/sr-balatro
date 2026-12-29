return {
    descriptions = {
        Joker = {
            j_srm_sr_flame = {
                name = "Crimson Flame",
                text = {
                    "Gains {C:mult}+#1#{} Mult when each",
                    "{C:hearts}Heart{} or {C:diamonds}Diamond{} scores",
                    "{C:inactive}(Currently {C:mult}+#2#{C:inactive} Mult, Streak #4#){}",
                    "Detonates {C:green}Vine{} for {X:mult,C:white}X#3#{} Mult {C:inactive}(X1.75 at 6+){}",
                },
            },
            j_srm_sr_frost = {
                name = "Bai Tang Frost",
                text = {
                    "Scored {C:spades}Spades{} and {C:clubs}Clubs{}",
                    "add {C:chips}Frost{} stacks {C:inactive}(#1#/3){}",
                    "At 3 stacks, trigger {C:chips}Shatter{}",
                    "for {C:chips}+#2#{} Chips and {C:mult}+#3#{} Mult",
                },
            },
            j_srm_sr_wall = {
                name = "Realms Bastion",
                text = {
                    "{C:chips}+#1#{} Chips per remaining discard",
                    "{C:inactive}(Currently {C:chips}+#2#{C:inactive} Chips){}",
                    "On round's final hand, gain",
                    "{C:chips}+#3#{} Shield Chips {C:inactive}(#4#){}",
                },
            },
            j_srm_sr_vine = {
                name = "Thorn Vine",
                text = {
                    "Marks played hands with {C:green}Vine{}",
                    "to prime Flame and Rift chains",
                    "If played hand has {C:attention}#1#{} or fewer",
                    "cards, gain {C:chips}+#2#{} Chips",
                },
            },
            j_srm_sr_rift = {
                name = "Rift Pulse",
                text = {
                    "Each discard charges {C:mult}+#1#{} Mult",
                    "{C:inactive}(Stored {C:mult}+#2#{C:inactive} Mult){}",
                    "Retriggers final scored card once",
                    "when an elemental mark is active",
                },
            },
            j_srm_sr_tree = {
                name = "Shattered Realms Tree",
                text = {
                    "{X:mult,C:white}X#1#{} Mult for each distinct",
                    "elemental reaction triggered",
                    "this round {C:inactive}(Currently {X:mult,C:white}X#2#{C:inactive}){}",
                    "{C:inactive}(Reactions this round: #3#){}",
                },
            },
        },
        Back = {
            b_srm_sr_astrolabe = {
                name = "Astrolabe Deck",
                text = {
                    "{C:red}+#1#{} discard every round",
                    "Start with {C:money}$#2#{} extra",
                    "Begin run with {C:green}Thorn Vine{}",
                },
            },
            b_srm_sr_frostfire = {
                name = "Frostfire Bridge",
                text = {
                    "{C:blue}+#1#{} hand every round",
                    "Start with {C:money}$#2#{} extra",
                    "Begin primed with Frost & Flame",
                },
            },
        },
    },
    misc = {
        challenge_names = {
            c_srm_sr_chain_trial = "Elemental Chain Trial",
            c_srm_sr_glass_bridge = "Frostfire Bridge Trial",
        },
        v_text = {
            ch_c_srm_chain_trial = {
                "Start with eternal Crimson Flame and Thorn Vine.",
            },
            ch_c_srm_glass_bridge = {
                "Tight hand size challenge with Frost and Rift.",
            },
        },
        dictionary = {
            srm_tab_guide = "Elemental Guide",
            srm_tab_about = "About SR",
            srm_guide_title = "Elemental Chain Guide",
            srm_guide_elements_heading = "Elemental Marks",
            srm_guide_reactions_heading = "Chain Reactions",
            srm_about_title = "Shattered Realms: Elemental Chains",
            srm_about_desc = "Balatro Steamodded mod inspired by Shattered Realms.",
            srm_about_scope = "Runs locally with no accounts or network calls until you click a link.",
            srm_elem_flame = "Flame",
            srm_elem_flame_desc = "Hearts & Diamonds build wildfire Mult streaks.",
            srm_elem_frost = "Frost",
            srm_elem_frost_desc = "Spades & Clubs stack frost toward shatter bursts.",
            srm_elem_wall = "Wall",
            srm_elem_wall_desc = "Remaining discards fortify Chips and shield final hands.",
            srm_elem_vine = "Vine",
            srm_elem_vine_desc = "Marks hands to prime Flame and Rift chains.",
            srm_elem_rift = "Rift",
            srm_elem_rift_desc = "Discards charge Mult and retrigger marked finales.",
            srm_react_wildfire = "Wildfire",
            srm_react_wildfire_desc = "Flame streak grants scaling Mult on red suits.",
            srm_react_vine_burn = "Vine Burn",
            srm_react_vine_burn_desc = "Flame consumes Vine mark for X1.5 Mult (X1.75 at streak 6+).",
            srm_react_frost_shatter = "Frost Shatter",
            srm_react_frost_shatter_desc = "3 Frost stacks burst for +120 Chips and +12 Mult.",
            srm_react_wall_bastion = "Wall Bastion",
            srm_react_wall_bastion_desc = "Discard Chips plus +60 Shield Chips on the round's final hand.",
            srm_react_rift_knock = "Rift Knock",
            srm_react_rift_knock_desc = "Once-per-discard Mult charge and final card retrigger.",
            srm_msg_wildfire = "Wildfire!",
            srm_msg_vine_burn = "Vine Burn!",
            srm_msg_frost_shatter = "Frost Shatter!",
            srm_msg_wall_bastion = "Bastion!",
            srm_msg_wall_shield = "Bastion Shield!",
            srm_msg_vine_mark = "Vine Mark",
            srm_msg_rift_charge = "Rift +Mult",
            srm_msg_rift_knock = "Rift Knock!",
            srm_msg_tree_resonance = "Resonance!",
            srm_status_ready = "Ready",
            srm_status_used = "Used",
            srm_link_demo = "Play Offline Tactical Demo",
            srm_link_portal = "Visit Shattered Realms Portal",
            srm_link_sr_mc = "Explore sr-mc (Minecraft)",
            srm_link_sr_mini = "Explore sr-mini (Mini Tactics)",
            srm_link_sr_wallpaper = "Explore sr-wallpaper",
            srm_link_issues = "Report Issues on GitHub",
        },
    },
}
