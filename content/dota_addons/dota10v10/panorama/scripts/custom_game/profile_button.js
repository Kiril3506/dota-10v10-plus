var g_HasServerData = false;

var g_AllStats = {
    "5v5": {
        title_tag: "5 НА 5",
        mmr: 0,
        rank_name: "Рекрут I",
        rank_icon: "s2r://panorama/images/rank_tier_icons/rank1_psd.vtex",
        wins: 0,
        losses: 0,
        current_streak: 0,
        best_streak: 0,
        top_hero_1: null,
        top_hero_2: null,
        top_hero_3: null,
        avg_kda: 0.00,
        avg_kills: 0.0,
        avg_deaths: 0.0,
        avg_assists: 0.0,
        avg_gpm: 0,
        record_kills: 0,
        record_damage: 0,
        record_gold: 0
    },
    "1v1": {
        title_tag: "1 НА 1",
        mmr: 0,
        rank_name: "Рекрут I",
        rank_icon: "s2r://panorama/images/rank_tier_icons/rank1_psd.vtex",
        wins: 0,
        losses: 0,
        current_streak: 0,
        best_streak: 0,
        top_hero_1: null,
        top_hero_2: null,
        top_hero_3: null,
        avg_kda: 0.00,
        avg_kills: 0.0,
        avg_deaths: 0.0,
        avg_assists: 0.0,
        avg_gpm: 0,
        record_kills: 0,
        record_damage: 0,
        record_gold: 0
    }
};

var g_CurrentSelectedMode = "5v5";

// Приём данных от сервера
GameEvents.Subscribe("update_player_profile", function (data) {
    if (!data) return;

    // Проверяем флаг наличия данных
    g_HasServerData = (data.has_data === 1 || data.has_data === true);

    if (data["5v5"]) g_AllStats["5v5"] = data["5v5"];
    if (data["1v1"]) g_AllStats["1v1"] = data["1v1"];

    RenderProfileStats(g_AllStats[g_CurrentSelectedMode]);
});

function UpdateTopHeroSlot(rank, heroData, isMain) {
    var img = $("#HeroTop" + rank + "_Image");
    var nameLabel = $("#HeroTop" + rank + "_Name");
    var gamesLabel = $("#HeroTop" + rank + "_Games");

    // Если герой существует на сервере и поле не пустое
    if (g_HasServerData && heroData && heroData.hero && heroData.hero !== "") {
        if (img) img.heroname = heroData.hero;
        if (nameLabel) nameLabel.text = heroData.name || $.Localize("#" + heroData.hero);
        if (gamesLabel) {
            var winrate = heroData.winrate !== undefined ? heroData.winrate : 0;
            gamesLabel.text = isMain 
                ? (heroData.games || 0) + " матчей (" + winrate + "%)"
                : (heroData.games || 0) + " матчей";
        }
    } else {
        // Данных нет: очищаем иконку и выставляем статус
        if (img) img.heroname = "";
        if (nameLabel) nameLabel.text = "Нет данных";
        if (gamesLabel) {
            gamesLabel.text = isMain ? "0 матчей (0%)" : "0 матчей";
        }
    }
}

