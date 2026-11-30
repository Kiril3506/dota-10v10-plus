function GetPlayerResources() {
    let teamId = Players.GetTeam(Game.GetLocalPlayerID());
    if (IsSpectator()) {
        teamId = Entities.GetTeamNumber(Players.GetLocalPlayerPortraitUnit());
    }
    return CustomNetTables.GetTableValue("teams_resouces", String(teamId)) || { gold: 0, wood: 0, stone: 0, bounty: 0, lotus: 0 };
}

function UpdateResources() {
    let resources = GetPlayerResources();
    let container = $("#ResourceContainer");
    if (!container) return;
    
    RESOURCE_LIST.forEach(res => {
        let val = resources[res] || 0;
        let oldVal = currentResources[res]; 
        
        let resPanel = container.FindChildTraverse("Res_" + res);
        if (resPanel) {
            let label = resPanel.FindChildTraverse("Value");
            if (label) label.text = val;
            
            if (oldVal !== undefined && val !== oldVal) {
                 TriggerResourceEffect(resPanel, val - oldVal);
            }
        }
    });
    currentResources = Object.assign({}, resources);
}

GameEvents.Subscribe("dota_player_update_selected_unit", OnSpectatorSelectionChanged);
GameEvents.Subscribe("dota_player_update_query_unit", OnSpectatorSelectionChanged);

function IsSpectator() {
    const teamId = Players.GetTeam(Game.GetLocalPlayerID());
    return teamId === SPECTATOR_TEAM_ID || (Game.IsSpectator && Game.IsSpectator()) || Game.IsInToolsMode();
}

function OnSpectatorSelectionChanged() {
    if (IsSpectator()) UpdateResources();
}

function UnlockButton(buttonId) {
    var panel = $("#" + buttonId);
    if (!panel) return;

    panel.RemoveClass("Locked");
    panel.RemoveAndDeleteChildren();
    
    var label = $.CreatePanel("Label", panel, "");
    label.AddClass("PlusIconLabel");
    label.text = "+";

    if (building_deffinotion[buttonId]) {
        building_deffinotion[buttonId].is_locked = "0";
        building_deffinotion[buttonId].unlock_condition = "";
        SetupButton(buttonId, building_deffinotion[buttonId]);
        UpdateButtonsState();
    }
}

GameEvents.Subscribe("unlock_button_lua", function(data) { UnlockButton(data.button_id); });

function SetMainHudVisibility(show) {
    const state = show ? "visible" : "collapse";
    ["RightPanelWrapper", "RightBuildingPanel", "BottomCenterPanel"].forEach(id => {
        const p = $("#" + id);
        if (p) p.style.visibility = state;
    });
    const top = $("#TopCenterPanel");
    if (top) top.style.visibility = "visible";
}

function InitRightPanelHandle() {
    const handle = $("#RightPanelHandle");
    if (handle) handle.SetPanelEvent("onactivate", ToggleRightPanelPin);
}

function ToggleRightPanelPin() {
    rightPanelPinned = !rightPanelPinned;
    UpdateRightPanelState();
}

function UpdateRightPanelState() {
    const wrapper = $("#RightPanelWrapper");
    if (wrapper) {
        wrapper.SetHasClass("Pinned", rightPanelPinned);
        wrapper.SetHasClass("Collapsed", !rightPanelPinned);
    }
}

function ToggleDotaHudElements(visible) {
    const visibility = visible ? "visible" : "collapse";
    ["center_with_stats", "BuffContainer", "shop_launcher_block", "shop"].forEach(name => {
        let el = FindDotaHudElement(name);
        if (el) el.style.visibility = visibility;
    });
}

function HideDefaultHudElements() {
    ToggleDotaHudElements(false);
}

function ShowDefaultHudElements() {
    ToggleDotaHudElements(true);
}

