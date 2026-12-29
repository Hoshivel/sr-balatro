return {
    descriptions = {
        Joker = {
            j_srm_sr_flame = {
                name = "赤焰 · 燎原小丑",
                text = {
                    "每张计分的{C:hearts}红心{}或{C:diamonds}方块{}",
                    "永久获得{C:mult}+#1#{}倍率",
                    "{C:inactive}（当前{C:mult}+#2#{C:inactive}倍率，连击 #4#）{}",
                    "引爆{C:green}荆棘{}获得{X:mult,C:white}X#3#{}倍率{C:inactive}（6+达X1.75）{}",
                },
            },
            j_srm_sr_frost = {
                name = "白棠 · 寒霜小丑",
                text = {
                    "计分的{C:spades}黑桃{}和{C:clubs}梅花{}",
                    "累积{C:chips}寒霜{}层数{C:inactive}（#1#/3）{}",
                    "达到3层触发{C:chips}碎冰{}",
                    "获得{C:chips}+#2#{}筹码与{C:mult}+#3#{}倍率",
                },
            },
            j_srm_sr_wall = {
                name = "碎界 · 筑墙小丑",
                text = {
                    "每剩余1次弃牌获得{C:chips}+#1#{}筹码",
                    "{C:inactive}（当前{C:chips}+#2#{C:inactive}筹码）{}",
                    "本回合最后一次出牌时",
                    "获得{C:chips}+#3#{}壁垒护盾筹码{C:inactive}（#4#）{}",
                },
            },
            j_srm_sr_vine = {
                name = "青萝 · 荆棘小丑",
                text = {
                    "为打出的牌型附加{C:green}荆棘{}印记",
                    "用于触发赤焰与界跃连锁",
                    "若打出牌数不超过{C:attention}#1#{}张",
                    "额外获得{C:chips}+#2#{}筹码",
                },
            },
            j_srm_sr_rift = {
                name = "界跃 · 震退小丑",
                text = {
                    "每次弃牌蓄力{C:mult}+#1#{}倍率",
                    "{C:inactive}（已蓄力{C:mult}+#2#{C:inactive}倍率）{}",
                    "存在元素印记时，重新触发",
                    "最后一张计分牌1次",
                },
            },
            j_srm_sr_tree = {
                name = "碎界树 · 星盘共鸣",
                text = {
                    "本回合每触发1种不同",
                    "元素反应获得{X:mult,C:white}X#1#{}倍率",
                    "{C:inactive}（当前{X:mult,C:white}X#2#{C:inactive}倍率）{}",
                    "{C:inactive}（本回合反应数：#3#）{}",
                },
            },
        },
        Back = {
            b_srm_sr_astrolabe = {
                name = "碎界星盘牌组",
                text = {
                    "每回合{C:red}+#1#{}次弃牌",
                    "开局额外获得{C:money}$#2#{}",
                    "开局自带{C:green}青萝 · 荆棘小丑{}",
                },
            },
            b_srm_sr_frostfire = {
                name = "霜焰断桥牌组",
                text = {
                    "每回合{C:blue}+#1#{}次出牌",
                    "开局额外获得{C:money}$#2#{}",
                    "开局预充寒霜与赤焰动势",
                },
            },
        },
    },
    misc = {
        challenge_names = {
            c_srm_sr_chain_trial = "元素连锁试炼",
            c_srm_sr_glass_bridge = "霜焰断桥挑战",
        },
        v_text = {
            ch_c_srm_chain_trial = {
                "开局拥有永恒赤焰与荆棘小丑。",
            },
            ch_c_srm_glass_bridge = {
                "紧凑手牌挑战，开局拥有寒霜与界跃小丑。",
            },
        },
        dictionary = {
            srm_tab_guide = "元素指南",
            srm_tab_about = "关于碎界",
            srm_guide_title = "元素连锁反应指南",
            srm_guide_elements_heading = "元素印记",
            srm_guide_reactions_heading = "连锁反应",
            srm_about_title = "碎界：元素连锁（Shattered Realms）",
            srm_about_desc = "受《碎界》启发的 Balatro Steamodded 模组。",
            srm_about_scope = "纯本地运行，点击外部链接前不会进行任何联网请求。",
            srm_elem_flame = "赤焰",
            srm_elem_flame_desc = "红心与方块累积燎原倍率连击。",
            srm_elem_frost = "寒霜",
            srm_elem_frost_desc = "黑桃与梅花叠加寒霜触发碎冰。",
            srm_elem_wall = "筑墙",
            srm_elem_wall_desc = "剩余弃牌转化为筹码并在末手提供护盾。",
            srm_elem_vine = "荆棘",
            srm_elem_vine_desc = "标记牌型以引爆赤焰与界跃连锁。",
            srm_elem_rift = "界跃",
            srm_elem_rift_desc = "弃牌蓄力倍率并重触发末张计分牌。",
            srm_react_wildfire = "燎原",
            srm_react_wildfire_desc = "红色花色持续叠加赤焰倍率连击。",
            srm_react_vine_burn = "蔓燃",
            srm_react_vine_burn_desc = "赤焰引爆荆棘印记，X1.5倍率（连击6+达X1.75）。",
            srm_react_frost_shatter = "碎冰",
            srm_react_frost_shatter_desc = "3层寒霜爆发，+120筹码与+12倍率。",
            srm_react_wall_bastion = "壁垒",
            srm_react_wall_bastion_desc = "剩余弃牌增益筹码，回合末手额外+60护盾筹码。",
            srm_react_rift_knock = "震退",
            srm_react_rift_knock_desc = "每次弃牌行动蓄力倍率，并重触发被标记的末张牌。",
            srm_msg_wildfire = "燎原！",
            srm_msg_vine_burn = "蔓燃！",
            srm_msg_frost_shatter = "碎冰！",
            srm_msg_wall_bastion = "壁垒！",
            srm_msg_wall_shield = "壁垒护盾！",
            srm_msg_vine_mark = "荆棘印记",
            srm_msg_rift_charge = "界跃蓄力",
            srm_msg_rift_knock = "震退重触！",
            srm_msg_tree_resonance = "星盘共鸣！",
            srm_status_ready = "就绪",
            srm_status_used = "已触发",
            srm_link_demo = "游玩离线战术试玩版",
            srm_link_portal = "前往 Shattered Realms 官网",
            srm_link_sr_mc = "查看 sr-mc（Minecraft 模组）",
            srm_link_sr_mini = "查看 sr-mini（轻量战术）",
            srm_link_sr_wallpaper = "查看 sr-wallpaper（动态壁纸）",
            srm_link_issues = "在 GitHub 反馈问题",
        },
    },
}
