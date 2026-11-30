// Helper functions to safely get modifiers & stacks in Panorama
function FindDotaHudElement(id) {
    var hud = $.GetContextPanel();
    while (hud && hud.id !== 'Hud') {
        hud = hud.GetParent();
    }
    if (hud) {
        return hud.FindChildTraverse(id);
    }
    return null;
}

function HasModifier(unit, modifierName) {
    if (unit == null || unit === -1) return false;
    try {
        var nBuffs = Entities.GetNumBuffs(unit);
        for (var i = 0; i < nBuffs; i++) {
            var buff = Entities.GetBuff(unit, i);
            if (Buffs.GetName(unit, buff) === modifierName) {
                return true;
            }
        }
    } catch(e) {}
    return false;
}

function GetCurrentStacks(unit, modifierName) {
    if (unit == null || unit === -1) return 0;
    try {
        var nBuffs = Entities.GetNumBuffs(unit);
        for (var i = 0; i < nBuffs; i++) {
            var buff = Entities.GetBuff(unit, i);
            if (Buffs.GetName(unit, buff) === modifierName) {
                return Buffs.GetStackCount(unit, buff) || 0;
            }
        }
    } catch(e) {}
    return 0;
}

var parentHUDElements = FindDotaHudElement("HUDElements");
if (parentHUDElements) {
    var center_block = parentHUDElements.FindChildTraverse("center_block");
    if (center_block) {
        $.GetContextPanel().SetParent(center_block);
    }
}

// Initial collapse for both panels so Monika never leaks to other heroes
if ($("#NolikEnergyPanel")) {
    $("#NolikEnergyPanel").style.visibility = "collapse";
}
if ($("#MonikaStatsPanel")) {
    $("#MonikaStatsPanel").style.visibility = "collapse";
}

function UpdateHeroHudBuffs() {
    try {
        let hero_id = Players.GetLocalPlayerPortraitUnit();
        let hero = (hero_id && hero_id !== -1) ? Entities.GetUnitName(hero_id) : "";

        if (hero === "npc_dota_hero_nolik") {
            let default_energy_max = 400;
            let default_energy_level = 40;
            let maximum_energy = default_energy_max + (default_energy_level * Entities.GetLevel(hero_id));
            let current_energy = GetCurrentStacks(hero_id, "modifier_nolik_energy");

            if (HasModifier(hero_id, "modifier_nolik_helper_energy")) {
                maximum_energy = maximum_energy * 2;
            }

            if ($("#Energy")) {
                $("#Energy").text = current_energy + " / " + maximum_energy;
            }
            if ($("#NolikEnergyPanel")) {
                $("#NolikEnergyPanel").style.visibility = "visible";
            }
            var energy_background = $("#EnergyPanelBackgroundGreen");
            if (energy_background && maximum_energy > 0) {
                if (current_energy >= 0) {
                    var percent = ((maximum_energy - current_energy) * 100) / maximum_energy;
                    if (percent >= 0) {
                        energy_background.style['width'] = (100 - percent) + '%';
                    } else {
                        energy_background.style['width'] = '0%';
                    }
                }
            }
        } else {
            if ($("#NolikEnergyPanel")) {
                $("#NolikEnergyPanel").style.visibility = "collapse";
            }
        }
    } catch(e) {}

    $.Schedule(1/144, UpdateHeroHudBuffs);
}

function UpdateHeroHudBuffs2() {
    try {
        let hero_id = Players.GetLocalPlayerPortraitUnit();
        let hero = (hero_id && hero_id !== -1) ? Entities.GetUnitName(hero_id) : "";

        if (hero === "npc_dota_hero_dark_willow") {
            let stats_agility = GetCurrentStacks(hero_id, "modifier_fourtwall_agility_boost");
            let stats_strenth = GetCurrentStacks(hero_id, "modifier_fourtwall_str_boost");
            let full_stats = stats_agility + stats_strenth;

            if (full_stats > 0) {
                if ($("#MonikaStats")) {
                    $("#MonikaStats").text = stats_strenth + " / " + stats_agility;
                }
                if ($("#MonikaStatsPanel")) {
                    $("#MonikaStatsPanel").style.visibility = "visible";
                }

                var energy_background = $("#MonikaStatsPanelBackgroundGreen");
                if (energy_background && full_stats > 0) {
                    if (stats_agility >= 0) {
                        var percent = ((full_stats - stats_agility) * 100) / full_stats;
                        if (percent >= 0) {
                            energy_background.style['width'] = (100 - percent) + '%';
                        } else {
                            energy_background.style['width'] = '0%';
                        }
                    }
                }

                var MonikaStatsPanelBackground = $("#MonikaStatsPanelBackground");
                if (MonikaStatsPanelBackground && full_stats > 0) {
                    if (stats_strenth >= 0) {
                        var percent = ((full_stats - stats_strenth) * 100) / full_stats;
                        if (percent >= 0) {
                            MonikaStatsPanelBackground.style['width'] = (100 - percent) + '%';
                        } else {
                            MonikaStatsPanelBackground.style['width'] = '0%';
                        }
                    }
                }
            } else {
                if ($("#MonikaStatsPanel")) {
                    $("#MonikaStatsPanel").style.visibility = "collapse";
                }
            }
        } else {
            if ($("#MonikaStatsPanel")) {
                $("#MonikaStatsPanel").style.visibility = "collapse";
            }
        }
    } catch(e) {}

    $.Schedule(1/144, UpdateHeroHudBuffs2);
}

UpdateHeroHudBuffs();
UpdateHeroHudBuffs2();