function TriggerResourceEffect(panel, diff) {
    if (diff == 0 || IsSpectator()) return;
    
    let pulseTarget = panel.FindChildTraverse("Content") || panel;
    pulseTarget.style.zIndex = 100;

    pulseTarget.RemoveClass("ResourceUpdateEffect");
    $.Schedule(0.01, () => {
        if (pulseTarget.IsValid()) pulseTarget.AddClass("ResourceUpdateEffect");
    });
    
    let wrapper = panel.FindChildTraverse("TextWrapper") || panel;
    let floatLabel = $.CreatePanel("Label", wrapper, "");
    floatLabel.AddClass("FloatingText");
    floatLabel.text = (diff > 0 ? "+" : "") + diff;
    floatLabel.AddClass(diff > 0 ? "ResourceGain" : "ResourceLoss");
    
    if (pulseTarget._resourceCleanupHandle) {
        $.CancelScheduled(pulseTarget._resourceCleanupHandle);
    }

    pulseTarget._resourceCleanupHandle = $.Schedule(1.5, () => {
        if (floatLabel.IsValid()) floatLabel.DeleteAsync(0);
        if (pulseTarget.IsValid()) {
            pulseTarget.RemoveClass("ResourceUpdateEffect");
            pulseTarget.style.zIndex = null;
        }
        pulseTarget._resourceCleanupHandle = null;
    });
}

function Capitalize(str) {
    return str ? str.charAt(0).toUpperCase() + str.slice(1) : "";
}

GameUI.SetMouseCallback(function(eventName, arg, arg2, arg3)
{
    if (GameUI.IsMouseDown( 0 )) {
        UnitDragged()
    }
});

let dragging_unit = null

function UnitDragged()
{
    let cursor = GameUI.GetCursorPosition()
    let position = GameUI.GetScreenWorldPosition(cursor)

    let hero = Players.GetPlayerHeroEntityIndex(Game.GetLocalPlayerID())
    if (HasModifier(hero, "modifier_ability_leader_drag")) {
        if (!dragging_unit) {
            let entities = GameUI.FindScreenEntities( cursor );
            if (entities[0]) {
                if (Entities.IsHero(entities[0]["entityIndex"]) || Entities.IsCreep( entities[0]["entityIndex"] ) && (Entities.GetTeamNumber( entities[0]["entityIndex"] ) == Entities.GetTeamNumber( hero ))) {
                    if (!HasModifier(entities[0]["entityIndex"], "modifier_ability_leader_drag_cooldown")) {
                        dragging_unit = entities[0]["entityIndex"]
                        GameUI.SetCameraTarget( dragging_unit )
                    }
                    else {
                        GameUI.SendCustomHUDError("Существо недавно получило урон", "General.CastFail_Custom");
                    }
                }
                else {
                    GameUI.SendCustomHUDError("Нельзя передвигать это существо", "General.CastFail_Custom");
                }
            }
        }
        if (dragging_unit && position && position[2] < 500 && position[2] > -10) {
            GameEvents.SendCustomGameEventToServer("event_entity_drag", {ent: dragging_unit, x: position[0], y:position[1]})
        }
        if (GameUI.IsMouseDown( 0 ) && dragging_unit) {
            $.Schedule(0, UnitDragged)
        }
        else {
            if (dragging_unit) {
                GameEvents.SendCustomGameEventToServer("event_entity_drag_stop", {ent: dragging_unit})
            }
            dragging_unit = null
            GameUI.SetCameraTarget( -1 )
        }
    }
    else {
        if (dragging_unit) {
            GameEvents.SendCustomGameEventToServer("event_entity_drag_stop", {ent: dragging_unit})
            GameUI.SetCameraTarget( -1 )
            dragging_unit = null
        }
    }
}


























const LocalizeFormat = function () {
	let formatted = arguments[0];
	for (let i = 1; i < arguments.length; i++) {
		const regex = new RegExp(`%s${i}`, 'g');
		formatted = formatted.replace(regex, arguments[i]);
	}
	return formatted;
};

const GetPlayerColorHex = (playerID) => {
	let color = Players.GetPlayerColor(playerID).toString(16);
	color = color.substring(6, 8) + color.substring(4, 6) + color.substring(2, 4) + color.substring(0, 2);
	return `#${color}`;
};


