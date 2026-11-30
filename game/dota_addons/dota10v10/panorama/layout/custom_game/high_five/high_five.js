"use strict";

function OnHighFiveClicked() {
    var pId = Players.GetLocalPlayer();
    if (pId < 0) return;
    GameEvents.SendCustomGameEventToServer("StartHighFive", {
        PlayerID: pId
    });
    Game.EmitSound("General.ButtonClick");
}

function OnHighFiveMouseOver() {
    var btn = $("#HighFiveButton");
    if (btn) {
        $.DispatchEvent("DOTAShowTitleTextTooltip", btn, "Дать пять", "Нажмите или используйте комбинацию клавиш ALT + CAPSLOCK, чтобы дать пять союзнику или сопернику!");
    }
}

function OnHighFiveMouseOut() {
    var btn = $("#HighFiveButton");
    if (btn) {
        $.DispatchEvent("DOTAHideTitleTextTooltip", btn);
    }
}

function UpdateHighFivePosition() {
    var nextScheduleTime = 1.0;
    try {
        var hud = $.GetContextPanel();
        while (hud && hud.id !== "Hud") {
            hud = hud.GetParent();
        }

        if (hud) {
            var lower_hud = hud.FindChildTraverse("lower_hud");
            var inventory = hud.FindChildTraverse("inventory");
            var btn = $("#HighFiveButton");

            if (lower_hud && inventory && btn) {
                if (btn.GetParent() !== lower_hud) {
                    btn.SetParent(lower_hud);
                }

                var invPos = inventory.GetPositionWithinWindow();
                var lowerPos = lower_hud.GetPositionWithinWindow();

                if (invPos && lowerPos &&
                    typeof invPos.x === "number" && !isNaN(invPos.x) && isFinite(invPos.x) &&
                    typeof lowerPos.x === "number" && !isNaN(lowerPos.x) && isFinite(lowerPos.x)) {
                    
                    var offset = Math.round(invPos.x - lowerPos.x + 8);
                    btn.style.horizontalAlign = "left";
                    btn.style.verticalAlign = "bottom";
                    btn.style.marginLeft = offset + "px";
                    btn.style.marginBottom = "136px";
                    btn.style.visibility = "visible";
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
