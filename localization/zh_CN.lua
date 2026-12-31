return {
    descriptions = {
        Joker = {
            j_srm_sr_hakuto = {
                name = "白棠 · 霜镜",
                text = {
                    "计分的{C:spades}黑桃{}与{C:clubs}梅花{}累积",
                    "{C:chips}寒霜{}层数{C:inactive}（#1#/3）{}",
                    "达3层触发{C:chips}碎冰{}爆发：",
                    "{C:chips}+#2#{}筹码、{C:mult}+#3#{}倍率、{X:mult,C:white}X#4#{}倍率",
                },
            },
            j_srm_sr_sekien = {
                name = "赤炎 · 凤凰焰",
                text = {
                    "计分的{C:hearts}红心{}与{C:diamonds}方块{}永久获得",
                    "{C:mult}+#1#{}倍率{C:inactive}（当前{}{C:mult}+#2#{}{C:inactive}）{}",
                    "引爆{C:green}荆棘{}获得{X:mult,C:white}X#3#{}倍率",
                    "{C:attention}凤凰涅槃{}每局免死一次{C:inactive}（#4#）{}",
                },
            },
            j_srm_sr_shadow = {
                name = "暗影 · 裂隙行者",
                text = {
                    "1至2张{C:attention}高牌{}或{C:attention}对子{}获得",
                    "{C:mult}+#1#{}倍率并重触发末张牌",
                    "复制最右侧元素{C:inactive}（#3#）{}",
                    "界跃时额外获得{X:mult,C:white}X#2#{}倍率",
                },
            },
            j_srm_sr_aoiro = {
                name = "青萝 · 荆棘守望",
                text = {
                    "标记{C:green}荆棘{}；计分{C:attention}2至5{}点牌",
                    "永久获得{C:chips}+#1#{}筹码与{C:mult}+#2#{}倍率",
                    "{C:inactive}（当前{}{C:chips}+#3#{}{C:inactive}筹码，{}{C:mult}+#4#{}{C:inactive}倍率）{}",
                    "2张以上低点牌回复{C:red}+1{}弃牌{C:inactive}（每回合，#5#）{}",
                },
            },
            j_srm_sr_kaijin = {
                name = "灰烬 · 余烬炼金师",
                text = {
                    "每次弃牌蓄力{C:mult}+#1#{}倍率{C:inactive}（已存+#4#）{}",
                    "并将弃牌花色转化为元素印记",
                    "单次弃掉{C:attention}2种以上{}花色获得{X:mult,C:white}+X#2#{}倍率",
                    "{C:inactive}（当前{}{X:mult,C:white}X#3#{}{C:inactive}倍率）{}",
                },
            },
            j_srm_sr_glacial_bridge = {
                name = "冰晶断桥",
                text = {
                    "每层生效中的{C:chips}寒霜{}印记与层数",
                    "提供{C:chips}+#1#{}筹码{C:inactive}（当前{}{C:chips}+#2#{}{C:inactive}）{}",
                    "打出{C:attention}顺子{}或{C:attention}同花{}时",
                    "获得{C:chips}+1{}寒霜印记与层数{C:inactive}（层数上限3）{}",
                },
            },
            j_srm_sr_wildfire_engine = {
                name = "燎原炉心",
                text = {
                    "每1点{C:red}赤焰连击{}提供{C:mult}+#1#{}倍率",
                    "{C:inactive}（连击 #3#，当前{}{C:mult}+#2#{}{C:inactive}倍率）{}",
                    "计分{C:attention}3张以上{}红色花色牌时",
                    "额外点燃1层{C:red}燎原{}连击",
                },
            },
            j_srm_sr_steam_vent = {
                name = "蒸腾裂口",
                text = {
                    "{C:red}赤焰{}与{C:chips}寒霜{}印记交会时",
                    "触发{C:chips}+#1#{}筹码、{C:mult}+#2#{}倍率、{X:mult,C:white}X#3#{}倍率",
                    "否则红黑花色同时计分时",
                    "获得{C:chips}+#4#{}筹码与{C:mult}+#5#{}倍率",
                },
            },
            j_srm_sr_tectonic_wall = {
                name = "断层高壁",
                text = {
                    "每余弃牌{C:chips}+#1#{}筹码{C:inactive}（+#2#）{}；末手{C:chips}+#3#{}{C:inactive}（#5#）{}",
                    "计分或手牌中的{C:attention}石头牌{}与{C:attention}钢铁牌{}",
                    "触发高地优势{X:mult,C:white}X#4#{}倍率",
                    "并附加{C:attention}筑墙{}印记",
                },
            },
            j_srm_sr_rift_chasm = {
                name = "裂隙深渊",
                text = {
                    "本局每{C:purple}摧毁{}1张游戏牌",
                    "永久获得{X:mult,C:white}+X#1#{}倍率",
                    "并附加裂隙印记",
                    "{C:inactive}（当前{}{X:mult,C:white}X#2#{}{C:inactive}倍率）{}",
                },
            },
            j_srm_sr_starlight_conduit = {
                name = "星辉导管",
                text = {
                    "重新触发符合当前连锁元素的",
                    "计分牌{C:attention}#1#{}次",
                    "{C:inactive}（当前元素：{}{C:attention}#2#{}{C:inactive}）{}",
                },
            },
            j_srm_sr_tree = {
                name = "碎界树 · 世界中枢",
                text = {
                    "本局每种不同元素反应{X:mult,C:white}+X#1#{}倍率",
                    "本回合每种反应再{X:mult,C:white}+X#2#{}倍率",
                    "{C:inactive}（当前{}{X:mult,C:white}X#3#{}{C:inactive}倍率）{}",
                    "{C:inactive}（本局：#4#/8，本回合：#5#）{}",
                },
            },
            j_srm_sr_briar_snare = {
                name = "棘网罗阵",
                text = {
                    "打出牌数不超过{C:attention}#1#{}张时",
                    "获得{C:chips}+#2#{}筹码、{C:mult}+#3#{}倍率与{C:green}荆棘{}",
                    "场上有{C:green}荆棘{}时，每张剩余手牌",
                    "额外提供{C:mult}+#4#{}倍率",
                },
            },
            j_srm_sr_eclipse_catalyst = {
                name = "蚀界催化核",
                text = {
                    "同时存在{C:attention}2{}种元素印记时",
                    "获得{X:mult,C:white}X#1#{}倍率；达{C:attention}3{}种以上时",
                    "获得{X:mult,C:white}X#2#{}倍率且不消耗印记",
                    "{C:inactive}（当前不同印记数：#3#）{}",
                },
            },
            j_srm_sr_astral_forge = {
                name = "星锻工坊",
                text = {
                    "本局每使用1张{C:purple}星盘牌{}",
                    "获得{C:chips}+#1#{}筹码{C:inactive}（当前{}{C:chips}+#2#{}{C:inactive}）{}",
                    "本回合若触发元素反应，结束时",
                    "锻造{C:attention}1{}张免费{C:purple}星盘牌{}",
                },
            },
        },
        Back = {
            b_srm_sr_astrolabe = {
                name = "碎界星盘牌组",
                text = {
                    "每回合{C:red}+#1#{}次弃牌",
                    "开局额外获得{C:money}$#2#{}、",
                    "{C:green}青萝{}与{C:purple}荆棘缚印{}",
                },
            },
            b_srm_sr_glacial_mirror = {
                name = "寒镜冰原牌组",
                text = {
                    "每回合{C:blue}+#1#{}次出牌",
                    "开局预充{C:chips}2层寒霜{}",
                    "并自带{C:purple}寒霜封印{}",
                },
            },
            b_srm_sr_wildfire_forge = {
                name = "燎原熔炉牌组",
                text = {
                    "开局额外获得{C:money}$#1#{}、",
                    "{C:red}2层赤焰连击{}与",
                    "{C:attention}元素熔炉{}优惠券",
                },
            },
            b_srm_sr_rift_chasm = {
                name = "裂隙深渊牌组",
                text = {
                    "{C:red}+#1#{}弃牌，手牌上限{C:attention}-#2#{}",
                    "开局自带{C:purple}裂隙深渊{}",
                    "与{C:purple}裂隙移位{}",
                },
            },
            b_srm_sr_tree_deck = {
                name = "碎界树圣域牌组",
                text = {
                    "开局获得{C:money}$#1#{}、全5种印记",
                    "与{C:purple}世界树种子{}",
                    "每个盲注开始预充1个印记",
                },
            },
        },
        srm_Astral = {
            c_srm_sr_frost_seal = {
                name = "寒霜封印",
                text = {
                    "将最多{C:attention}#1#{}张选定牌转为",
                    "{C:spades}黑桃{}，并获得{C:chips}+#2#{}层寒霜",
                    "与1个寒霜印记",
                },
            },
            c_srm_sr_wildfire_scroll = {
                name = "燎原卷轴",
                text = {
                    "将最多{C:attention}#1#{}张选定牌转为",
                    "{C:hearts}红心{}，并获得{C:red}+#2#{}赤焰连击",
                    "与1个赤焰印记",
                },
            },
            c_srm_sr_rift_shift = {
                name = "裂隙移位",
                text = {
                    "摧毁{C:attention}#1#{}张选定牌，",
                    "附加{C:purple}2个界跃{}印记",
                    "并获得{C:money}$#2#{}",
                },
            },
            c_srm_sr_briar_bind = {
                name = "荆棘缚印",
                text = {
                    "将最多{C:attention}#1#{}张选定牌强化为",
                    "{C:attention}石头牌{}，并附加{C:green}+#2#荆棘{}",
                    "与{C:attention}+1筑墙{}印记",
                },
            },
            c_srm_sr_storm_call = {
                name = "风暴唤召",
                text = {
                    "附加{C:red}赤焰{}与{C:chips}寒霜{}印记，",
                    "本回合末张计分牌额外重触发，",
                    "盲注内获得{C:blue}+#1#{}次出牌",
                },
            },
            c_srm_sr_world_tree_seed = {
                name = "世界树种子",
                text = {
                    "同时获得全5种元素印记各{C:attention}1{}个",
                    "并召唤1张随机碎界小丑",
                    "{C:inactive}（小丑栏已满时改得{}{C:money}$#1#{}{C:inactive}）{}",
                },
            },
        },
        Voucher = {
            v_srm_sr_astrolabe_lens = {
                name = "星盘透镜",
                text = {
                    "消耗牌栏位{C:attention}+#1#{}",
                    "商店出现{C:purple}星盘牌{}的概率",
                    "提升为{C:attention}#2#倍{}",
                },
            },
            v_srm_sr_celestial_observatory = {
                name = "穹顶观星台",
                text = {
                    "每个盲注开始时免费生成",
                    "{C:attention}#1#{}张{C:purple}星盘牌{}{C:inactive}（需有空位）{}",
                    "并预充{C:attention}#2#{}个元素印记",
                },
            },
            v_srm_sr_elemental_crucible = {
                name = "元素熔炉",
                text = {
                    "所有元素连锁反应获得",
                    "{C:attention}+#1#%{}额外筹码与倍率，",
                    "反应乘算再{X:mult,C:white}+X#2#{}",
                },
            },
            v_srm_sr_catalyst_nexus = {
                name = "催化枢纽",
                text = {
                    "每回合首次消耗的{C:attention}#1#{}个印记",
                    "免费保留；{C:attention}碎界树{}与{C:purple}蚀界{}",
                    "额外获得{X:mult,C:white}+X#2#{}倍率",
                },
            },
        },
        Blind = {
            bl_srm_sr_star_colossus = {
                name = "星陨巨像",
                text = {
                    "本回合触发#1#种元素反应前",
                    "基础筹码与倍率减半",
                },
            },
            bl_srm_sr_permafrost_sovereign = {
                name = "永冻君王",
                text = {
                    "点燃赤焰印记解冻前",
                    "所有人头牌遭到削弱",
                },
            },
            bl_srm_sr_eclipse_warden = {
                name = "蚀月守卫",
                text = {
                    "无界跃或荆棘时#1#张以上牌倍率-#2#%",
                    "并每2手汲取1个印记",
                },
            },
        },
    },
    misc = {
        challenge_names = {
            c_srm_sr_frozen_bridge = "霜镜断桥",
            c_srm_sr_wildfire_chain = "燎原连锁",
            c_srm_sr_rift_architect = "裂隙构筑师",
            c_srm_sr_five_heroes = "五英聚界",
            c_srm_sr_colossus_gauntlet = "巨像试炼",
        },
        v_text = {
            ch_c_srm_frozen_bridge = {
                "紧凑手牌挑战：永恒白棠与冰晶断桥的碎冰考验。",
            },
            ch_c_srm_wildfire_chain = {
                "永恒赤炎与青萝搭配元素熔炉，引爆高连击蔓燃。",
            },
            ch_c_srm_rift_architect = {
                "暗影与裂隙深渊携带双裂隙移位，构筑极简牌组。",
            },
            ch_c_srm_five_heroes = {
                "开局集结碎界五位代表英雄，协同打出全元素连锁。",
            },
            ch_c_srm_colossus_gauntlet = {
                "驾驭传说级碎界树，以多元素反应征服星陨巨像。",
            },
        },
        labels = {
            srm_astral = "星盘",
        },
        dictionary = {
            k_srm_astral = "星盘",
            b_srm_astral_cards = "星盘牌",
            srm_tab_guide = "连锁矩阵",
            srm_tab_about = "关于碎界",
            srm_guide_title = "元素连锁模拟器与共鸣矩阵",
            srm_sim_heading = "点选元素 A + B 即时预览连锁反应",
            srm_guide_reactions_heading = "8 种元素连锁反应公式",
            srm_guide_heroes_heading = "碎界五位代表英雄",
            srm_about_title = "碎界：元素连锁（v1.0.0）",
            srm_about_desc = "受《碎界》启发的 Balatro Steamodded v1.0.0~BETA 模组。",
            srm_about_scope = "纯本地离线运行，点击外部链接前不会发起任何联网请求。",
            srm_elem_flame = "赤焰",
            srm_elem_flame_desc = "红心与方块累积燎原倍率连击。",
            srm_elem_frost = "寒霜",
            srm_elem_frost_desc = "黑桃与梅花叠加寒霜触发乘算碎冰。",
            srm_elem_wall = "筑墙",
            srm_elem_wall_desc = "石头／钢铁高地优势与剩余弃牌强化筹码。",
            srm_elem_vine = "荆棘",
            srm_elem_vine_desc = "低点牌与小牌型成长并引爆赤焰连锁。",
            srm_elem_rift = "界跃",
            srm_elem_rift_desc = "位移、弃牌与摧毁牌触发重触与乘算倍率。",
            srm_hero_hakuto = "白棠（霜镜）",
            srm_hero_hakuto_role = "梅花／黑桃叠霜 -> 3层触发碎冰 X1.5 倍率。",
            srm_hero_sekien = "赤炎（凤凰焰）",
            srm_hero_sekien_role = "红花色燎原＋蔓燃引爆＋每局1次凤凰涅槃免死。",
            srm_hero_shadow = "暗影（裂隙行者）",
            srm_hero_shadow_role = "1-2张高牌／对子重触发并复制最右侧元素。",
            srm_hero_aoiro = "青萝（荆棘守望）",
            srm_hero_aoiro_role = "2-5低点牌永久成长，并回复每回合弃牌经济。",
            srm_hero_kaijin = "灰烬（余烬炼金师）",
            srm_hero_kaijin_role = "弃牌转化花色为元素印记并成长炼金乘算倍率。",
            srm_react_wildfire = "燎原",
            srm_react_wildfire_desc = "红色花色叠加赤焰连击与永久倍率。",
            srm_react_vine_burn = "蔓燃",
            srm_react_vine_burn_desc = "赤焰引爆荆棘印记，X1.5倍率（连击6+达X1.75）。",
            srm_react_frost_shatter = "碎冰",
            srm_react_frost_shatter_desc = "3层寒霜爆发，+120筹码、+12倍率与X1.5倍率。",
            srm_react_steam_vent = "蒸腾",
            srm_react_steam_vent_desc = "赤焰＋寒霜交会爆发，+80筹码、+15倍率、X1.75倍率。",
            srm_react_wall_bastion = "壁垒",
            srm_react_wall_bastion_desc = "弃牌筹码＋末手护盾＋石头／钢铁高地 X1.25。",
            srm_react_briar_growth = "荆蔓",
            srm_react_briar_growth_desc = "低点牌与小牌型永久成长并回复弃牌。",
            srm_react_rift_knock = "震退",
            srm_react_rift_knock_desc = "弃牌蓄力倍率、摧毁牌成长与末张牌重触发。",
            srm_react_eclipse_convergence = "蚀界共鸣",
            srm_react_eclipse_convergence_desc = "2种以上印记共存直接获得 X2.0-X2.5 且不消耗。",
            srm_sim_wildfire = "红色花色持续叠加赤焰连击与燎原倍率。",
            srm_sim_vine_burn = "引爆荆棘印记获得 X1.5 倍率（连击6+达X1.75）。",
            srm_sim_steam_vent = "冰火蒸腾爆发：+80筹码、+15倍率、X1.75倍率。",
            srm_sim_forge_wall = "赤焰与筑墙双印记共存，立即点亮蚀界共鸣 X2.0。",
            srm_sim_rift_flare = "界跃重触发末张红牌，使赤焰燎原加倍成长。",
            srm_sim_frost_shatter = "累积3层寒霜引爆碎冰：+120筹码、+12倍率、X1.5。",
            srm_sim_glacial_wall = "寒霜与筑墙同步堆叠高额筹码并保留弃牌。",
            srm_sim_frost_briar = "低点黑桃／梅花可同时叠霜并触发青萝成长。",
            srm_sim_frost_rift = "界跃重触发末张黑牌，单牌瞬间叠出双层寒霜。",
            srm_sim_wall_bastion = "余弃牌筹码搭配石头／钢铁高地每张 X1.25 倍率。",
            srm_sim_briar_wall = "荆棘缚印转石头牌并上印记，直接强化断层高壁。",
            srm_sim_tectonic_rift = "筑墙与界跃双印记点亮蚀界共鸣且保留印记。",
            srm_sim_briar_growth = "2至5低点牌永久成长青萝并每回合回复+1弃牌。",
            srm_sim_rift_snare = "1至2张紧凑牌型同时触发暗影界跃与棘网罗阵。",
            srm_sim_rift_eclipse = "裂隙移位摧毁牌张，为裂隙深渊永久叠加 +X0.35。",
            srm_msg_wildfire = "燎原！",
            srm_msg_vine_burn = "蔓燃！",
            srm_msg_frost_shatter = "碎冰！",
            srm_msg_frost_bridge = "寒霜+1",
            srm_msg_steam_vent = "蒸腾！",
            srm_msg_wall_bastion = "壁垒！",
            srm_msg_wall_shield = "壁垒护盾！",
            srm_msg_highground = "高地优势！",
            srm_msg_vine_mark = "荆棘印记",
            srm_msg_briar_heal = "弃牌+1！",
            srm_msg_rift_charge = "界跃蓄力",
            srm_msg_rift_knock = "震退重触！",
            srm_msg_rift_step = "裂隙位移！",
            srm_msg_rift_chasm = "深渊共鸣！",
            srm_msg_ash_alchemy = "余烬炼金！",
            srm_msg_phoenix_rebirth = "凤凰涅槃！",
            srm_msg_starlight_echo = "星辉重触！",
            srm_msg_eclipse = "蚀界共鸣！",
            srm_msg_astral_forged = "星盘+1！",
            srm_msg_tree_resonance = "碎界共鸣！",
            srm_status_ready = "就绪",
            srm_status_used = "已触发",
            srm_status_none = "无",
            srm_link_demo = "游玩离线战术试玩版",
            srm_link_portal = "前往 Shattered Realms 官网",
            srm_link_hoshivel = "前往 Hoshivel 官方网站",
            srm_link_repo = "前往 sr-balatro GitHub 仓库",
            srm_link_sr_mc = "查看 sr-mc（Minecraft 模组）",
            srm_link_sr_mini = "查看 sr-mini（轻量战术）",
            srm_link_sr_wallpaper = "查看 sr-wallpaper（动态壁纸）",
            srm_link_issues = "在 GitHub 反馈问题",
        },
    },
}