const AlertBehavior_Skip = Symbol("AlertBehavior_Skip");
const ExplicitBehaviors = {
	["modifier_oracle_prognosticate"]: AlertBehavior_Skip,
	["modifier_bounty_hunter_track"]: AlertBehavior_Skip,
	["modifier_spirit_breaker_charge_of_darkness_target"]: AlertBehavior_Skip,
	modifier_ability_test: function (data) {
		// Custom behavior example
		return [
			"#Custom_Alert_Behavior", // %s1+%s2=%s3
			[1, 2, 3]
		]
	}
}
GameEvents.Subscribe("cdota_buff_alert", function (data) {
	let [playerid, ent, serial, hasstacks] = [data.playerid, data.ent, data.serial, data.hasstacks];
	if (Players.GetTeam(playerid) != Players.GetTeam(Players.GetLocalPlayer())) return;
	let name = Buffs.GetName(ent, serial);
	if (name === "") return;
	let behavior = ExplicitBehaviors[name];
	if (behavior) {
		let [loc_string, values] = behavior(data)
		$.DispatchEvent("DOTAChatMessagePrintf", LocalizeFormat($.Localize(loc_string), ...values), playerid, 0);
	} else {
		let playerowner = Entities.GetPlayerOwnerID(ent);
		let iscontrol = Entities.GetPlayerOwnerID(ent) == playerid;
		let isdebuff = Buffs.IsDebuff(ent, serial);
		let remaining_time = Buffs.GetRemainingTime(ent, serial);
		let hasduration = Buffs.GetDuration(ent, serial) > 0 && remaining_time > 0;
		let stackcount = Buffs.GetStackCount(ent, serial);
		let ishero = Entities.IsHero(ent);
		let isenemy = Entities.IsEnemy(ent);
		let loc_string = iscontrol ? "#DOTA_Modifier_Alert" :
			ishero ?
				isenemy ? "#DOTA_Modifier_Alert_Enemy_Hero" : "#DOTA_Modifier_Alert_Ally_Hero" :
				isenemy ? "#DOTA_Modifier_Alert_Enemy_Unit" : "#DOTA_Modifier_Alert_Ally_Unit";
		let [s1, s2, s3, s4, s5, s6] = [];
		s1 = isdebuff ? "#ff0000" : "#00ff00"
		s2 = hasstacks || stackcount > 1 ? `${stackcount} ` : "";
		s3 = $.Localize("#DOTA_Tooltip_" + name);
		switch (loc_string) {
			case "#DOTA_Modifier_Alert":
				s4 = hasduration ? LocalizeFormat($.Localize("#DOTA_Modifier_Alert_Time_Remaining"), remaining_time.toFixed(1)) : "";
				$.DispatchEvent("DOTAChatMessagePrintf", LocalizeFormat($.Localize(loc_string), s1, s2, s3, s4), playerid, 0);
				break;
			default:
				s4 = GetPlayerColorHex(playerowner);
				s5 = $.Localize(`#${Entities.GetUnitName(ent)}`);
				s6 = hasduration ? LocalizeFormat($.Localize("#DOTA_Modifier_Alert_Time_Remaining"), remaining_time.toFixed(1)) : "";
				$.DispatchEvent("DOTAChatMessagePrintf", LocalizeFormat($.Localize(loc_string), s1, s2, s3, s4, s5, s6), playerid, 0);
		}
	}
})
$.RegisterForUnhandledEvent("DOTAShowBuffTooltip", function (buffpanel, ent, serial) {
	let button = buffpanel.GetChild(0);
    if (Buffs.GetClass( ent, serial ) == "modifier_lua") {
        let name = Buffs.GetName(ent, serial);
        if (button) {
        	button.SetPanelEvent("onactivate", function () {
        		if (ExplicitBehaviors[name] == AlertBehavior_Skip) {
        			Players.BuffClicked(ent, serial, IsDotaAltPressed());
        		} else if (IsDotaAltPressed()) {
        			GameEvents.SendCustomGameEventToAllClients("cdota_buff_alert", {
        				playerid: Players.GetLocalPlayer(),
        				ent: ent,
        				serial: serial,
        				hasstacks: buffpanel.BHasClass("has_stacks"),
        			});
        		}
        	});
        }
    }
})