var g_EnemyData = {}; // Храним пришедшие данные

function UpdateUI(data) {
    var enemyList = $("#EnemyList");
    enemyList.RemoveAndDeleteChildren();
    g_EnemyData = data.enemies;

    for (var entIndex in data.enemies) {
        var enemy = data.enemies[entIndex];
        var panel = $.CreatePanel("Panel", enemyList, "");
        panel.BLoadLayoutSnippet("EnemyHero");
        panel.FindChildInLayoutFile("HeroIcon").heroname = enemy.name;
        
        // Передаем индекс врага в функцию клика
        panel.FindChildInLayoutFile("HeroIcon").SetPanelEvent("onactivate", (function(idx) {
            return function() { ShowEnemyDetails(idx); };
        })(entIndex));
    }
}

function ShowEnemyDetails(entIndex) {
    var details = $("#DetailsWindow");
    var skillsList = $("#SkillsList");
    details.RemoveClass("Hidden");
    skillsList.RemoveAndDeleteChildren();

    var enemy = g_EnemyData[entIndex];
    
    // Проходим по всем скиллам этого героя
    for (var abilityName in enemy.abilities) {
        var progress = enemy.abilities[abilityName];
        var row = $.CreatePanel("Panel", skillsList, "");
        row.BLoadLayoutSnippet("AbilityProgress");
        
        row.FindChildInLayoutFile("AbilityIcon").abilityname = abilityName;
        row.FindChildInLayoutFile("SkillBar").value = progress;
        row.FindChildInLayoutFile("ProgressLabel").text = progress + "/10";
    }
}

GameEvents.Subscribe("akashi_update_progress", UpdateUI);

(function() {
    $.Msg("Akashi Menu Loaded");
    GameEvents.Subscribe("akashi_update_progress", UpdateUI);
})();

function ToggleAkashiMenu() {
    var menu = $("#MainContainer");
    menu.ToggleClass("Hidden");
    // Включаем клики только когда меню видно
    menu.hittest = !menu.HasClass("Hidden");
}

function InitAkashiButton() {
    var hud = $.GetContextPanel().GetParent().GetParent().GetParent();
    var talentTree = hud.FindChildTraverse("StatBranch");
    var btn = $("#AkashiTalentButton");

    if (talentTree && btn) {
        btn.SetParent(talentTree);
        $.Msg("Akashi UI: Button successfully moved to StatBranch");
    } else {
        $.Msg("Akashi UI: Error! StatBranch not found, button remains in root.");
    }
}

// Запуск при загрузке
(function() {
    InitAkashiButton();
    GameEvents.Subscribe("akashi_update_progress", UpdateUI);
})();

