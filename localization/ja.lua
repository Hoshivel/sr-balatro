return {
    descriptions = {
        Joker = {
            j_srm_sr_flame = {
                name = "赤焰・燎原ジョーカー",
                text = {
                    "{C:hearts}ハート{}または{C:diamonds}ダイヤ{}が",
                    "スコアされるたび倍率{C:mult}+#1#{}",
                    "{C:inactive}（現在{C:mult}+#2#{C:inactive}、連続 #4#）{}",
                    "{C:green}荊棘{}起爆で{X:mult,C:white}X#3#{}倍率{C:inactive}（6+でX1.75）{}",
                },
            },
            j_srm_sr_frost = {
                name = "白棠・寒霜ジョーカー",
                text = {
                    "{C:spades}スペード{}と{C:clubs}クラブ{}で",
                    "{C:chips}寒霜{}スタック蓄積{C:inactive}（#1#/3）{}",
                    "3スタックで{C:chips}砕氷{}が発動",
                    "チップ{C:chips}+#2#{}・倍率{C:mult}+#3#{}",
                },
            },
            j_srm_sr_wall = {
                name = "碎界・築壁ジョーカー",
                text = {
                    "残りディスカードごとにチップ{C:chips}+#1#{}",
                    "{C:inactive}（現在{C:chips}+#2#{C:inactive}チップ）{}",
                    "ラウンド最後のハンドで",
                    "シールドチップ{C:chips}+#3#{}{C:inactive}（#4#）{}",
                },
            },
            j_srm_sr_vine = {
                name = "青蘿・荊棘ジョーカー",
                text = {
                    "プレイした手に{C:green}荊棘{}印を付与し",
                    "赤焰と界躍の連鎖を準備",
                    "プレイ枚数が{C:attention}#1#{}枚以下なら",
                    "チップ{C:chips}+#2#{}を獲得",
                },
            },
            j_srm_sr_rift = {
                name = "界躍・震退ジョーカー",
                text = {
                    "ディスカードごとに倍率{C:mult}+#1#{}蓄積",
                    "{C:inactive}（蓄積{C:mult}+#2#{C:inactive}倍率）{}",
                    "元素印があると最終スコアカードを",
                    "1回再発動する",
                },
            },
            j_srm_sr_tree = {
                name = "碎界樹・星盤共鳴",
                text = {
                    "このラウンドで発動した異なる",
                    "元素反応1種につき{X:mult,C:white}X#1#{}倍率",
                    "{C:inactive}（現在{X:mult,C:white}X#2#{C:inactive}）{}",
                    "{C:inactive}（このラウンドの反応数：#3#）{}",
                },
            },
        },
        Back = {
            b_srm_sr_astrolabe = {
                name = "碎界星盤デッキ",
                text = {
                    "各ラウンド ディスカード{C:red}+#1#{}",
                    "開始時に{C:money}$#2#{}追加",
                    "{C:green}青蘿・荊棘ジョーカー{}を所持して開始",
                },
            },
            b_srm_sr_frostfire = {
                name = "霜焰断橋デッキ",
                text = {
                    "各ラウンド ハンド{C:blue}+#1#{}",
                    "開始時に{C:money}$#2#{}追加",
                    "寒霜と赤焰を1段階チャージして開始",
                },
            },
        },
    },
    misc = {
        challenge_names = {
            c_srm_sr_chain_trial = "元素連鎖の試練",
            c_srm_sr_glass_bridge = "霜焰断橋チャレンジ",
        },
        v_text = {
            ch_c_srm_chain_trial = {
                "エターナルの赤焰と荊棘ジョーカーで開始。",
            },
            ch_c_srm_glass_bridge = {
                "少なめの手札で寒霜と界躍を操る試練。",
            },
        },
        dictionary = {
            srm_tab_guide = "元素ガイド",
            srm_tab_about = "SRについて",
            srm_guide_title = "元素連鎖ガイド",
            srm_guide_elements_heading = "元素マーク",
            srm_guide_reactions_heading = "連鎖反応",
            srm_about_title = "Shattered Realms: 元素連鎖",
            srm_about_desc = "Shattered Realmsに着想を得たBalatro Steamodded MOD。",
            srm_about_scope = "ローカル動作のみ。リンクを押すまで外部通信は行いません。",
            srm_elem_flame = "赤焰",
            srm_elem_flame_desc = "ハートとダイヤで燎原倍率を積み上げる。",
            srm_elem_frost = "寒霜",
            srm_elem_frost_desc = "スペードとクラブで砕氷スタックを蓄積。",
            srm_elem_wall = "築壁",
            srm_elem_wall_desc = "残りディスカードでチップ強化し最終ハンドを守る。",
            srm_elem_vine = "荊棘",
            srm_elem_vine_desc = "赤焰と界躍連鎖のための印を付与。",
            srm_elem_rift = "界躍",
            srm_elem_rift_desc = "ディスカードで倍率蓄積し最終カードを再発動。",
            srm_react_wildfire = "燎原",
            srm_react_wildfire_desc = "赤スートで赤焰の倍率を継続強化。",
            srm_react_vine_burn = "蔓燃",
            srm_react_vine_burn_desc = "赤焰で荊棘を起爆しX1.5倍率（連続6+でX1.75）。",
            srm_react_frost_shatter = "砕氷",
            srm_react_frost_shatter_desc = "寒霜3層でチップ+120・倍率+12。",
            srm_react_wall_bastion = "壁塁",
            srm_react_wall_bastion_desc = "残りディスカード強化に加え最終ハンドでチップ+60。",
            srm_react_rift_knock = "震退",
            srm_react_rift_knock_desc = "ディスカード行動ごとの倍率蓄積と印付き最終カード再発動。",
            srm_msg_wildfire = "燎原！",
            srm_msg_vine_burn = "蔓燃！",
            srm_msg_frost_shatter = "砕氷！",
            srm_msg_wall_bastion = "壁塁！",
            srm_msg_wall_shield = "壁塁シールド！",
            srm_msg_vine_mark = "荊棘印",
            srm_msg_rift_charge = "界躍チャージ",
            srm_msg_rift_knock = "震退再発動！",
            srm_msg_tree_resonance = "星盤共鳴！",
            srm_status_ready = "準備完了",
            srm_status_used = "使用済",
            srm_link_demo = "オフライン戦術デモを遊ぶ",
            srm_link_portal = "Shattered Realms 公式サイトへ",
            srm_link_sr_mc = "sr-mc（Minecraft MOD）を見る",
            srm_link_sr_mini = "sr-mini（ミニ戦術）を見る",
            srm_link_sr_wallpaper = "sr-wallpaper（壁紙）を見る",
            srm_link_issues = "GitHubで不具合を報告",
        },
    },
}