function RenderProfileStats(stats) {
    if (!stats) return;

    // Управление надписью о статусе сервера
    var statusLabel = $("#ServerStatusNotice");
    if (statusLabel) {
        if (!g_HasServerData) {
            statusLabel.text = "НЕТ ДАННЫХ НА СЕРВЕРЕ";
            statusLabel.RemoveClass("Hidden");
        } else {
            statusLabel.text = "";
            statusLabel.AddClass("Hidden");
        }
    }

    $("#RankCardHeader").text = "РЕЙТИНГ (" + (stats.title_tag || "5 НА 5") + ")";
    $("#ProfileMMRValue").text = (stats.mmr !== undefined ? stats.mmr : 0).toString();
    $("#ProfileRankName").text = stats.rank_name || "Рекрут I";
    $("#ProfileRankMedal").SetImage(stats.rank_icon || "s2r://panorama/images/rank_tier_icons/rank1_psd.vtex");

    var wins = stats.wins !== undefined ? stats.wins : 0;
    var losses = stats.losses !== undefined ? stats.losses : 0;
    var totalMatches = wins + losses;
    var winrate = totalMatches > 0 ? ((wins / totalMatches) * 100).toFixed(1) : "0.0";

    $("#ProfileWinratePercent").text = winrate + "%";
    $("#WinrateProgressFill").style.width = winrate + "%";
    $("#ProfileTotalMatches").text = totalMatches.toString();
    $("#ProfileWins").text = wins.toString();
    $("#ProfileLosses").text = losses.toString();

    $("#CurrentStreakVal").text = (stats.current_streak !== undefined ? stats.current_streak : 0).toString();
    $("#BestStreakVal").text = (stats.best_streak !== undefined ? stats.best_streak : 0).toString();

    // Обновление топ героев (если данных нет, станут пустыми)
    UpdateTopHeroSlot(1, stats.top_hero_1, true);
    UpdateTopHeroSlot(2, stats.top_hero_2, false);
    UpdateTopHeroSlot(3, stats.top_hero_3, false);

    // KDA и рекорды
    var avgKDA = typeof stats.avg_kda === "number" ? stats.avg_kda.toFixed(2) : (stats.avg_kda || "0.00");
    var avgKills = typeof stats.avg_kills === "number" ? stats.avg_kills.toFixed(1) : (stats.avg_kills || "0.0");
    var avgDeaths = typeof stats.avg_deaths === "number" ? stats.avg_deaths.toFixed(1) : (stats.avg_deaths || "0.0");
    var avgAssists = typeof stats.avg_assists === "number" ? stats.avg_assists.toFixed(1) : (stats.avg_assists || "0.0");

    $("#AvgKDA").text = avgKDA;
    $("#AvgKills").text = avgKills;
    $("#AvgDeaths").text = avgDeaths;
    $("#AvgAssists").text = avgAssists;
    $("#AvgGPM").text = (stats.avg_gpm !== undefined ? stats.avg_gpm : 0).toString();

    $("#RecordKills").text = (stats.record_kills !== undefined ? stats.record_kills : 0).toString();
    $("#RecordDamage").text = (stats.record_damage !== undefined ? stats.record_damage : 0).toString();
    $("#RecordGold").text = (stats.record_gold !== undefined ? stats.record_gold : 0).toString();
}

function SwitchGameModeStats(mode) {
    g_CurrentSelectedMode = mode;

    var btn5v5 = $("#ModeBtn_5v5");
    var btn1v1 = $("#ModeBtn_1v1");

    if (btn5v5 && btn1v1) {
        btn5v5.SetHasClass("Active", mode === "5v5");
        btn1v1.SetHasClass("Active", mode === "1v1");
    }

    RenderProfileStats(g_AllStats[mode]);
}

function FilterAchievements(category) {
    var categories = ["all", "easy", "medium", "hard", "impossible", "meme"];

    for (var i = 0; i < categories.length; i++) {
        var btn = $("#AchieveFilter_" + categories[i]);
        if (btn) {
            btn.SetHasClass("Active", categories[i] === category);
        }
    }

    var list = $("#AchievementsList");
    if (!list) return;

    var count = list.GetChildCount();
    for (var j = 0; j < count; j++) {
        var card = list.GetChild(j);
        if (category === "all") {
            card.RemoveClass("FilteredOut");
        } else {
            var hasClass = card.BHasClass("Diff_" + category);
            card.SetHasClass("FilteredOut", !hasClass);
        }
    }
}

function InitPlayerProfile() {
    var playerInfo = Game.GetLocalPlayerInfo();
    if (playerInfo && playerInfo.player_steamid) {
        var avatar = $("#ProfileAvatar");
        var nameLabel = $("#ProfilePlayerName");

        if (avatar) avatar.steamid = playerInfo.player_steamid;
        if (nameLabel) nameLabel.steamid = playerInfo.player_steamid;
    }

    // Запрос серверных данных
    GameEvents.SendCustomGameEventToServer("request_player_profile", {});

    SwitchGameModeStats(g_CurrentSelectedMode);
    InitTipSettingsUI();
}

