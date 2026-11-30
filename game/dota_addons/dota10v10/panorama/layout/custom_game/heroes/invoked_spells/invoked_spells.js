var HERO_SPELL_DATA = {
    "npc_dota_hero_invoker": {
        title: "ЗАКЛИНАНИЯ ИНВОКЕРА (27)",
        subtitle: "Важен точный порядок нажатия сфер!",
        btnText: "Скиллы",
        columns: [
            {
                header: "QUAS (Q) — 1-я сфера",
                headerClass: "Q",
                spells: [
                    { orbs: ["Q", "Q", "Q"], ability: "invoker_cold_snap_lua" },
                    { orbs: ["Q", "Q", "W"], ability: "invoker_ghost_walk_lua" },
                    { orbs: ["Q", "Q", "E"], ability: "invoker_ice_wall_lua" },
                    { orbs: ["Q", "W", "Q"], ability: "invoker_betrayal_lua" },
                    { orbs: ["Q", "W", "W"], ability: "invoker_tornado_blast_lua" },
                    { orbs: ["Q", "W", "E"], ability: "invoker_deafening_blast_lua" },
                    { orbs: ["Q", "E", "Q"], ability: "invoker_power_word_lua" },
                    { orbs: ["Q", "E", "W"], ability: "invoker_refresher_lua" },
                    { orbs: ["Q", "E", "E"], ability: "invoker_shroud_of_flames_lua" }
                ]
            },
            {
                header: "WEX (W) — 1-я сфера",
                headerClass: "W",
                spells: [
                    { orbs: ["W", "Q", "Q"], ability: "invoker_mana_burn_lua" },
                    { orbs: ["W", "Q", "W"], ability: "invoker_mana_burn_aoe_lua" },
                    { orbs: ["W", "Q", "E"], ability: "invoker_soul_blast_lua" },
                    { orbs: ["W", "W", "Q"], ability: "invoker_tornado_lua" },
                    { orbs: ["W", "W", "W"], ability: "invoker_emp_lua" },
                    { orbs: ["W", "W", "E"], ability: "invoker_alacrity_lua" },
                    { orbs: ["W", "E", "Q"], ability: "invoker_scout_lua" },
                    { orbs: ["W", "E", "W"], ability: "invoker_death_lua" },
                    { orbs: ["W", "E", "E"], ability: "invoker_lightning_shield_lua" }
                ]
            },
            {
                header: "EXORT (E) — 1-я сфера",
                headerClass: "E",
                spells: [
                    { orbs: ["E", "Q", "Q"], ability: "invoker_boiling_vapor" },
                    { orbs: ["E", "Q", "W"], ability: "invoker_magnetic_singularity_custom" },
                    { orbs: ["E", "Q", "E"], ability: "invoker_magma_fracture" },
                    { orbs: ["E", "W", "Q"], ability: "invoker_magnetic_flare" },
                    { orbs: ["E", "W", "W"], ability: "invoker_plasma_thrust" },
                    { orbs: ["E", "W", "E"], ability: "invoker_thermal_beam" },
                    { orbs: ["E", "E", "Q"], ability: "invoker_forge_spirit_lua" },
                    { orbs: ["E", "E", "W"], ability: "invoker_chaos_meteor_lua" },
                    { orbs: ["E", "E", "E"], ability: "invoker_sun_strike_lua" }
                ]
            }
        ]
    },
    "npc_dota_hero_aang": {
        title: "СПОСОБНОСТИ ААНГА (10)",
        subtitle: "Комбинации стихий (Q — Вода, W — Ветер, E — Огонь)",
        btnText: "Скиллы",
        columns: [
            {
                header: "Вода и Воздух",
                headerClass: "Q",
                spells: [
                    { orbs: ["Q", "Q", "Q"], ability: "aang_lunge" },
                    { orbs: ["Q", "Q", "W"], ability: "aang_ice_wall" },
                    { orbs: ["Q", "Q", "E"], ability: "aang_vacuum" },
                    { orbs: ["W", "W", "W"], ability: "aang_fast_hit" },
                    { orbs: ["Q", "W", "W"], ability: "aang_jumping" }
                ]
            },
            {
                header: "Огонь и Баланс",
                headerClass: "E",
                spells: [
                    { orbs: ["W", "W", "E"], ability: "aang_agility" },
                    { orbs: ["E", "E", "E"], ability: "aang_fire_hit" },
                    { orbs: ["Q", "E", "E"], ability: "aang_lightning" },
                    { orbs: ["W", "E", "E"], ability: "aang_firestone" },
                    { orbs: ["Q", "W", "E"], ability: "aang_avatar" }
                ]
            }
        ]
    },
    "npc_dota_hero_kakashi": {
        title: "ТЕХНИКИ КАКАШИ (10)",
        subtitle: "Комбинации печатей (Q — Суйтон, W — Райтон, E — Дотон)",
        btnText: "Скиллы",
        columns: [
            {
                header: "Суйтон и Райтон",
                headerClass: "Q",
                spells: [
                    { orbs: ["Q", "Q", "Q"], ability: "kakashi_raikiri" },
                    { orbs: ["Q", "Q", "W"], ability: "kakashi_lightning_hit" },
                    { orbs: ["Q", "Q", "E"], ability: "kakashi_shadow_clone" },
                    { orbs: ["W", "W", "W"], ability: "kakashi_tornado" },
                    { orbs: ["Q", "W", "W"], ability: "kakashi_graze_wave" }
                ]
            },
            {
                header: "Дотон и Шаринган",
                headerClass: "E",
                spells: [
                    { orbs: ["W", "W", "E"], ability: "kakashi_susano" },
                    { orbs: ["E", "E", "E"], ability: "kakashi_lightning" },
                    { orbs: ["Q", "E", "E"], ability: "kakashi_ligning_sphere" },
                    { orbs: ["W", "E", "E"], ability: "kakashi_meteor" },
                    { orbs: ["Q", "W", "E"], ability: "kakashi_sharingan" }
                ]
            }
        ]
    }
};