// Overlord Истинное видение - отображение способностей и перезарядок над врагами
(function() {
    var g_OverlordTargets = {};
    var g_OverlordPanels = {};
    var g_Root = $.GetContextPanel();
    var g_Container = g_Root.FindChildTraverse("OverlordCooldownContainer");
    if (!g_Container) {
        g_Container = $.CreatePanel("Panel", g_Root, "OverlordCooldownContainer");
        g_Container.style.width = "100%";
        g_Container.style.height = "100%";
        g_Container.hittest = false;
    }

    function EnsureOverlordPanel(entIndex) {
        var panel = g_OverlordPanels[entIndex];
        if (!panel || !panel.IsValid()) {
            panel = $.CreatePanel("Panel", g_Container, "OverlordCD_" + entIndex);
            panel.style.flowChildren = "right";
            panel.style.backgroundColor = "#000000cc";
            panel.style.borderRadius = "4px";
            panel.style.padding = "2px";
            panel.style.border = "1px solid #444444";
            panel.hittest = false;
            g_OverlordPanels[entIndex] = panel;
        }
        var abilities = g_OverlordTargets[entIndex] || {};
        var keys = Object.keys(abilities).sort(function(a, b) { return Number(a) - Number(b); });
        var idx = 0;
        for (var i = 0; i < keys.length; i++) {
            var ab = abilities[keys[i]];
            if (!ab || !ab.name) continue;
            var slot = panel.GetChild(idx);
            if (!slot) {
                slot = $.CreatePanel("Panel", panel, "");
                slot.style.width = "28px";
                slot.style.height = "28px";
                slot.style.margin = "1px";
                slot.hittest = false;
                var img = $.CreatePanel("DOTAAbilityImage", slot, "AbImg");
                img.style.width = "100%";
                img.style.height = "100%";
                img.hittest = false;
                var overlay = $.CreatePanel("Panel", slot, "AbOverlay");
                overlay.style.width = "100%";
                overlay.style.height = "100%";
                overlay.style.backgroundColor = "#000000bb";
                overlay.hittest = false;
                var lbl = $.CreatePanel("Label", slot, "AbLabel");
                lbl.style.align = "center center";
                lbl.style.color = "#ffffff";
                lbl.style.fontSize = "13px";
                lbl.style.fontWeight = "bold";
                lbl.style.textShadow = "0px 0px 3px 3.0 #000000";
                lbl.hittest = false;
            }
            var img = slot.FindChild("AbImg");
            var overlay = slot.FindChild("AbOverlay");
            var lbl = slot.FindChild("AbLabel");
            if (img) img.abilityname = ab.name;
            var cd = Number(ab.cooldown || 0);
            var lvl = Number(ab.level || 0);
            if (lvl <= 0) {
                if (overlay) overlay.style.visibility = "visible";
                if (lbl) lbl.text = "";
            } else if (cd > 0) {
                if (overlay) overlay.style.visibility = "visible";
                if (lbl) lbl.text = String(cd);
            } else {
                if (overlay) overlay.style.visibility = "collapse";
                if (lbl) lbl.text = "";
            }
            slot.style.visibility = "visible";
            idx++;
        }
        while (panel.GetChildCount() > idx) {
            var extra = panel.GetChild(idx);
            extra.style.visibility = "collapse";
            idx++;
        }
    }

    function OnOverlordVisionUpdate(data) {
        var entIndex = Number(data.entindex);
        g_OverlordTargets[entIndex] = data.abilities || {};
        EnsureOverlordPanel(entIndex);
    }

    function OnOverlordVisionRemove(data) {
        var entIndex = Number(data.entindex);
        delete g_OverlordTargets[entIndex];
        if (g_OverlordPanels[entIndex]) {
            if (g_OverlordPanels[entIndex].IsValid()) {
                g_OverlordPanels[entIndex].DeleteAsync(0);
            }
            delete g_OverlordPanels[entIndex];
        }
    }

    function UpdateOverlordWorldPanels() {
        var sw = Game.GetScreenWidth();
        var sh = Game.GetScreenHeight();
        for (var k in g_OverlordPanels) {
            var entIndex = Number(k);
            var panel = g_OverlordPanels[k];
            if (!panel || !panel.IsValid()) {
                delete g_OverlordPanels[k];
                continue;
            }
            if (!Entities.IsValidEntity(entIndex) || !Entities.IsAlive(entIndex) || Entities.IsOutOfGame(entIndex)) {
                panel.style.visibility = "collapse";
                continue;
            }
            var origin = Entities.GetAbsOrigin(entIndex);
            if (!origin) {
                panel.style.visibility = "collapse";
                continue;
            }
            var offset = Entities.GetHealthBarOffset(entIndex);
            if (!offset || offset < 100) offset = 200;
            var wx = Game.WorldToScreenX(origin[0], origin[1], origin[2] + offset + 55);
            var wy = Game.WorldToScreenY(origin[0], origin[1], origin[2] + offset + 55);
            if (wx < 0 || wy < 0 || wx > sw || wy > sh) {
                panel.style.visibility = "collapse";
                continue;
            }
            panel.style.visibility = "visible";
            var uix = panel.actualuiscale_x || 1;
            var uiy = panel.actualuiscale_y || 1;
            var pw = (panel.actuallayoutwidth || 150) / uix;
            var ph = (panel.actuallayoutheight || 32) / uiy;
            var x = (wx / uix) - (pw / 2);
            var y = (wy / uiy) - ph;
            panel.style.position = Math.round(x) + "px " + Math.round(y) + "px 0px";
        }
        $.Schedule(0.03, UpdateOverlordWorldPanels);
    }

    GameEvents.Subscribe("overlord_vision_update", OnOverlordVisionUpdate);
    GameEvents.Subscribe("overlord_vision_remove", OnOverlordVisionRemove);
    UpdateOverlordWorldPanels();
})();
