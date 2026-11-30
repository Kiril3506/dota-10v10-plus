"use strict";

var QUEST_LIST = [
    "pucci_quest_run",
    "pucci_quest_use_nimb",
    "pucci_quest_use_erase_disk",
    "pucci_quest_use_abakan",
    "pucci_quest_use_cmoon",
    "pucci_quest_respawn",
    "pucci_quest_stunned",
    "pucci_quest_observer_ward",
    "pucci_quest_sentry_ward",
    "pucci_quest_wave",
    "pucci_quest_damage",
    "pucci_quest_trees",
    "pucci_quest_time_acceleration",
    "pucci_quest_stand_point"
];

var QUEST_NAMES = {
    "pucci_quest_run": "Спиральная лестница",
    "pucci_quest_use_nimb": "Жук-носорог",
    "pucci_quest_use_erase_disk": "Город руин",
    "pucci_quest_use_abakan": "Инжирный пирог",
    "pucci_quest_use_cmoon": "Жук-носорог",
    "pucci_quest_respawn": "Улица скорби",
    "pucci_quest_stunned": "Жук-носорог",
    "pucci_quest_observer_ward": "Точка сингулярности",
    "pucci_quest_sentry_ward": "Точка сингулярности",
    "pucci_quest_wave": "Джотто",
    "pucci_quest_damage": "Ангел",
    "pucci_quest_trees": "Готтентот",
    "pucci_quest_time_acceleration": "Жук-носорог",
    "pucci_quest_stand_point": "Тайный император"
};

var QUEST_DESCRIPTIONS = {
    "pucci_quest_run": "Пройдите дистанцию",
    "pucci_quest_use_nimb": "Успешно используйте Нимб",
    "pucci_quest_use_erase_disk": "Используйте Erase Disc",
    "pucci_quest_use_abakan": "Выпейте виски",
    "pucci_quest_use_cmoon": "Успешно используйте C-Moon",
    "pucci_quest_respawn": "Возродитесь",
    "pucci_quest_stunned": "Оглушите врагов",
    "pucci_quest_observer_ward": "Поставьте Observer Ward",
    "pucci_quest_sentry_ward": "Поставьте Sentry Ward",
    "pucci_quest_wave": "Сработайте пассивной волной при низком здоровье",
    "pucci_quest_damage": "Нанесите урон",
    "pucci_quest_trees": "Посадите деревья",
    "pucci_quest_time_acceleration": "Убейте врагов во время ускорения времени",
    "pucci_quest_stand_point": "Захватите священные точки на карте"
};

var currentQuestName = null;
var currentProgress = 0;
var targetProgress = 0;
var isQuestActive = false;
var isMinimized = false;

function GetLoc(token, fallback) {
    if (!token) return fallback || "";
    var localized = $.Localize("#" + token);
    if (localized && localized !== "#" + token) {
        return localized;
    }
    localized = $.Localize(token);
    if (localized && localized !== token) {
        return localized;
    }
    return fallback || token;
}

function BuildWordsTracker(currentIndex) {
    var tracker = $("#WordsTracker");
    if (!tracker) return;
    tracker.RemoveAndDeleteChildren();

    for (var i = 0; i < QUEST_LIST.length; i++) {
        var dot = $.CreatePanel("Panel", tracker, "WordDot_" + i);
        dot.AddClass("WordDot");
        if (i < currentIndex) {
            dot.AddClass("Completed");
        } else if (i === currentIndex) {
            dot.AddClass("Current");
        }
    }
}

