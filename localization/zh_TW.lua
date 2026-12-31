return {
    descriptions = {
        Joker = {
            j_srm_sr_hakuto = {
                name = "白棠 · 霜鏡",
                text = {
                    "計分的{C:spades}黑桃{}與{C:clubs}梅花{}累積",
                    "{C:chips}寒霜{}層數{C:inactive}（#1#/3）{}",
                    "達3層觸發{C:chips}碎冰{}爆發：",
                    "{C:chips}+#2#{}籌碼、{C:mult}+#3#{}倍率、{X:mult,C:white}X#4#{}倍率",
                },
            },
            j_srm_sr_sekien = {
                name = "赤炎 · 鳳凰焰",
                text = {
                    "計分的{C:hearts}紅心{}與{C:diamonds}方塊{}永久獲得",
                    "{C:mult}+#1#{}倍率{C:inactive}（目前{}{C:mult}+#2#{}{C:inactive}）{}",
                    "引爆{C:green}荊棘{}獲得{X:mult,C:white}X#3#{}倍率",
                    "{C:attention}鳳凰涅槃{}每局免死一次{C:inactive}（#4#）{}",
                },
            },
            j_srm_sr_shadow = {
                name = "暗影 · 裂隙行者",
                text = {
                    "1至2張{C:attention}高牌{}或{C:attention}對子{}獲得",
                    "{C:mult}+#1#{}倍率並重觸發末張牌",
                    "複製最右側元素{C:inactive}（#3#）{}",
                    "界躍時額外獲得{X:mult,C:white}X#2#{}倍率",
                },
            },
            j_srm_sr_aoiro = {
                name = "青蘿 · 荊棘守望",
                text = {
                    "標記{C:green}荊棘{}；計分{C:attention}2至5{}點牌",
                    "永久獲得{C:chips}+#1#{}籌碼與{C:mult}+#2#{}倍率",
                    "{C:inactive}（目前{}{C:chips}+#3#{}{C:inactive}籌碼，{}{C:mult}+#4#{}{C:inactive}倍率）{}",
                    "2張以上低點牌回復{C:red}+1{}棄牌{C:inactive}（每回合，#5#）{}",
                },
            },
            j_srm_sr_kaijin = {
                name = "灰燼 · 餘燼鍊金師",
                text = {
                    "每次棄牌蓄力{C:mult}+#1#{}倍率{C:inactive}（已存+#4#）{}",
                    "並將棄牌花色轉化為元素印記",
                    "單次棄掉{C:attention}2種以上{}花色獲得{X:mult,C:white}+X#2#{}倍率",
                    "{C:inactive}（目前{}{X:mult,C:white}X#3#{}{C:inactive}倍率）{}",
                },
            },
            j_srm_sr_glacial_bridge = {
                name = "冰晶斷橋",
                text = {
                    "每層作用中的{C:chips}寒霜{}印記與層數",
                    "提供{C:chips}+#1#{}籌碼{C:inactive}（目前{}{C:chips}+#2#{}{C:inactive}）{}",
                    "打出{C:attention}順子{}或{C:attention}同花{}時",
                    "獲得{C:chips}+1{}寒霜印記與層數{C:inactive}（層數上限3）{}",
                },
            },
            j_srm_sr_wildfire_engine = {
                name = "燎原爐心",
                text = {
                    "每1點{C:red}赤焰連擊{}提供{C:mult}+#1#{}倍率",
                    "{C:inactive}（連擊 #3#，目前{}{C:mult}+#2#{}{C:inactive}倍率）{}",
                    "計分{C:attention}3張以上{}紅色花色牌時",
                    "額外點燃1層{C:red}燎原{}連擊",
                },
            },
            j_srm_sr_steam_vent = {
                name = "蒸騰裂口",
                text = {
                    "{C:red}赤焰{}與{C:chips}寒霜{}印記交會時",
                    "觸發{C:chips}+#1#{}籌碼、{C:mult}+#2#{}倍率、{X:mult,C:white}X#3#{}倍率",
                    "否則紅黑花色同時計分時",
                    "獲得{C:chips}+#4#{}籌碼與{C:mult}+#5#{}倍率",
                },
            },
            j_srm_sr_tectonic_wall = {
                name = "斷層高壁",
                text = {
                    "每餘棄牌{C:chips}+#1#{}籌碼{C:inactive}（+#2#）{}；末手{C:chips}+#3#{}{C:inactive}（#5#）{}",
                    "計分或手牌中的{C:attention}石頭牌{}與{C:attention}鋼鐵牌{}",
                    "觸發高地優勢{X:mult,C:white}X#4#{}倍率",
                    "並附加{C:attention}築牆{}印記",
                },
            },
            j_srm_sr_rift_chasm = {
                name = "裂隙深淵",
                text = {
                    "本局每{C:purple}摧毀{}1張遊戲牌",
                    "永久獲得{X:mult,C:white}+X#1#{}倍率",
                    "並附加裂隙印記",
                    "{C:inactive}（目前{}{X:mult,C:white}X#2#{}{C:inactive}倍率）{}",
                },
            },
            j_srm_sr_starlight_conduit = {
                name = "星輝導管",
                text = {
                    "重新觸發符合當前連鎖元素的",
                    "計分牌{C:attention}#1#{}次",
                    "{C:inactive}（當前元素：{}{C:attention}#2#{}{C:inactive}）{}",
                },
            },
            j_srm_sr_tree = {
                name = "碎界樹 · 世界中樞",
                text = {
                    "本局每種不同元素反應{X:mult,C:white}+X#1#{}倍率",
                    "本回合每種反應再{X:mult,C:white}+X#2#{}倍率",
                    "{C:inactive}（目前{}{X:mult,C:white}X#3#{}{C:inactive}倍率）{}",
                    "{C:inactive}（本局：#4#/8，本回合：#5#）{}",
                },
            },
            j_srm_sr_briar_snare = {
                name = "棘網羅陣",
                text = {
                    "打出牌數不超過{C:attention}#1#{}張時",
                    "獲得{C:chips}+#2#{}籌碼、{C:mult}+#3#{}倍率與{C:green}荊棘{}",
                    "場上有{C:green}荊棘{}時，每張剩餘手牌",
                    "額外提供{C:mult}+#4#{}倍率",
                },
            },
            j_srm_sr_eclipse_catalyst = {
                name = "蝕界催化核",
                text = {
                    "同時存在{C:attention}2{}種元素印記時",
                    "獲得{X:mult,C:white}X#1#{}倍率；達{C:attention}3{}種以上時",
                    "獲得{X:mult,C:white}X#2#{}倍率且不消耗印記",
                    "{C:inactive}（目前不同印記數：#3#）{}",
                },
            },
            j_srm_sr_astral_forge = {
                name = "星鍛工坊",
                text = {
                    "本局每使用1張{C:purple}星盤牌{}",
                    "獲得{C:chips}+#1#{}籌碼{C:inactive}（目前{}{C:chips}+#2#{}{C:inactive}）{}",
                    "本回合若觸發元素反應，結束時",
                    "鍛造{C:attention}1{}張免費{C:purple}星盤牌{}",
                },
            },
        },
        Back = {
            b_srm_sr_astrolabe = {
                name = "碎界星盤牌組",
                text = {
                    "每回合{C:red}+#1#{}次棄牌",
                    "開局額外獲得{C:money}$#2#{}、",
                    "{C:green}青蘿{}與{C:purple}荊棘縛印{}",
                },
            },
            b_srm_sr_glacial_mirror = {
                name = "寒鏡冰原牌組",
                text = {
                    "每回合{C:blue}+#1#{}次出牌",
                    "開局預充{C:chips}2層寒霜{}",
                    "並自帶{C:purple}寒霜封印{}",
                },
            },
            b_srm_sr_wildfire_forge = {
                name = "燎原熔爐牌組",
                text = {
                    "開局額外獲得{C:money}$#1#{}、",
                    "{C:red}2層赤焰連擊{}與",
                    "{C:attention}元素熔爐{}優惠券",
                },
            },
            b_srm_sr_rift_chasm = {
                name = "裂隙深淵牌組",
                text = {
                    "{C:red}+#1#{}棄牌，手牌上限{C:attention}-#2#{}",
                    "開局自帶{C:purple}裂隙深淵{}",
                    "與{C:purple}裂隙移位{}",
                },
            },
            b_srm_sr_tree_deck = {
                name = "碎界樹聖域牌組",
                text = {
                    "開局獲得{C:money}$#1#{}、全5種印記",
                    "與{C:purple}世界樹種子{}",
                    "每個盲注開始預充1個印記",
                },
            },
        },
        srm_Astral = {
            c_srm_sr_frost_seal = {
                name = "寒霜封印",
                text = {
                    "將最多{C:attention}#1#{}張選定牌轉為",
                    "{C:spades}黑桃{}，並獲得{C:chips}+#2#{}層寒霜",
                    "與1個寒霜印記",
                },
            },
            c_srm_sr_wildfire_scroll = {
                name = "燎原卷軸",
                text = {
                    "將最多{C:attention}#1#{}張選定牌轉為",
                    "{C:hearts}紅心{}，並獲得{C:red}+#2#{}赤焰連擊",
                    "與1個赤焰印記",
                },
            },
            c_srm_sr_rift_shift = {
                name = "裂隙移位",
                text = {
                    "摧毀{C:attention}#1#{}張選定牌，",
                    "附加{C:purple}2個界躍{}印記",
                    "並獲得{C:money}$#2#{}",
                },
            },
            c_srm_sr_briar_bind = {
                name = "荊棘縛印",
                text = {
                    "將最多{C:attention}#1#{}張選定牌強化為",
                    "{C:attention}石頭牌{}，並附加{C:green}+#2#荊棘{}",
                    "與{C:attention}+1築牆{}印記",
                },
            },
            c_srm_sr_storm_call = {
                name = "風暴喚召",
                text = {
                    "附加{C:red}赤焰{}與{C:chips}寒霜{}印記，",
                    "本回合末張計分牌額外重觸發，",
                    "盲注內獲得{C:blue}+#1#{}次出牌",
                },
            },
            c_srm_sr_world_tree_seed = {
                name = "世界樹種子",
                text = {
                    "同時獲得全5種元素印記各{C:attention}1{}個",
                    "並召喚1張隨機碎界小丑",
                    "{C:inactive}（小丑欄已滿時改得{}{C:money}$#1#{}{C:inactive}）{}",
                },
            },
        },
        Voucher = {
            v_srm_sr_astrolabe_lens = {
                name = "星盤透鏡",
                text = {
                    "消耗牌欄位{C:attention}+#1#{}",
                    "商店出現{C:purple}星盤牌{}的機率",
                    "提升為{C:attention}#2#倍{}",
                },
            },
            v_srm_sr_celestial_observatory = {
                name = "穹頂觀星臺",
                text = {
                    "每個盲注開始時免費生成",
                    "{C:attention}#1#{}張{C:purple}星盤牌{}{C:inactive}（需有空位）{}",
                    "並預充{C:attention}#2#{}個元素印記",
                },
            },
            v_srm_sr_elemental_crucible = {
                name = "元素熔爐",
                text = {
                    "所有元素連鎖反應獲得",
                    "{C:attention}+#1#%{}額外籌碼與倍率，",
                    "反應乘算再{X:mult,C:white}+X#2#{}",
                },
            },
            v_srm_sr_catalyst_nexus = {
                name = "催化樞紐",
                text = {
                    "每回合首次消耗的{C:attention}#1#{}個印記",
                    "免費保留；{C:attention}碎界樹{}與{C:purple}蝕界{}",
                    "額外獲得{X:mult,C:white}+X#2#{}倍率",
                },
            },
        },
        Blind = {
            bl_srm_sr_star_colossus = {
                name = "星隕巨像",
                text = {
                    "本回合觸發#1#種元素反應前",
                    "基礎籌碼與倍率減半",
                },
            },
            bl_srm_sr_permafrost_sovereign = {
                name = "永凍君王",
                text = {
                    "點燃赤焰印記解凍前",
                    "所有人頭牌遭到削弱",
                },
            },
            bl_srm_sr_eclipse_warden = {
                name = "蝕月守衛",
                text = {
                    "無界躍或荊棘時#1#張以上牌倍率-#2#%",
                    "並每2手汲取1個印記",
                },
            },
        },
    },
    misc = {
        challenge_names = {
            c_srm_sr_frozen_bridge = "霜鏡斷橋",
            c_srm_sr_wildfire_chain = "燎原連鎖",
            c_srm_sr_rift_architect = "裂隙構築師",
            c_srm_sr_five_heroes = "五英聚界",
            c_srm_sr_colossus_gauntlet = "巨像試煉",
        },
        v_text = {
            ch_c_srm_frozen_bridge = {
                "緊湊手牌挑戰：永恆白棠與冰晶斷橋的碎冰考驗。",
            },
            ch_c_srm_wildfire_chain = {
                "永恆赤炎與青蘿搭配元素熔爐，引爆高連擊蔓燃。",
            },
            ch_c_srm_rift_architect = {
                "暗影與裂隙深淵攜帶雙裂隙移位，構築極簡牌組。",
            },
            ch_c_srm_five_heroes = {
                "開局集結碎界五位代表英雄，協同打出全元素連鎖。",
            },
            ch_c_srm_colossus_gauntlet = {
                "駕馭傳說級碎界樹，以多元素反應征服星隕巨像。",
            },
        },
        labels = {
            srm_astral = "星盤",
        },
        dictionary = {
            k_srm_astral = "星盤",
            b_srm_astral_cards = "星盤牌",
            srm_tab_guide = "連鎖矩陣",
            srm_tab_about = "關於碎界",
            srm_guide_title = "元素連鎖模擬器與共鳴矩陣",
            srm_sim_heading = "點選元素 A + B 即時預覽連鎖反應",
            srm_guide_reactions_heading = "8 種元素連鎖反應公式",
            srm_guide_heroes_heading = "碎界五位代表英雄",
            srm_about_title = "碎界：元素連鎖（v1.0.0）",
            srm_about_desc = "受《碎界》啟發的 Balatro Steamodded v1.0.0~BETA 模組。",
            srm_about_scope = "純本機離線運作，點擊外部連結前不會發起任何聯網請求。",
            srm_elem_flame = "赤焰",
            srm_elem_flame_desc = "紅心與方塊累積燎原倍率連擊。",
            srm_elem_frost = "寒霜",
            srm_elem_frost_desc = "黑桃與梅花疊加寒霜觸發乘算碎冰。",
            srm_elem_wall = "築牆",
            srm_elem_wall_desc = "石頭／鋼鐵高地優勢與剩餘棄牌強化籌碼。",
            srm_elem_vine = "荊棘",
            srm_elem_vine_desc = "低點牌與小牌型成長並引爆赤焰連鎖。",
            srm_elem_rift = "界躍",
            srm_elem_rift_desc = "位移、棄牌與摧毀牌觸發重觸與乘算倍率。",
            srm_hero_hakuto = "白棠（霜鏡）",
            srm_hero_hakuto_role = "梅花／黑桃疊霜 -> 3層觸發碎冰 X1.5 倍率。",
            srm_hero_sekien = "赤炎（鳳凰焰）",
            srm_hero_sekien_role = "紅花色燎原＋蔓燃引爆＋每局1次鳳凰涅槃免死。",
            srm_hero_shadow = "暗影（裂隙行者）",
            srm_hero_shadow_role = "1-2張高牌／對子重觸發並複製最右側元素。",
            srm_hero_aoiro = "青蘿（荊棘守望）",
            srm_hero_aoiro_role = "2-5低點牌永久成長，並回復每回合棄牌經濟。",
            srm_hero_kaijin = "灰燼（餘燼鍊金師）",
            srm_hero_kaijin_role = "棄牌轉化花色為元素印記並成長鍊金乘算倍率。",
            srm_react_wildfire = "燎原",
            srm_react_wildfire_desc = "紅色花色疊加赤焰連擊與永久倍率。",
            srm_react_vine_burn = "蔓燃",
            srm_react_vine_burn_desc = "赤焰引爆荊棘印記，X1.5倍率（連擊6+達X1.75）。",
            srm_react_frost_shatter = "碎冰",
            srm_react_frost_shatter_desc = "3層寒霜爆發，+120籌碼、+12倍率與X1.5倍率。",
            srm_react_steam_vent = "蒸騰",
            srm_react_steam_vent_desc = "赤焰＋寒霜交會爆發，+80籌碼、+15倍率、X1.75倍率。",
            srm_react_wall_bastion = "壁壘",
            srm_react_wall_bastion_desc = "棄牌籌碼＋末手護盾＋石頭／鋼鐵高地 X1.25。",
            srm_react_briar_growth = "荊蔓",
            srm_react_briar_growth_desc = "低點牌與小牌型永久成長並回復棄牌。",
            srm_react_rift_knock = "震退",
            srm_react_rift_knock_desc = "棄牌蓄力倍率、摧毀牌成長與末張牌重觸發。",
            srm_react_eclipse_convergence = "蝕界共鳴",
            srm_react_eclipse_convergence_desc = "2種以上印記共存直接獲得 X2.0-X2.5 且不消耗。",
            srm_sim_wildfire = "紅色花色持續疊加赤焰連擊與燎原倍率。",
            srm_sim_vine_burn = "引爆荊棘印記獲得 X1.5 倍率（連擊6+達X1.75）。",
            srm_sim_steam_vent = "冰火蒸騰爆發：+80籌碼、+15倍率、X1.75倍率。",
            srm_sim_forge_wall = "赤焰與築牆雙印記共存，立即點亮蝕界共鳴 X2.0。",
            srm_sim_rift_flare = "界躍重觸發末張紅牌，使赤焰燎原加倍成長。",
            srm_sim_frost_shatter = "累積3層寒霜引爆碎冰：+120籌碼、+12倍率、X1.5。",
            srm_sim_glacial_wall = "寒霜與築牆同步堆疊高額籌碼並保留棄牌。",
            srm_sim_frost_briar = "低點黑桃／梅花可同時疊霜並觸發青蘿成長。",
            srm_sim_frost_rift = "界躍重觸發末張黑牌，單牌瞬間疊出雙層寒霜。",
            srm_sim_wall_bastion = "餘棄牌籌碼搭配石頭／鋼鐵高地每張 X1.25 倍率。",
            srm_sim_briar_wall = "荊棘縛印轉石頭牌並上印記，直接強化斷層高壁。",
            srm_sim_tectonic_rift = "築牆與界躍雙印記點亮蝕界共鳴且保留印記。",
            srm_sim_briar_growth = "2至5低點牌永久成長青蘿並每回合回復+1棄牌。",
            srm_sim_rift_snare = "1至2張緊湊牌型同時觸發暗影界躍與棘網羅陣。",
            srm_sim_rift_eclipse = "裂隙移位摧毀牌張，為裂隙深淵永久疊加 +X0.35。",
            srm_msg_wildfire = "燎原！",
            srm_msg_vine_burn = "蔓燃！",
            srm_msg_frost_shatter = "碎冰！",
            srm_msg_frost_bridge = "寒霜+1",
            srm_msg_steam_vent = "蒸騰！",
            srm_msg_wall_bastion = "壁壘！",
            srm_msg_wall_shield = "壁壘護盾！",
            srm_msg_highground = "高地優勢！",
            srm_msg_vine_mark = "荊棘印記",
            srm_msg_briar_heal = "棄牌+1！",
            srm_msg_rift_charge = "界躍蓄力",
            srm_msg_rift_knock = "震退重觸！",
            srm_msg_rift_step = "裂隙位移！",
            srm_msg_rift_chasm = "深淵共鳴！",
            srm_msg_ash_alchemy = "餘燼鍊金！",
            srm_msg_phoenix_rebirth = "鳳凰涅槃！",
            srm_msg_starlight_echo = "星輝重觸！",
            srm_msg_eclipse = "蝕界共鳴！",
            srm_msg_astral_forged = "星盤+1！",
            srm_msg_tree_resonance = "碎界共鳴！",
            srm_status_ready = "就緒",
            srm_status_used = "已觸發",
            srm_status_none = "無",
            srm_link_demo = "遊玩離線戰術試玩版",
            srm_link_portal = "前往 Shattered Realms 官網",
            srm_link_hoshivel = "前往 Hoshivel 官方網站",
            srm_link_repo = "前往 sr-balatro GitHub 倉庫",
            srm_link_sr_mc = "查看 sr-mc（Minecraft 模組）",
            srm_link_sr_mini = "查看 sr-mini（輕量戰術）",
            srm_link_sr_wallpaper = "查看 sr-wallpaper（動態桌布）",
            srm_link_issues = "在 GitHub 回報問題",
        },
    },
}