function SwitchProfileTab(tabName) {
    var navList = $("#ProfileNavList");
    if (navList) {
        for (var i = 0; i < navList.GetChildCount(); i++) {
            navList.GetChild(i).RemoveClass("Active");
        }
    }

    var contentArea = $("#ProfileContentArea");
    if (contentArea) {
        for (var j = 0; j < contentArea.GetChildCount(); j++) {
            var child = contentArea.GetChild(j);
            child.AddClass("Hidden");
            child.style.visibility = "collapse";
        }
    }

    var targetBtn = $("#TabBtn_" + tabName);
    var targetContent = $("#TabContent_" + tabName);

    if (targetBtn) targetBtn.AddClass("Active");
    if (targetContent) {
        targetContent.RemoveClass("Hidden");
        targetContent.style.visibility = "visible";
    }
}

function ToggleProfileWindow() {
    var win = $("#ProfileWindow");
    if (!win) return;

    win.ToggleClass("Hidden");

    if (!win.BHasClass("Hidden")) {
        InitPlayerProfile();
    }
}

(function () {
    var hud = $.GetContextPanel();
    while (hud.GetParent() !== null) {
        hud = hud.GetParent();
    }

    var menuButtons = hud.FindChildTraverse("MenuButtons");
    var button = $("#CustomProfileButton");

    if (menuButtons && button) {
        button.SetParent(menuButtons);

        var scoreboardBtn = menuButtons.FindChildTraverse("ToggleScoreboardButton") 
                         || menuButtons.FindChildTraverse("ScoreboardButton");

        if (scoreboardBtn) {
            menuButtons.MoveChildAfter(button, scoreboardBtn);
        }
    }

    InitPlayerProfile();
})();

