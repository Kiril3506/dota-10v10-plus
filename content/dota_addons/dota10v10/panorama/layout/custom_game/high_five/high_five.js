"use strict";

var g_HighFiveBtn = null;
var g_HudRoot = null;

function GetHudRoot() {
    if (g_HudRoot && g_HudRoot.IsValid()) return g_HudRoot;
    var panel = $.GetContextPanel();
    while (panel && panel.id !== "Hud") {
        panel = panel.GetParent();
    }
    g_HudRoot = panel;
    return g_HudRoot;
}

function OnHighFiveClicked() {
    var pId = Players.GetLocalPlayer();
    if (pId < 0) return;
    GameEvents.SendCustomGameEventToServer("StartHighFive", {
        PlayerID: pId
    });
    Game.EmitSound("General.ButtonClick");
}

function OnHighFiveMouseOver() {}
function OnHighFiveMouseOut() {}

function UpdateHighFivePosition() {
    var nextScheduleTime = 0.5;
    try {
        var hud = GetHudRoot();
        if (hud) {
            var lower_hud = hud.FindChildTraverse("lower_hud");
            var inventory = hud.FindChildTraverse("inventory");

            // Кэшируем кнопку или ищем её как в текущем панели, так и в lower_hud (если уже перенесли)
            if (!g_HighFiveBtn || !g_HighFiveBtn.IsValid()) {
                g_HighFiveBtn = $("#HighFiveButton") || (lower_hud ? lower_hud.FindChildTraverse("HighFiveButton") : null);
            }

            if (lower_hud && inventory && g_HighFiveBtn && g_HighFiveBtn.IsValid()) {
                var invPos = inventory.GetPositionWithinWindow();
                var lowerPos = lower_hud.GetPositionWithinWindow();

                // Проверяем также, что панель инвентаря уже отрендерилась (actuallayoutwidth > 0)
                if (invPos && lowerPos &&
                    inventory.actuallayoutwidth > 0 &&
                    isFinite(invPos.x) && isFinite(lowerPos.x) &&
                    invPos.x > 0) {

                    // Переносим родителя только тогда, когда координаты гарантированно готовы
                    if (g_HighFiveBtn.GetParent() !== lower_hud) {
                        g_HighFiveBtn.SetParent(lower_hud);
                    }

                    // Делим на uiscale, чтобы margin корректно работал на любых разрешениях экрана
                    var scale = g_HighFiveBtn.actualuiscale_x || 1.0;
                    var offset = Math.round(((invPos.x - lowerPos.x) / scale) + 8);

                    g_HighFiveBtn.style.horizontalAlign = "left";
                    g_HighFiveBtn.style.verticalAlign = "bottom";
                    g_HighFiveBtn.style.marginLeft = offset + "px";
                    g_HighFiveBtn.style.marginBottom = "136px";
                    g_HighFiveBtn.style.visibility = "visible";

                    nextScheduleTime = 1.0;
                } else {
                    nextScheduleTime = 0.1;
                }
            } else {
                nextScheduleTime = 0.2;
            }
        } else {
            nextScheduleTime = 0.2;
        }
    } catch (e) {
        $.Msg("UpdateHighFivePosition error: ", e);
        nextScheduleTime = 1.0;
    }

    $.Schedule(nextScheduleTime, UpdateHighFivePosition);
}

(function() {
    GameUI.__onHighFiveClicked = OnHighFiveClicked;

    if (!GameUI.__customHighFiveRegistered) {
        GameUI.__customHighFiveRegistered = true;
        try {
            Game.CreateCustomKeyBind("Alt+CapsLock", "CustomHighFive");
            Game.AddCommand("CustomHighFive", function() {
                if (GameUI.__onHighFiveClicked) {
                    GameUI.__onHighFiveClicked();
                }
            }, "", 0);
        } catch (e) {
            $.Msg("CustomHighFive registration error: ", e);
        }
    }

    UpdateHighFivePosition();
})();