var currentHeroName = null;
var isOpen = false;
var spellRowRefs = [];

function ShowToggleTooltip() {
    var btn = $("#SpellListToggleBtn");
    if (btn && currentHeroName && HERO_SPELL_DATA[currentHeroName]) {
        $.DispatchEvent("DOTAShowTextTooltip", btn, HERO_SPELL_DATA[currentHeroName].title);
    }
}

function HideToggleTooltip() {
    var btn = $("#SpellListToggleBtn");
    if (btn) {
        $.DispatchEvent("DOTAHideTextTooltip", btn);
    }
}

function ToggleSpellList() {
    isOpen = !isOpen;
    var win = $("#SpellListWindow");
    if (win) {
        win.style.visibility = isOpen ? "visible" : "collapse";
        win.SetHasClass("Open", isOpen);
    }
}

function CloseSpellList() {
    isOpen = false;
    var win = $("#SpellListWindow");
    if (win) {
        win.style.visibility = "collapse";
        win.RemoveClass("Open");
    }
}

function BuildSpellPanel(heroName) {
    var data = HERO_SPELL_DATA[heroName];
    if (!data) return;

    if ($("#SpellListToggleLabel")) {
        $("#SpellListToggleLabel").text = data.btnText;
    }
    if ($("#SpellListTitle")) {
        $("#SpellListTitle").text = data.title;
    }
    if ($("#SpellListSubtitle")) {
        $("#SpellListSubtitle").text = data.subtitle;
    }

    var colsContainer = $("#SpellListColumns");
    if (!colsContainer) return;
    colsContainer.RemoveAndDeleteChildren();
    spellRowRefs = [];

    for (var c = 0; c < data.columns.length; c++) {
        var colData = data.columns[c];
        var colPanel = $.CreatePanel("Panel", colsContainer, "");
        colPanel.AddClass("SpellColumn");
        if (c === data.columns.length - 1) {
            colPanel.AddClass("LastColumn");
        }

        var colHeader = $.CreatePanel("Label", colPanel, "");
        colHeader.AddClass("ColumnHeader");
        colHeader.AddClass(colData.headerClass || "Default");
        colHeader.text = colData.header;

        for (var s = 0; s < colData.spells.length; s++) {
            var spell = colData.spells[s];
            var row = $.CreatePanel("Panel", colPanel, "");
            row.AddClass("SpellRow");

            var iconWrap = $.CreatePanel("Panel", row, "");
            iconWrap.AddClass("SpellIconWrap");

            var img = $.CreatePanel("DOTAAbilityImage", iconWrap, "");
            img.AddClass("SpellIcon");
            img.abilityname = spell.ability;

            (function(targetImg, abilityName) {
                targetImg.SetPanelEvent("onmouseover", function() {
                    $.DispatchEvent("DOTAShowAbilityTooltip", targetImg, abilityName);
                });
                targetImg.SetPanelEvent("onmouseout", function() {
                    $.DispatchEvent("DOTAHideAbilityTooltip", targetImg);
                });
            })(img, spell.ability);

            var cdLabel = $.CreatePanel("Label", iconWrap, "");
            cdLabel.AddClass("SpellCDLabel");
            cdLabel.hittest = false;
            cdLabel.text = "";

            var nameLabel = $.CreatePanel("Label", row, "");
            nameLabel.AddClass("SpellName");
            var locKey = "#DOTA_Tooltip_ability_" + spell.ability;
            var localized = $.Localize(locKey);
            if (!localized || localized === locKey) {
                localized = spell.ability;
            }
            nameLabel.text = localized;

            var orbsPanel = $.CreatePanel("Panel", row, "");
            orbsPanel.AddClass("OrbBadges");
            for (var o = 0; o < spell.orbs.length; o++) {
                var orbLetter = spell.orbs[o];
                var badge = $.CreatePanel("Panel", orbsPanel, "");
                badge.AddClass("OrbBadge");
                badge.AddClass(orbLetter);
                var badgeLbl = $.CreatePanel("Label", badge, "");
                badgeLbl.text = orbLetter;
            }

            spellRowRefs.push({
                row: row,
                cdLabel: cdLabel,
                abilityName: spell.ability
            });
        }
    }
}