// Список героев для тултипа
var g_AllValidHeroes = [
    "npc_dota_hero_abaddon", "npc_dota_hero_alchemist", "npc_dota_hero_ancient_apparition",
    "npc_dota_hero_antimage", "npc_dota_hero_arc_warden", "npc_dota_hero_axe",
    "npc_dota_hero_bane", "npc_dota_hero_batrider", "npc_dota_hero_beastmaster",
    "npc_dota_hero_bloodseeker", "npc_dota_hero_bounty_hunter", "npc_dota_hero_brewmaster",
    "npc_dota_hero_bristleback", "npc_dota_hero_broodmother", "npc_dota_hero_centaur",
    "npc_dota_hero_chaos_knight", "npc_dota_hero_chen", "npc_dota_hero_clinkz",
    "npc_dota_hero_rattletrap", "npc_dota_hero_crystal_maiden", "npc_dota_hero_dark_seer",
    "npc_dota_hero_dazzle", "npc_dota_hero_dark_willow", "npc_dota_hero_death_prophet",
    "npc_dota_hero_disruptor", "npc_dota_hero_doom_bringer", "npc_dota_hero_dragon_knight",
    "npc_dota_hero_drow_ranger", "npc_dota_hero_earth_spirit", "npc_dota_hero_earthshaker",
    "npc_dota_hero_elder_titan", "npc_dota_hero_ember_spirit", "npc_dota_hero_enchantress",
    "npc_dota_hero_enigma", "npc_dota_hero_faceless_void", "npc_dota_hero_grimstroke",
    "npc_dota_hero_gyrocopter", "npc_dota_hero_huskar", "npc_dota_hero_invoker",
    "npc_dota_hero_wisp", "npc_dota_hero_jakiro", "npc_dota_hero_juggernaut",
    "npc_dota_hero_keeper_of_the_light", "npc_dota_hero_kunkka", "npc_dota_hero_legion_commander",
    "npc_dota_hero_largo", "npc_dota_hero_leshrac", "npc_dota_hero_lich",
    "npc_dota_hero_life_stealer", "npc_dota_hero_lina", "npc_dota_hero_lion",
    "npc_dota_hero_luna", "npc_dota_hero_lycan", "npc_dota_hero_magnataur",
    "npc_dota_hero_mars", "npc_dota_hero_medusa", "npc_dota_hero_meepo",
    "npc_dota_hero_mirana", "npc_dota_hero_monkey_king", "npc_dota_hero_naga_siren",
    "npc_dota_hero_furion", "npc_dota_hero_necrolyte", "npc_dota_hero_night_stalker",
    "npc_dota_hero_nyx_assassin", "npc_dota_hero_ogre_magi", "npc_dota_hero_omniknight",
    "npc_dota_hero_oracle", "npc_dota_hero_obsidian_destroyer", "npc_dota_hero_pangolier",
    "npc_dota_hero_phantom_assassin", "npc_dota_hero_phantom_lancer", "npc_dota_hero_phoenix",
    "npc_dota_hero_puck", "npc_dota_hero_pudge", "npc_dota_hero_pugna",
    "npc_dota_hero_queenofpain", "npc_dota_hero_razor", "npc_dota_hero_riki",
    "npc_dota_hero_sand_king", "npc_dota_hero_shadow_demon", "npc_dota_hero_nevermore",
    "npc_dota_hero_shadow_shaman", "npc_dota_hero_silencer", "npc_dota_hero_skywrath_mage",
    "npc_dota_hero_slardar", "npc_dota_hero_slark", "npc_dota_hero_snapfire",
    "npc_dota_hero_sniper", "npc_dota_hero_spectre", "npc_dota_hero_spirit_breaker",
    "npc_dota_hero_storm_spirit", "npc_dota_hero_sven", "npc_dota_hero_techies",
    "npc_dota_hero_templar_assassin", "npc_dota_hero_terrorblade", "npc_dota_hero_tidehunter",
    "npc_dota_hero_shredder", "npc_dota_hero_tinker", "npc_dota_hero_tiny",
    "npc_dota_hero_treant", "npc_dota_hero_troll_warlord", "npc_dota_hero_tusk",
    "npc_dota_hero_abyssal_underlord", "npc_dota_hero_undying", "npc_dota_hero_ursa",
    "npc_dota_hero_vengefulspirit", "npc_dota_hero_venomancer", "npc_dota_hero_viper",
    "npc_dota_hero_visage", "npc_dota_hero_void_spirit", "npc_dota_hero_warlock",
    "npc_dota_hero_weaver", "npc_dota_hero_windrunner", "npc_dota_hero_winter_wyvern",
    "npc_dota_hero_witch_doctor", "npc_dota_hero_skeleton_king", "npc_dota_hero_zuus",
    "npc_dota_hero_hoodwink", "npc_dota_hero_dawnbreaker", "npc_dota_hero_marci",
    "npc_dota_hero_primal_beast", "npc_dota_hero_muerta", "npc_dota_hero_ringmaster",
    "npc_dota_hero_accursed_demon", "npc_dota_hero_merlin", "npc_dota_hero_miku",
    "npc_dota_hero_abyss_sword", "npc_dota_hero_sword_master", "npc_dota_hero_custom_oracle",
    "npc_dota_hero_goku", "npc_dota_hero_Akame", "npc_dota_hero_felix",
    "npc_dota_hero_saitama", "npc_dota_hero_megumin", "npc_dota_hero_pyramide",
    "npc_dota_hero_migi", "npc_dota_hero_polnaref", "npc_dota_hero_Shiro",
    "npc_dota_hero_kelthuzad", "npc_dota_hero_pump", "npc_dota_hero_venom",
    "npc_dota_hero_akashi", "npc_dota_hero_frisk", "npc_dota_hero_midorima",
    "npc_dota_hero_murasakibara", "npc_dota_hero_aomine", "npc_dota_hero_kuroko",
    "npc_dota_hero_kise"
];

var g_HeroesGridInitialized = false;

function PopulateHeroesGrid() {
    var grid = $("#TooltipHeroesGrid");
    if (!grid || g_HeroesGridInitialized) return;

    for (var i = 0; i < g_AllValidHeroes.length; i++) {
        var heroName = g_AllValidHeroes[i];
        var heroIcon = $.CreatePanel("DOTAHeroImage", grid, "HeroRemain_" + heroName);
        heroIcon.AddClass("TooltipHeroIcon");
        heroIcon.heroimagestyle = "icon";
        heroIcon.heroname = heroName;

        (function(name, panel) {
            panel.SetPanelEvent("onmouseover", function() {
                $.DispatchEvent("DOTAShowTitleTextTooltip", panel, $.Localize("#" + name), "");
            });
            panel.SetPanelEvent("onmouseout", function() {
                $.DispatchEvent("DOTAHideTitleTextTooltip", panel);
            });
        })(heroName, heroIcon);
    }

    g_HeroesGridInitialized = true;
}

