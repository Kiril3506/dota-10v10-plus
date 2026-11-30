
let currentResources = {};
let rightPanelPinned = true;
let dragging_unit = null;
let isDraggingLoopRunning = false;
let ResourceContainer
function GetPlayerResources() {
    let teamId = Players.GetTeam(Game.GetLocalPlayerID());
    if (IsSpectator()) {
        teamId = Entities.GetTeamNumber(Players.GetLocalPlayerPortraitUnit());
    }
    return CustomNetTables.GetTableValue("teams_resouces", String(teamId)) || { gold: 0, wood: 0, bounty: 0, lotus: 0 };
}

function UpdateResources() {
    const resources = GetPlayerResources();
    const context = $.GetContextPanel();
    ResourceContainer = FindDotaHudElement("ResourceContainer") || context.FindChildTraverse("ResourceContainer");

    if (!ResourceContainer) return;

    const list = ['gold', 'wood', 'bounty', 'lotus'];

    list.forEach(res => {
        const val = resources[res] || 0;
        const oldVal = currentResources[res]; 
        
        const resPanel = ResourceContainer.FindChildTraverse("Res_" + res);
        if (resPanel) {
            const label = resPanel.FindChildTraverse("Value");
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
    return teamId === 1 || (Game.IsSpectator && Game.IsSpectator()) || Game.IsInToolsMode();
}

function OnSpectatorSelectionChanged() {
    if (IsSpectator()) {
        UpdateResources();
        $("#SpectatorLeaderToggle").style.visibility = "visible";
    }
}

function SetUpButton_lua(data) {
    const panel = $("#" + data.building_name);
    if (!panel) return;

    if (building_deffinotion[data.building_name]) {
        building_deffinotion[data.building_name].is_locked = data.is_locked || "0";
        building_deffinotion[data.building_name].unlock_condition = data.unlock_condition || "";
    }
    BuildRightBuildingPanel()
}

GameEvents.Subscribe("SetUpButton_lua", SetUpButton_lua);

function InitRightPanelHandle() {
    // Panel now opens with shop - start checking shop state
    UpdateShopPanelVisibility();
}

function UpdateShopPanelVisibility() {
    $.Schedule(0.01, UpdateShopPanelVisibility);
    
    const wrapper = $("#RightPanelWrapper");
    if (wrapper) {
        if (is_leader) {
            let isShopOpen = Game.IsShopOpen();
            if (isShopOpen && wrapper.BHasClass("ShopOpen") !== isShopOpen) {
                BuildRightBuildingPanel()
            }
            wrapper.SetHasClass("ShopOpen", isShopOpen);
        }
    }
}

function TriggerResourceEffect(panel, diff) {
    if (diff == 0 || IsSpectator()) return;
    
    let pulseTarget = panel.FindChildTraverse("Content") || panel;
    pulseTarget.style.zIndex = 100;

    pulseTarget.RemoveClass("ResourceUpdateEffect");
    // Optimized schedule
    $.Schedule(0.01, () => {
        if (pulseTarget.IsValid()) pulseTarget.AddClass("ResourceUpdateEffect");
    });
    
    let floatLabel = $.CreatePanel("Label", panel, "");
    floatLabel.AddClass("FloatingText");
    floatLabel.text = (diff > 0 ? "+" : "") + diff;
    floatLabel.AddClass(diff > 0 ? "ResourceGain" : "ResourceLoss");
    floatLabel.hittest = false;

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

GameUI.SetMouseCallback(function(eventName, arg) {
    // RMB cancels building placement
    if (GameUI.IsMouseDown(1) && typeof active_building_id !== 'undefined' && active_building_id !== null) {
        building_cancelled = true;
    }
    
    if (GameUI.IsMouseDown(0)) {
        if (!isDraggingLoopRunning) {
            UnitDragged();
        }
    }
    // Return false to allow other handlers
    return false;
});

function UnitDragged() {
    isDraggingLoopRunning = true;
    
    const cursor = GameUI.GetCursorPosition();
    const position = GameUI.GetScreenWorldPosition(cursor);
    const hero = Players.GetPlayerHeroEntityIndex(Game.GetLocalPlayerID());
    
    // Only proceed if dragging ability potential exists
    if (!HasModifier(hero, "modifier_ability_leader_drag")) {
        if (dragging_unit) {
             GameEvents.SendCustomGameEventToServer("event_entity_drag_stop", {ent: dragging_unit});
             GameUI.SetCameraTarget(-1);
             dragging_unit = null;
        }
        isDraggingLoopRunning = false;
        return;
    }

    if (!dragging_unit) {
        let entities = GameUI.FindScreenEntities(cursor);
        if (entities[0]) {
            let ent = entities[0].entityIndex;
            if ((Entities.IsHero(ent) || Entities.IsCreep(ent)) && Entities.IsControllableByAnyPlayer(ent) && (Entities.GetTeamNumber(ent) == Entities.GetTeamNumber(hero))) {
                if (!HasModifier(ent, "modifier_ability_leader_drag_cooldown")) {
                    dragging_unit = ent;
                    GameUI.SetCameraTarget(dragging_unit);
                } else {
                    GameUI.SendCustomHUDError("Существо недавно получило урон", "General.CastFail_Custom");
                }
            } else {
                GameUI.SendCustomHUDError("Нельзя передвигать это существо", "General.CastFail_Custom");
            }
        }
    }

    if (dragging_unit) {
        if (position && position[2] < 500 && position[2] > -10) {
            GameEvents.SendCustomGameEventToServer("event_entity_drag", {ent: dragging_unit, x: position[0], y: position[1]});
        }
        
        // If mouse is released, stop dragging
        if (!GameUI.IsMouseDown(0)) {
            GameEvents.SendCustomGameEventToServer("event_entity_drag_stop", {ent: dragging_unit});
            dragging_unit = null;
            GameUI.SetCameraTarget(-1);
            isDraggingLoopRunning = false;
        } else {
            // Continue loop
            $.Schedule(0.01, UnitDragged);
        }
    } else {
        // If we didn't start dragging anything, and mouse is arguably still down or we just failed to pick, 
        // we should probably stop the loop unless we want to keep trying to pick while holding down?
        // Original logic seemed to try once on click.
        // But SetMouseCallback calls this constantly. 
        // If we want "drag behavior", we usually click-and-drag.
        // If failed to pick a unit, we should stop the loop until next click?
        // But SetMouseCallback will restart it immediately if mouse is still down.
        // So we just let it terminate this frame, and SetMouseCallback re-triggers if needed.
        isDraggingLoopRunning = false;
    }
}

let items = {}
let current_item_tooltip
let item_range_check = 70
function UpdateAllEntities()
{
    $.Schedule(1, UpdateAllEntities);
    let entities = Entities.GetAllEntities()
    for (let i = 0; i < entities.length; i++) {
        let itemEntityIndex = entities[i]
        if (Entities.IsItemPhysical( itemEntityIndex )) {
            let item = Entities.GetContainedItem( itemEntityIndex )
            item &= ~0xFFFFC000;
            if ((Abilities.GetAbilityName( item ) == "item_leader_gold_radiant" && Players.GetTeam(Players.GetLocalPlayer()) == 2) ||
            (Abilities.GetAbilityName( item ) == "item_leader_gold_dire" && Players.GetTeam(Players.GetLocalPlayer()) == 3)) {
                items[item] = itemEntityIndex
            }
        }
    }
}

function UpdateBagsTooltip()
{
    if (is_leader) {
        $.Schedule(Game.GetGameFrameTime(), UpdateBagsTooltip);
    }

    const cursor = GameUI.GetCursorPosition();
    const world_position = GameUI.GetScreenWorldPosition(cursor);
    if (current_item_tooltip) {
        if (Entities.IsValidEntity( current_item_tooltip ) == false) {
            // $.DispatchEvent("DOTAHideDroppedItemTooltip");
            current_item_tooltip = null;
            return;
        }
        let current_item_position = Entities.GetAbsOrigin( current_item_tooltip );
        if (Vector.len2D(Vector.sub(world_position, current_item_position)) > item_range_check) {
            // $.DispatchEvent("DOTAHideDroppedItemTooltip");
            current_item_tooltip = null;
        }
        else {
            return; // Still in range, keep tooltip
        }
    }
    for (let [item, container] of Object.entries(items)) {
        if (Entities.IsValidEntity( container ) == false) {
            // delete items[item];
            continue;
        }
        let item_position = Entities.GetAbsOrigin( container );
        item_position[2] += 20; 
        if (world_position && Vector.len2D(Vector.sub(world_position, item_position)) < item_range_check) {

            let screenX = Game.WorldToScreenX(item_position[0], item_position[1], item_position[2]);
            let screenY = Game.WorldToScreenY(item_position[0], item_position[1], item_position[2]) - 20;
            // $.DispatchEvent("DOTAShowDroppedItemTooltip", GetDotaHud(), screenX, screenY, "item_leader_gold_radiant", 0, false)
            current_item_tooltip = container;
            return;
        }
    }
}

$.Schedule(1, ()=> {
    UpdateAllEntities()
    UpdateBagsTooltip()
});


$.RegisterForUnhandledEvent("DOTAShowDroppedItemLabelTooltip", OnDroppedItemTooltip);

let Tooltips = FindDotaHudElement("Tooltips")
function OnDroppedItemTooltip(...args) {
    if (!Tooltips) {
        Tooltips = FindDotaHudElement("Tooltips")
    }
    for (let i = 0; i < Tooltips.GetChildCount(); i++) {
        let child = Tooltips.GetChild(i);
        if (child.id && child.id.startsWith("DOTADroppedItemLabelTooltip")) {
            child.style.visibility = "collapse";
            // let label = child.FindChildTraverse("ItemNameLabel");
            // if (label) {
            //     label.text = $.Localize("#DOTA_Tooltip_item_leader_gold_radiant");
            // }
        }
    }
    // $.DispatchEvent("DOTAHideDroppedItemLabelTooltip", GetDotaHud(), 0)
    // $.Msg(args[0])
    // for (let i = 0; i < args.length; i++) {
    //     print("Dropped Item Tooltip Arg " + i + ": " + args[i]);
    // }
}









if (Game.IsInToolsMode()) {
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
    // if (Buffs.GetClass( ent, serial ) == "modifier_lua") {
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
    // }
})
}


let shop = FindDotaHudElement("shop")
let ItemCombines = FindDotaHudElement("ItemCombines")
let is_shop_inited = false
let update_table = {}

function BorderShopItems()
{
    if (!shop) {
        shop = FindDotaHudElement("shop")
    }
    if (shop && !is_shop_inited) {
        $.Schedule(1, ()=>{Traverse(shop)});
        is_shop_inited = true
    }
    if (!ItemCombines) {
        ItemCombines = FindDotaHudElement("ItemCombines") 
    }
    if (ItemCombines && is_shop_inited) {
        Traverse(ItemCombines)
    }
    $.Schedule(0, BorderShopItems);
}

function Traverse(panel) {
    for (var i = 0; i < panel.GetChildCount(); i++) {
        var child = panel.GetChild(i);
        Traverse(child);
        if (child.paneltype == "DOTAShopItem") {
            let item_name = child?.GetChild(0)?.itemname
            if (item_name == "item_ward_observer" && !(item_name in update_table)) {
                update_table[item_name] = {stock_label: child.FindChildTraverse("StockAmount"), custom_label_stock: $("#" + item_name).GetChild(0)}
            }
            if (item_name == "item_ward_sentry" && !(item_name in update_table)) {
                update_table[item_name] = {stock_label: child.FindChildTraverse("StockAmount"), custom_label_stock: $("#" + item_name).GetChild(0)}
            }
            if (item_name == "item_smoke_of_deceit" && !(item_name in update_table)) {
                update_table[item_name] = {stock_label: child.FindChildTraverse("StockAmount"), custom_label_stock: $("#" + item_name).GetChild(0)}
            }
        }
    }
}

$.RegisterForUnhandledEvent("StyleClassesChanged", ClearChatBadgesEvent );
function ClearChatBadgesEvent(panel)
{
    if (panel == null) { return }
    if (panel.id != "shop") { return }
    if (panel.BHasClass("ShopOpen") && !is_shop_inited) {
        BorderShopItems()
    }
}

function UpdateItemsStock()
{
    $.Schedule(1, ()=>{UpdateItemsStock()});
    for (let item_name in update_table) {
        if (update_table[item_name].stock_label.GetParent().BHasClass("ShowStockAmount")) {
            update_table[item_name].custom_label_stock.text = update_table[item_name].stock_label.text
        }
        else {
            update_table[item_name].custom_label_stock.text = "0"
        }
    }
}

UpdateItemsStock()