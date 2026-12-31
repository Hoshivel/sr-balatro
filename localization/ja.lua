return {
    descriptions = {
        Joker = {
            j_srm_sr_hakuto = {
                name = "白棠・霜鏡",
                text = {
                    "{C:spades}スペード{}と{C:clubs}クラブ{}がスコアされるたび",
                    "{C:chips}寒霜{}スタック蓄積{C:inactive}（#1#/3）{}",
                    "3スタックで{C:chips}砕氷{}発動：",
                    "チップ{C:chips}+#2#{}・倍率{C:mult}+#3#{}・{X:mult,C:white}X#4#{}倍率",
                },
            },
            j_srm_sr_sekien = {
                name = "赤炎・鳳凰焔",
                text = {
                    "{C:hearts}ハート{}と{C:diamonds}ダイヤ{}のスコアごとに",
                    "倍率{C:mult}+#1#{}{C:inactive}（現在{}{C:mult}+#2#{}{C:inactive}）{}",
                    "{C:green}荊棘{}を起爆し{X:mult,C:white}X#3#{}倍率",
                    "{C:attention}鳳凰再生{}で敗北を1回回避{C:inactive}（#4#）{}",
                },
            },
            j_srm_sr_shadow = {
                name = "暗影・裂隙の歩み手",
                text = {
                    "1〜2枚の{C:attention}ハイカード{}／{C:attention}ペア{}で",
                    "倍率{C:mult}+#1#{}と最終カード再発動",
                    "最右の元素を模倣{C:inactive}（#3#）{}し",
                    "界躍時に{X:mult,C:white}X#2#{}倍率を獲得",
                },
            },
            j_srm_sr_aoiro = {
                name = "青蘿・荊棘の守人",
                text = {
                    "手に{C:green}荊棘{}を付与。{C:attention}2〜5{}のスコアで",
                    "チップ{C:chips}+#1#{}・倍率{C:mult}+#2#{}永続強化",
                    "{C:inactive}（現在{}{C:chips}+#3#{}{C:inactive}チップ、{}{C:mult}+#4#{}{C:inactive}倍率）{}",
                    "低ランク2枚以上でディスカード{C:red}+1{}{C:inactive}（#5#）{}",
                },
            },
            j_srm_sr_kaijin = {
                name = "灰燼・余燼の錬金術師",
                text = {
                    "ディスカードごとに倍率{C:mult}+#1#{}{C:inactive}（蓄積+#4#）{}",
                    "捨てたスートを元素印へ変換する",
                    "{C:attention}2種以上{}のスートを捨てると{X:mult,C:white}+X#2#{}倍率",
                    "{C:inactive}（現在{}{X:mult,C:white}X#3#{}{C:inactive}倍率）{}",
                },
            },
            j_srm_sr_glacial_bridge = {
                name = "氷晶の断橋",
                text = {
                    "有効な{C:chips}寒霜{}印とスタックごとに",
                    "チップ{C:chips}+#1#{}{C:inactive}（現在{}{C:chips}+#2#{}{C:inactive}）{}",
                    "{C:attention}ストレート{}または{C:attention}フラッシュ{}で",
                    "{C:chips}+1{}寒霜印とスタック{C:inactive}（上限3）{}",
                },
            },
            j_srm_sr_wildfire_engine = {
                name = "燎原炉心",
                text = {
                    "{C:red}赤焰連続{}1ごとに倍率{C:mult}+#1#{}",
                    "{C:inactive}（連続 #3#、現在{}{C:mult}+#2#{}{C:inactive}倍率）{}",
                    "赤スートを{C:attention}3枚以上{}スコアすると",
                    "追加の{C:red}燎原{}連続を点火",
                },
            },
            j_srm_sr_steam_vent = {
                name = "蒸騰の裂け目",
                text = {
                    "{C:red}赤焰{}と{C:chips}寒霜{}印が交差すると",
                    "チップ{C:chips}+#1#{}・倍率{C:mult}+#2#{}・{X:mult,C:white}X#3#{}倍率",
                    "印無しで赤黒スートが交差すると",
                    "チップ{C:chips}+#4#{}・倍率{C:mult}+#5#{}を獲得",
                },
            },
            j_srm_sr_tectonic_wall = {
                name = "断層高壁",
                text = {
                    "残棄ごとに{C:chips}+#1#{}{C:inactive}（+#2#）{}／最終手{C:chips}+#3#{}{C:inactive}（#5#）{}",
                    "スコアまたは手札の{C:attention}ストーン{}／{C:attention}スチール{}",
                    "カードごとに高地{X:mult,C:white}X#4#{}倍率を発動",
                    "さらに{C:attention}築壁{}印を付与",
                },
            },
            j_srm_sr_rift_chasm = {
                name = "裂隙の深淵",
                text = {
                    "このランでカードが{C:purple}破壊{}されるたび",
                    "永続的に{X:mult,C:white}+X#1#{}倍率を獲得し",
                    "界躍印を付与する",
                    "{C:inactive}（現在{}{X:mult,C:white}X#2#{}{C:inactive}倍率）{}",
                },
            },
            j_srm_sr_starlight_conduit = {
                name = "星輝の導管",
                text = {
                    "現在の連鎖元素に一致するスコアカードを",
                    "{C:attention}#1#{}回追加で再発動する",
                    "{C:inactive}（現在の元素：{}{C:attention}#2#{}{C:inactive}）{}",
                },
            },
            j_srm_sr_tree = {
                name = "碎界樹・世界中枢",
                text = {
                    "ラン内の固有反応1種につき{X:mult,C:white}+X#1#{}倍率",
                    "ラウンド内の反応1種につき{X:mult,C:white}+X#2#{}倍率",
                    "{C:inactive}（現在{}{X:mult,C:white}X#3#{}{C:inactive}倍率）{}",
                    "{C:inactive}（ラン：#4#/8、ラウンド：#5#）{}",
                },
            },
            j_srm_sr_briar_snare = {
                name = "棘網の羅陣",
                text = {
                    "プレイ枚数が{C:attention}#1#{}枚以下なら",
                    "チップ{C:chips}+#2#{}・倍率{C:mult}+#3#{}・{C:green}荊棘{}を付与",
                    "{C:green}荊棘{}印がある間、手札1枚につき",
                    "倍率{C:mult}+#4#{}を獲得",
                },
            },
            j_srm_sr_eclipse_catalyst = {
                name = "蝕界触媒核",
                text = {
                    "異なる元素印が{C:attention}2{}種あると",
                    "{X:mult,C:white}X#1#{}倍率、{C:attention}3{}種以上あると",
                    "印を消費せず{X:mult,C:white}X#2#{}倍率を獲得",
                    "{C:inactive}（現在の印種数：#3#）{}",
                },
            },
            j_srm_sr_astral_forge = {
                name = "星鍛工房",
                text = {
                    "ラン内で使用した{C:purple}星盤カード{}ごとに",
                    "チップ{C:chips}+#1#{}{C:inactive}（現在{}{C:chips}+#2#{}{C:inactive}）{}",
                    "反応を起こしたラウンド終了時に",
                    "{C:purple}星盤カード{}を{C:attention}1{}枚鍛造する",
                },
            },
        },
        Back = {
            b_srm_sr_astrolabe = {
                name = "碎界星盤デッキ",
                text = {
                    "各ラウンド ディスカード{C:red}+#1#{}",
                    "開始時に{C:money}$#2#{}追加、",
                    "{C:green}青蘿{}と{C:purple}荊棘縛印{}を所持",
                },
            },
            b_srm_sr_glacial_mirror = {
                name = "寒鏡氷原デッキ",
                text = {
                    "各ラウンド ハンド{C:blue}+#1#{}",
                    "{C:chips}寒霜2スタック{}と",
                    "{C:purple}寒霜封印{}を所持して開始",
                },
            },
            b_srm_sr_wildfire_forge = {
                name = "燎原溶炉デッキ",
                text = {
                    "開始時に{C:money}$#1#{}追加、",
                    "{C:red}赤焰連続2{}と{C:attention}元素溶炉{}",
                    "バウチャーを所持して開始",
                },
            },
            b_srm_sr_rift_chasm = {
                name = "裂隙深淵デッキ",
                text = {
                    "ディスカード{C:red}+#1#{}、手札上限{C:attention}-#2#{}",
                    "{C:purple}裂隙の深淵{}と{C:purple}裂隙移位{}を",
                    "所持して開始",
                },
            },
            b_srm_sr_tree_deck = {
                name = "碎界樹聖域デッキ",
                text = {
                    "{C:money}$#1#{}・全5種の印・{C:purple}世界樹の種子{}で開始",
                    "各ブラインド開始時に",
                    "元素印を1つチャージ",
                },
            },
        },
        srm_Astral = {
            c_srm_sr_frost_seal = {
                name = "寒霜封印",
                text = {
                    "選択したカード最大{C:attention}#1#{}枚を",
                    "{C:spades}スペード{}に変換し{C:chips}+#2#{}寒霜",
                    "スタックと寒霜印を獲得",
                },
            },
            c_srm_sr_wildfire_scroll = {
                name = "燎原の巻物",
                text = {
                    "選択したカード最大{C:attention}#1#{}枚を",
                    "{C:hearts}ハート{}に変換し{C:red}+#2#{}赤焰連続",
                    "と赤焰印を獲得",
                },
            },
            c_srm_sr_rift_shift = {
                name = "裂隙移位",
                text = {
                    "選択したカード{C:attention}#1#{}枚を破壊し",
                    "{C:purple}界躍印2{}を付与して",
                    "{C:money}$#2#{}を獲得",
                },
            },
            c_srm_sr_briar_bind = {
                name = "荊棘縛印",
                text = {
                    "選択したカード最大{C:attention}#1#{}枚を",
                    "{C:attention}ストーンカード{}にし、{C:green}+#2#荊棘{}",
                    "と{C:attention}+1築壁{}印を付与",
                },
            },
            c_srm_sr_storm_call = {
                name = "嵐の喚召",
                text = {
                    "{C:red}赤焰{}と{C:chips}寒霜{}印を付与し、",
                    "このラウンド最終カードを再発動",
                    "ブラインド中ハンド{C:blue}+#1#{}",
                },
            },
            c_srm_sr_world_tree_seed = {
                name = "世界樹の種子",
                text = {
                    "全5元素の印を各{C:attention}1{}付与し",
                    "ランダムなSRジョーカーを召喚",
                    "{C:inactive}（枠が満杯なら{}{C:money}$#1#{}{C:inactive}獲得）{}",
                },
            },
        },
        Voucher = {
            v_srm_sr_astrolabe_lens = {
                name = "星盤レンズ",
                text = {
                    "消耗カード枠{C:attention}+#1#{}",
                    "ショップでの{C:purple}星盤カード{}出現率が",
                    "{C:attention}#2#倍{}になる",
                },
            },
            v_srm_sr_celestial_observatory = {
                name = "天球観測台",
                text = {
                    "各ブラインド開始時に無料の",
                    "{C:purple}星盤カード{}を{C:attention}#1#{}枚生成{C:inactive}（空き枠時）{}",
                    "さらに元素印を{C:attention}#2#{}付与",
                },
            },
            v_srm_sr_elemental_crucible = {
                name = "元素溶炉",
                text = {
                    "全元素連鎖反応のチップと倍率",
                    "{C:attention}+#1#%{}、反応乗算倍率に",
                    "さらに{X:mult,C:white}+X#2#{}を加算",
                },
            },
            v_srm_sr_catalyst_nexus = {
                name = "触媒ネクサス",
                text = {
                    "各ラウンド最初の印消費{C:attention}#1#{}回が",
                    "消費されず残る。{C:attention}碎界樹{}と",
                    "{C:purple}蝕界{}の乗算倍率{X:mult,C:white}+X#2#{}",
                },
            },
        },
        Blind = {
            bl_srm_sr_star_colossus = {
                name = "星隕巨像",
                text = {
                    "元素反応を#1#回発動するまで",
                    "基本チップと倍率を半減する",
                },
            },
            bl_srm_sr_permafrost_sovereign = {
                name = "永凍の君王",
                text = {
                    "赤焰印で解凍するまで",
                    "全てのフェイスカードを弱体化",
                },
            },
            bl_srm_sr_eclipse_warden = {
                name = "蝕月の守衛",
                text = {
                    "界躍・荊棘無しで#1#枚以上は倍率-#2#%",
                    "2ハンドごとに印を1つ吸収",
                },
            },
        },
    },
    misc = {
        challenge_names = {
            c_srm_sr_frozen_bridge = "霜鏡の断橋",
            c_srm_sr_wildfire_chain = "燎原連鎖",
            c_srm_sr_rift_architect = "裂隙の設計者",
            c_srm_sr_five_heroes = "五英集結",
            c_srm_sr_colossus_gauntlet = "巨像の試練",
        },
        v_text = {
            ch_c_srm_frozen_bridge = {
                "少なめの手札でエターナル白棠と氷晶の断橋を操る試練。",
            },
            ch_c_srm_wildfire_chain = {
                "エターナル赤炎と青蘿、元素溶炉で高倍率の蔓燃連鎖を狙う。",
            },
            ch_c_srm_rift_architect = {
                "暗影・裂隙の深淵と2枚の裂隙移位でデッキを圧縮する試練。",
            },
            ch_c_srm_five_heroes = {
                "Shattered Realmsの象徴的ヒーロー5人全員で開始する共闘戦。",
            },
            ch_c_srm_colossus_gauntlet = {
                "レジェンダリー碎界樹を軸に多元素連鎖で巨像へ挑む。",
            },
        },
        labels = {
            srm_astral = "星盤",
        },
        dictionary = {
            k_srm_astral = "星盤",
            b_srm_astral_cards = "星盤カード",
            srm_tab_guide = "連鎖マトリクス",
            srm_tab_about = "SRについて",
            srm_guide_title = "元素連鎖シミュレーター＆シナジー表",
            srm_sim_heading = "元素 A + B を選択して連鎖反応をプレビュー",
            srm_guide_reactions_heading = "8 種の元素連鎖反応式",
            srm_guide_heroes_heading = "Shattered Realms 5人の英雄",
            srm_about_title = "Shattered Realms: 元素連鎖（v1.0.0）",
            srm_about_desc = "Shattered Realmsに着想を得たBalatro Steamodded v1.0.0~BETA MOD。",
            srm_about_scope = "完全ローカル動作。リンクを押すまで外部通信は行いません。",
            srm_elem_flame = "赤焰",
            srm_elem_flame_desc = "ハートとダイヤで燎原倍率を積み上げる。",
            srm_elem_frost = "寒霜",
            srm_elem_frost_desc = "スペードとクラブで乗算砕氷スタックを蓄積。",
            srm_elem_wall = "築壁",
            srm_elem_wall_desc = "ストーン／スチール高地と残棄ディスカードで強化。",
            srm_elem_vine = "荊棘",
            srm_elem_vine_desc = "低ランクと少数ハンドで成長し起爆を準備。",
            srm_elem_rift = "界躍",
            srm_elem_rift_desc = "位置移動・ディスカード・破壊で再発動と倍率を伸ばす。",
            srm_hero_hakuto = "白棠（霜鏡）",
            srm_hero_hakuto_role = "クラブ／スペードで寒霜蓄積 -> 3層で砕氷 X1.5。",
            srm_hero_sekien = "赤炎（鳳凰焔）",
            srm_hero_sekien_role = "赤スート燎原＋蔓燃＋ラン1回の鳳凰再生。",
            srm_hero_shadow = "暗影（裂隙の歩み手）",
            srm_hero_shadow_role = "1〜2枚ハンドで再発動＋最右元素を模倣。",
            srm_hero_aoiro = "青蘿（荊棘の守人）",
            srm_hero_aoiro_role = "2〜5の低ランクで永続成長しディスカード回復。",
            srm_hero_kaijin = "灰燼（余燼の錬金術師）",
            srm_hero_kaijin_role = "ディスカードから元素印を錬成しX倍率を成長。",
            srm_react_wildfire = "燎原",
            srm_react_wildfire_desc = "赤スートで赤焰連続と永続倍率を強化。",
            srm_react_vine_burn = "蔓燃",
            srm_react_vine_burn_desc = "赤焰で荊棘を起爆しX1.5倍率（連続6+でX1.75）。",
            srm_react_frost_shatter = "砕氷",
            srm_react_frost_shatter_desc = "寒霜3層でチップ+120・倍率+12・X1.5倍率。",
            srm_react_steam_vent = "蒸騰",
            srm_react_steam_vent_desc = "赤焰＋寒霜の衝突でチップ+80・倍率+15・X1.75。",
            srm_react_wall_bastion = "壁塁",
            srm_react_wall_bastion_desc = "残棄チップ＋最終手シールド＋ストーン／スチールX1.25。",
            srm_react_briar_growth = "荊蔓",
            srm_react_briar_growth_desc = "低ランクと少数ハンドで永続強化＆ディスカード回復。",
            srm_react_rift_knock = "震退",
            srm_react_rift_knock_desc = "ディスカード蓄力・カード破壊成長・最終カード再発動。",
            srm_react_eclipse_convergence = "蝕界共鳴",
            srm_react_eclipse_convergence_desc = "異なる印2種以上で消費なしX2.0〜X2.5倍率。",
            srm_sim_wildfire = "赤スートで赤焰連続と燎原倍率を継続強化。",
            srm_sim_vine_burn = "荊棘印を起爆しX1.5倍率（連続6+でX1.75）。",
            srm_sim_steam_vent = "氷炎の蒸騰爆発：チップ+80・倍率+15・X1.75。",
            srm_sim_forge_wall = "赤焰と築壁の2印が揃い蝕界共鳴X2.0が即座に発動。",
            srm_sim_rift_flare = "界躍が最終赤カードを再発動し燎原成長を倍加。",
            srm_sim_frost_shatter = "寒霜3層で砕氷爆発：チップ+120・倍率+12・X1.5。",
            srm_sim_glacial_wall = "寒霜と築壁で大量のチップを積みつつ残棄を維持。",
            srm_sim_frost_briar = "低ランクの黒スートで寒霜蓄積と青蘿成長を同時発動。",
            srm_sim_frost_rift = "界躍で最終黒カードを再発動し1枚で2層寒霜を蓄積。",
            srm_sim_wall_bastion = "残棄チップに加えストーン／スチール高地で各X1.25。",
            srm_sim_briar_wall = "荊棘縛印でストーン化＆印付与し断層高壁を即強化。",
            srm_sim_tectonic_rift = "築壁と界躍の2印共存で印消費なし蝕界共鳴を発動。",
            srm_sim_briar_growth = "2〜5の低ランクで青蘿が永続成長し毎ラウンド ディスカード+1。",
            srm_sim_rift_snare = "1〜2枚の少数ハンドで暗影と棘網の羅陣が同時発動。",
            srm_sim_rift_eclipse = "裂隙移位のカード破壊で裂隙の深淵に永続+X0.35。",
            srm_msg_wildfire = "燎原！",
            srm_msg_vine_burn = "蔓燃！",
            srm_msg_frost_shatter = "砕氷！",
            srm_msg_frost_bridge = "寒霜+1",
            srm_msg_steam_vent = "蒸騰！",
            srm_msg_wall_bastion = "壁塁！",
            srm_msg_wall_shield = "壁塁シールド！",
            srm_msg_highground = "高地優位！",
            srm_msg_vine_mark = "荊棘印",
            srm_msg_briar_heal = "ディスカード+1！",
            srm_msg_rift_charge = "界躍チャージ",
            srm_msg_rift_knock = "震退再発動！",
            srm_msg_rift_step = "裂隙移動！",
            srm_msg_rift_chasm = "深淵共鳴！",
            srm_msg_ash_alchemy = "余燼錬金！",
            srm_msg_phoenix_rebirth = "鳳凰再生！",
            srm_msg_starlight_echo = "星輝再発動！",
            srm_msg_eclipse = "蝕界共鳴！",
            srm_msg_astral_forged = "星盤+1！",
            srm_msg_tree_resonance = "碎界共鳴！",
            srm_status_ready = "準備完了",
            srm_status_used = "使用済",
            srm_status_none = "なし",
            srm_link_demo = "オフライン戦術デモを遊ぶ",
            srm_link_portal = "Shattered Realms 公式サイトへ",
            srm_link_hoshivel = "Hoshivel 公式サイトへ",
            srm_link_repo = "GitHubで sr-balatro を見る",
            srm_link_sr_mc = "sr-mc（Minecraft MOD）を見る",
            srm_link_sr_mini = "sr-mini（ミニ戦術）を見る",
            srm_link_sr_wallpaper = "sr-wallpaper（壁紙）を見る",
            srm_link_issues = "GitHubで不具合を報告",
        },
    },
}