var g_HeroesTooltipTimer = null;
var g_HeroesTooltipPinned = false;
var g_IsMouseOverTooltip = false;

function ShowRemainingHeroes(arg1, arg2) {
    if (g_HeroesTooltipTimer) {
        $.CancelScheduled(g_HeroesTooltipTimer);
        g_HeroesTooltipTimer = null;
    }

    var tooltip = $("#RemainingHeroesTooltip");
    if (!tooltip) return;

    var type = (typeof arg1 === "string") ? arg1 : arg2;
    if (!type) type = "pantheon";

    PopulateHeroesGrid();

    var title = (type === "dagon") ? "ДАГОН 5 — ОСТАЛОСЬ:" : "ПАНТЕОН ГЕРОЕВ — ОСТАЛОСЬ:";
    $("#TooltipTitle").text = title;
    $("#TooltipCount").text = g_AllValidHeroes.length + " героев";

    tooltip.RemoveClass("Hidden");
}

function HideRemainingHeroes() {
    if (g_HeroesTooltipPinned) return;

    g_IsMouseOverTooltip = false;

    if (g_HeroesTooltipTimer) {
        $.CancelScheduled(g_HeroesTooltipTimer);
    }

    g_HeroesTooltipTimer = $.Schedule(0.18, function() {
        var tooltip = $("#RemainingHeroesTooltip");
        if (tooltip && !g_IsMouseOverTooltip && !g_HeroesTooltipPinned) {
            tooltip.AddClass("Hidden");
        }
        g_HeroesTooltipTimer = null;
    });
}

function KeepRemainingHeroes() {
    g_IsMouseOverTooltip = true;
    if (g_HeroesTooltipTimer) {
        $.CancelScheduled(g_HeroesTooltipTimer);
        g_HeroesTooltipTimer = null;
    }
}

function ToggleRemainingHeroes(arg1, arg2) {
    var tooltip = $("#RemainingHeroesTooltip");
    if (!tooltip) return;

    var type = (typeof arg1 === "string") ? arg1 : arg2;
    if (!type) type = "pantheon";

    if (!tooltip.BHasClass("Hidden") && g_HeroesTooltipPinned) {
        ForceHideRemainingHeroes();
    } else {
        g_HeroesTooltipPinned = true;
        ShowRemainingHeroes(type);
    }
}

function ForceHideRemainingHeroes() {
    g_HeroesTooltipPinned = false;
    g_IsMouseOverTooltip = false;
    if (g_HeroesTooltipTimer) {
        $.CancelScheduled(g_HeroesTooltipTimer);
        g_HeroesTooltipTimer = null;
    }
    var tooltip = $("#RemainingHeroesTooltip");
    if (tooltip) {
        tooltip.AddClass("Hidden");
    }
}

// ============================================================
// УПРАВЛЕНИЕ ТИПСАМИ (ВКЛАДКА ТИПСОВ)
// ============================================================

var g_SelectedTipTheme = "1";
var g_SelectedTipPhrase = "ХВАЛИТ";

function SwitchTipsSubTab(subTabName) {
    var root = $.GetContextPanel();
    var btnThemes = root.FindChildTraverse("TipsSubTabBtn_Themes");
    var btnPhrases = root.FindChildTraverse("TipsSubTabBtn_Phrases");
    var contentThemes = root.FindChildTraverse("TipsSubContent_Themes");
    var contentPhrases = root.FindChildTraverse("TipsSubContent_Phrases");

    var isThemes = (subTabName === "Themes");
    var isPhrases = (subTabName === "Phrases");

    if (btnThemes) btnThemes.SetHasClass("Active", isThemes);
    if (btnPhrases) btnPhrases.SetHasClass("Active", isPhrases);

    if (contentThemes) {
        contentThemes.SetHasClass("Hidden", !isThemes);
        contentThemes.style.visibility = isThemes ? "visible" : "collapse";
    }
    if (contentPhrases) {
        contentPhrases.SetHasClass("Hidden", !isPhrases);
        contentPhrases.style.visibility = isPhrases ? "visible" : "collapse";
    }
}