function UpdateQuestUI() {
    var panel = $("#PucciQuestContainer");
    if (!panel) return;

    var localPlayerId = Players.GetLocalPlayer();
    var heroIndex = Players.GetPlayerHeroEntityIndex(localPlayerId);
    var isPucci = false;
    if (heroIndex && heroIndex !== -1) {
        var heroName = Entities.GetUnitName(heroIndex);
        if (heroName === "npc_dota_hero_pucci") {
            isPucci = true;
        }
    }

    if (!isPucci && !isQuestActive) {
        panel.RemoveClass("Visible");
        return;
    }

    panel.AddClass("Visible");

    var questIdx = QUEST_LIST.indexOf(currentQuestName);
    var stepNumber = questIdx >= 0 ? (questIdx + 1) : 1;

    var stepLabel = $("#QuestStep");
    if (stepLabel) {
        stepLabel.text = "Слово " + stepNumber + " из " + QUEST_LIST.length;
    }

    var titleLabel = $("#QuestTitle");
    if (titleLabel) {
        var titleText = GetLoc(currentQuestName, QUEST_NAMES[currentQuestName] || "Квест Пуччи");
        titleLabel.text = titleText;
    }

    var descLabel = $("#QuestDescription");
    if (descLabel) {
        var descText = GetLoc(currentQuestName ? (currentQuestName + "_description") : null, QUEST_DESCRIPTIONS[currentQuestName] || "Выполняйте условия для пробуждения небес.");
        descLabel.text = descText;
    }

    var progressText = $("#ProgressText");
    if (progressText) {
        progressText.text = currentProgress + " / " + targetProgress;
    }

    var fill = $("#ProgressBarFilled");
    if (fill) {
        var pct = targetProgress > 0 ? Math.min(100, Math.max(0, (currentProgress / targetProgress) * 100)) : 0;
        fill.style.width = pct.toFixed(1) + "%";
    }

    BuildWordsTracker(questIdx >= 0 ? questIdx : 0);
}

function OnQuestActivate(data) {
    isQuestActive = true;
    UpdateQuestUI();
}

function OnSetQuest(data) {
    if (!data) return;
    isQuestActive = true;
    currentQuestName = data.quest_name || currentQuestName;
    currentProgress = typeof data.min === "number" ? data.min : currentProgress;
    targetProgress = typeof data.max === "number" ? data.max : targetProgress;
    UpdateQuestUI();
}

function OnSetProgress(data) {
    if (!data) return;
    currentProgress = typeof data.min === "number" ? data.min : currentProgress;
    targetProgress = typeof data.max === "number" ? data.max : targetProgress;
    UpdateQuestUI();
}

function OnQuestClose(data) {
    isQuestActive = false;
    var panel = $("#PucciQuestContainer");
    if (panel) {
        panel.RemoveClass("Visible");
    }
}

function ToggleMinimize() {
    isMinimized = !isMinimized;
    var panel = $("#PucciQuestContainer");
    var btnLabel = $("#MinimizeIcon");
    if (panel) {
        if (isMinimized) {
            panel.AddClass("Minimized");
            if (btnLabel) btnLabel.text = "+";
        } else {
            panel.RemoveClass("Minimized");
            if (btnLabel) btnLabel.text = "−";
        }
    }
}

function CheckHeroPucci() {
    var localPlayerId = Players.GetLocalPlayer();
    var heroIndex = Players.GetPlayerHeroEntityIndex(localPlayerId);
    if (heroIndex && heroIndex !== -1) {
        var heroName = Entities.GetUnitName(heroIndex);
        if (heroName === "npc_dota_hero_pucci") {
            var ab = Entities.GetAbilityByName(heroIndex, "pucci_restart_world");
            if (ab && ab !== -1 && Abilities.GetLevel(ab) > 0) {
                isQuestActive = true;
                UpdateQuestUI();
            }
        } else if (!isQuestActive) {
            var panel = $("#PucciQuestContainer");
            if (panel) panel.RemoveClass("Visible");
        }
    }
    $.Schedule(1.0, CheckHeroPucci);
}

(function() {
    GameEvents.Subscribe("pucci_quest_event_activate", OnQuestActivate);
    GameEvents.Subscribe("pucci_quest_event_set_quest", OnSetQuest);
    GameEvents.Subscribe("pucci_quest_event_set_progress", OnSetProgress);
    GameEvents.Subscribe("pucci_quest_event_close", OnQuestClose);

    CheckHeroPucci();
})();