function UpdateCooldowns(unit) {
    for (var i = 0; i < spellRowRefs.length; i++) {
        var item = spellRowRefs[i];
        var ab = Entities.GetAbilityByName(unit, item.abilityName);
        if (ab && ab !== -1) {
            var cd = Abilities.GetCooldownTimeRemaining(ab);
            if (cd && cd > 0.1) {
                item.row.AddClass("OnCooldown");
                item.cdLabel.text = Math.ceil(cd).toString();
            } else {
                item.row.RemoveClass("OnCooldown");
                item.cdLabel.text = "";
            }
        } else {
            item.row.RemoveClass("OnCooldown");
            item.cdLabel.text = "";
        }
    }
}

function HideAllSpellPanels() {
    var container = $("#InvokedSpellsContainer");
    var btn = $("#SpellListToggleBtn");
    if (container) {
        container.style.visibility = "collapse";
        container.RemoveClass("Visible");
    }
    if (btn) {
        btn.style.visibility = "collapse";
    }
    currentHeroName = null;
    CloseSpellList();
}

function UpdateInvokedSpellsHUD() {
    try {
        var unit = Players.GetLocalPlayerPortraitUnit();
        var unitName = (unit && unit !== -1) ? Entities.GetUnitName(unit) : "";

        if (unitName && HERO_SPELL_DATA[unitName]) {
            var container = $("#InvokedSpellsContainer");
            var btn = $("#SpellListToggleBtn");
            if (container) {
                container.style.visibility = "visible";
                container.AddClass("Visible");
            }
            if (btn) {
                btn.style.visibility = "visible";
            }
            if (currentHeroName !== unitName) {
                currentHeroName = unitName;
                BuildSpellPanel(unitName);
            }
            if (isOpen) {
                UpdateCooldowns(unit);
            }
        } else {
            HideAllSpellPanels();
        }
    } catch (e) {}
}

function TickInvokedSpells() {
    UpdateInvokedSpellsHUD();
    $.Schedule(0.15, TickInvokedSpells);
}

(function() {
    HideAllSpellPanels();
    GameEvents.Subscribe("dota_player_update_selected_unit", UpdateInvokedSpellsHUD);
    GameEvents.Subscribe("dota_player_update_query_unit", UpdateInvokedSpellsHUD);
    GameEvents.Subscribe("dota_player_update_hero_selection", UpdateInvokedSpellsHUD);
    TickInvokedSpells();
})();