function SelectTipTheme(themeId) {
    g_SelectedTipTheme = themeId;
    var root = $.GetContextPanel();

    for (var i = 1; i <= 4; i++) {
        var card = root.FindChildTraverse("TipThemeCard_" + i);
        var badge = root.FindChildTraverse("TipThemeBadge_" + i);
        var isCurrent = (String(i) === String(themeId));

        if (card) card.SetHasClass("Active", isCurrent);
        if (badge) {
            badge.SetHasClass("BadgeActive", isCurrent);
            badge.text = isCurrent ? "ВЫБРАНО" : "ВЫБРАТЬ";
        }
    }

    var previewToast = root.FindChildTraverse("TipPreviewToast");
    if (previewToast) {
        for (var t = 1; t <= 4; t++) {
            previewToast.RemoveClass("TipTheme_" + t);
        }
        previewToast.AddClass("TipTheme_" + themeId);
    }

    var previewIcon = root.FindChildTraverse("TipPreviewCustomIcon");
    if (previewIcon) {
        previewIcon.SetImage("file://{images}/custom_game/tips/tip_" + themeId + ".png");
    }

    SaveTipSettings();
}

function SelectTipPhrase(phraseText, phraseId) {
    g_SelectedTipPhrase = phraseText;
    var root = $.GetContextPanel();

    for (var i = 1; i <= 9; i++) {
        var card = root.FindChildTraverse("TipPhraseCard_" + i);
        var badge = root.FindChildTraverse("TipPhraseBadge_" + i);
        var isCurrent = (String(i) === String(phraseId));

        if (card) card.SetHasClass("Active", isCurrent);
        if (badge) {
            badge.SetHasClass("BadgeActive", isCurrent);
            badge.text = isCurrent ? "ВЫБРАНО" : "ВЫБРАТЬ";
        }
    }

    var phraseLabel = root.FindChildTraverse("TipPreviewPhraseLabel");
    if (phraseLabel) {
        phraseLabel.text = phraseText;
    }

    SaveTipSettings();
}

function SaveTipSettings() {
    GameEvents.SendCustomGameEventToServer("set_player_tip_settings", {
        theme: g_SelectedTipTheme,
        phrase: g_SelectedTipPhrase
    });
}

function TestCurrentTip() {
    var upper = (g_SelectedTipPhrase || "").toUpperCase();
    if (upper.indexOf("НАЙС") !== -1) {
        Game.EmitSound("Tip_Nais_Igraesh");
    } else if (upper.indexOf("ЗАВАЛИСЬ") !== -1) {
        Game.EmitSound("Tip_Zavalis");
    } else if (upper.indexOf("СДАВАЙСЯ") !== -1) {
        Game.EmitSound("Tip_Sdavaysya");
    } else if (upper.indexOf("С ТОБОЙ") !== -1 || upper.indexOf("НЕ ВЫИГРАТЬ") !== -1) {
        Game.EmitSound("Tip_Stoboy_Nam_Ne_Vyigrat");
    } else {
        Game.EmitSound("UI.Tip_Player");
    }

    var localID = Game.GetLocalPlayerID();
    GameEvents.SendEventClientSide("PlayerTipped", {
        caster: localID,
        target: localID,
        image: g_SelectedTipTheme,
        phrase: g_SelectedTipPhrase
    });
}

function InitTipSettingsUI() {
    var root = $.GetContextPanel();
    var localID = Game.GetLocalPlayerID();
    var avatar = root.FindChildTraverse("TipPreviewSourceAvatar");
    if (avatar && localID !== -1) {
        var info = Game.GetPlayerInfo(localID);
        if (info && info.player_steamid) {
            avatar.steamid = info.player_steamid;
        }
    }

    var sourceName = root.FindChildTraverse("TipPreviewSourceName");
    if (sourceName && localID !== -1) {
        var pInfo = Game.GetPlayerInfo(localID);
        if (pInfo && pInfo.player_name) {
            sourceName.text = pInfo.player_name;
        }
    }

    SwitchTipsSubTab("Themes");
    SelectTipTheme(g_SelectedTipTheme);
    SelectTipPhrase(g_SelectedTipPhrase, "1");
}

(function() {
    $.Schedule(0.5, function() {
        InitTipSettingsUI();
    });
})();
