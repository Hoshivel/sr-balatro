return {
    descriptions = {
        Joker = {
            j_srm_sr_flame = {
                name = "赤焰 · 燎原小丑",
                text = {
                    "每張計分的{C:hearts}紅心{}或{C:diamonds}方塊{}",
                    "永久獲得{C:mult}+#1#{}倍率",
                    "{C:inactive}（目前{C:mult}+#2#{C:inactive}倍率，連擊 #4#）{}",
                    "引爆{C:green}荊棘{}獲得{X:mult,C:white}X#3#{}倍率{C:inactive}（6+達X1.75）{}",
                },
            },
            j_srm_sr_frost = {
                name = "白棠 · 寒霜小丑",
                text = {
                    "計分的{C:spades}黑桃{}和{C:clubs}梅花{}",
                    "累積{C:chips}寒霜{}層數{C:inactive}（#1#/3）{}",
                    "達到3層觸發{C:chips}碎冰{}",
                    "獲得{C:chips}+#2#{}籌碼與{C:mult}+#3#{}倍率",
                },
            },
            j_srm_sr_wall = {
                name = "碎界 · 築牆小丑",
                text = {
                    "每剩餘1次棄牌獲得{C:chips}+#1#{}籌碼",
                    "{C:inactive}（目前{C:chips}+#2#{C:inactive}籌碼）{}",
                    "本回合最後一次出牌時",
                    "獲得{C:chips}+#3#{}壁壘護盾籌碼{C:inactive}（#4#）{}",
                },
            },
            j_srm_sr_vine = {
                name = "青蘿 · 荊棘小丑",
                text = {
                    "為打出的牌型附加{C:green}荊棘{}印記",
                    "用於觸發赤焰與界躍連鎖",
                    "若打出牌數不超過{C:attention}#1#{}張",
                    "額外獲得{C:chips}+#2#{}籌碼",
                },
            },
            j_srm_sr_rift = {
                name = "界躍 · 震退小丑",
                text = {
                    "每次棄牌蓄力{C:mult}+#1#{}倍率",
                    "{C:inactive}（已蓄力{C:mult}+#2#{C:inactive}倍率）{}",
                    "存在元素印記時，重新觸發",
                    "最後一張計分牌1次",
                },
            },
            j_srm_sr_tree = {
                name = "碎界樹 · 星盤共鳴",
                text = {
                    "本回合每觸發1種不同",
                    "元素反應獲得{X:mult,C:white}X#1#{}倍率",
                    "{C:inactive}（目前{X:mult,C:white}X#2#{C:inactive}倍率）{}",
                    "{C:inactive}（本回合反應數：#3#）{}",
                },
            },
        },
        Back = {
            b_srm_sr_astrolabe = {
                name = "碎界星盤牌組",
                text = {
                    "每回合{C:red}+#1#{}次棄牌",
                    "開局額外獲得{C:money}$#2#{}",
                    "開局自帶{C:green}青蘿 · 荊棘小丑{}",
                },
            },
            b_srm_sr_frostfire = {
                name = "霜焰斷橋牌組",
                text = {
                    "每回合{C:blue}+#1#{}次出牌",
                    "開局額外獲得{C:money}$#2#{}",
                    "開局預充寒霜與赤焰動勢",
                },
            },
        },
    },
    misc = {
        challenge_names = {
            c_srm_sr_chain_trial = "元素連鎖試煉",
            c_srm_sr_glass_bridge = "霜焰斷橋挑戰",
        },
        v_text = {
            ch_c_srm_chain_trial = {
                "開局擁有永恆赤焰與荊棘小丑。",
            },
            ch_c_srm_glass_bridge = {
                "緊湊手牌挑戰，開局擁有寒霜與界躍小丑。",
            },
        },
        dictionary = {
            srm_tab_guide = "元素指南",
            srm_tab_about = "關於碎界",
            srm_guide_title = "元素連鎖反應指南",
            srm_guide_elements_heading = "元素印記",
            srm_guide_reactions_heading = "連鎖反應",
            srm_about_title = "碎界：元素連鎖（Shattered Realms）",
            srm_about_desc = "受《碎界》啟發的 Balatro Steamodded 模組。",
            srm_about_scope = "純本機運作，點擊外部連結前不會進行任何聯網請求。",
            srm_elem_flame = "赤焰",
            srm_elem_flame_desc = "紅心與方塊累積燎原倍率連擊。",
            srm_elem_frost = "寒霜",
            srm_elem_frost_desc = "黑桃與梅花疊加寒霜觸發碎冰。",
            srm_elem_wall = "築牆",
            srm_elem_wall_desc = "剩餘棄牌轉化為籌碼並在末手提供護盾。",
            srm_elem_vine = "荊棘",
            srm_elem_vine_desc = "標記牌型以引爆赤焰與界躍連鎖。",
            srm_elem_rift = "界躍",
            srm_elem_rift_desc = "棄牌蓄力倍率並重觸發末張計分牌。",
            srm_react_wildfire = "燎原",
            srm_react_wildfire_desc = "紅色花色持續疊加赤焰倍率連擊。",
            srm_react_vine_burn = "蔓燃",
            srm_react_vine_burn_desc = "赤焰引爆荊棘印記，X1.5倍率（連擊6+達X1.75）。",
            srm_react_frost_shatter = "碎冰",
            srm_react_frost_shatter_desc = "3層寒霜爆發，+120籌碼與+12倍率。",
            srm_react_wall_bastion = "壁壘",
            srm_react_wall_bastion_desc = "剩餘棄牌增益籌碼，回合末手額外+60護盾籌碼。",
            srm_react_rift_knock = "震退",
            srm_react_rift_knock_desc = "每次棄牌行動蓄力倍率，並重觸發被標記的末張牌。",
            srm_msg_wildfire = "燎原！",
            srm_msg_vine_burn = "蔓燃！",
            srm_msg_frost_shatter = "碎冰！",
            srm_msg_wall_bastion = "壁壘！",
            srm_msg_wall_shield = "壁壘護盾！",
            srm_msg_vine_mark = "荊棘印記",
            srm_msg_rift_charge = "界躍蓄力",
            srm_msg_rift_knock = "震退重觸！",
            srm_msg_tree_resonance = "星盤共鳴！",
            srm_status_ready = "就緒",
            srm_status_used = "已觸發",
            srm_link_demo = "遊玩離線戰術試玩版",
            srm_link_portal = "前往 Shattered Realms 官網",
            srm_link_sr_mc = "查看 sr-mc（Minecraft 模組）",
            srm_link_sr_mini = "查看 sr-mini（輕量戰術）",
            srm_link_sr_wallpaper = "查看 sr-wallpaper（動態桌布）",
            srm_link_issues = "在 GitHub 回報問題",
        },
    },
}
