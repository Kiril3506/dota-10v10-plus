const RESOURCE_LIST = ['gold', 'wood', 'bounty', 'lotus'];
const GRID_COLS = 6; // Number of columns in the shop-style grid
const SPECTATOR_TEAM_ID = 1;
const TOOLTIP_LAYOUT_PATH = "file://{resources}/layout/custom_game/custom_tooltip/custom_tooltip.xml";
let is_leader = false
let leader_player_id = -1;
let spectatorLeaderOverride = true;
let selectedUpgradeUnitIndex = -1;
let cachedBottomPanel = null;
let currentBuildingTab = 0;
CustomNetTables.SubscribeNetTableListener("leaders_ids", () => CheckLeaderStatus())
CustomNetTables.SubscribeNetTableListener("buildings_state", () => {
    // If state changes while selected, refresh UI
    if (selectedUpgradeUnitIndex !== -1) {
        OnSelectionChanged();
    }
});
CustomNetTables.SubscribeNetTableListener("teams_resouces", () => {
    UpdateResources();
    UpdateButtonsState();
});

GameEvents.Subscribe("update_progress_bar", (data) => {
    let panel = $("#ProgressPanel");
    let bar = $("#ProgressBar");
    if (panel && bar) {
        let val = parseFloat(data.value) || 0;
        let remaining = parseFloat(data.remaining_time) || 999; 

        if (val > 0) {
            panel.RemoveClass("Hidden");
            bar.style.width = (val * 100) + "%";

            // Threshold-based color transitions:
            // 1.0 -> Green (Forced)
            // < 0.6 -> Smoothly to Yellow
            // < 0.3 -> Smoothly to Red
            if (val >= 1.0) {
                bar.style.backgroundColor = "gradient( linear, 0% 0%, 100% 0%, from( #5aa874 ), to( #88ffaa ) )";
            } else if (val < 0.3) {
                bar.style.backgroundColor = "gradient( linear, 0% 0%, 100% 0%, from( #ff4444 ), to( #ff5454 ) )";
            } else if (val < 0.6) {
                bar.style.backgroundColor = "gradient( linear, 0% 0%, 100% 0%, from( #ffcc44 ), to( #ffff88 ) )";
            } else {
                // Between 1.0 and 0.6 it remains green
                bar.style.backgroundColor = "gradient( linear, 0% 0%, 100% 0%, from( #5aa874 ), to( #88ffaa ) )";
            }

            // Start blinking in the last 3 seconds
            bar.SetHasClass("Blinking", (remaining < 3 && remaining > 0));
        } else {
            panel.AddClass("Hidden");
            bar.style.width = "0%";
            bar.RemoveClass("Blinking");
            // Reset to default green
            bar.style.backgroundColor = "gradient( linear, 0% 0%, 100% 0%, from( #5aa874 ), to( #88ffaa ) )";
        }
    }
});

GameEvents.Subscribe("toggle_abilities_expansion", (data) => {
    let panel = $("#BottomCenterPanel");
    if (panel) {
        panel.SetHasClass("ShowFullAbilities", data.show);
    }
});

function Initialize() {
    $.GetContextPanel().style.visibility = "visible";

    InitResourcePanel();
    InitGoldSlider();
    InitBottomPanel(); 
    BuildRightBuildingPanel();
    InitRightPanelHandle();
    InitSpectatorToggle();
    InitGlobalHud();
    UpdateAbilityCooldowns();
    
    UpdateResources();
    UpdateButtonsState();
    CheckLeaderStatus();
    InitSelectionTracker();

    if (is_leader) {
        GameUI.SetCameraDistance( 1600 ) 
        let inventory_composition_layer_container = FindDotaHudElement("inventory_composition_layer_container");
        inventory_composition_layer_container.style.visibility = "collapse";
        let right_flare = FindDotaHudElement("right_flare");
        right_flare.style["margin-right"] = 35 + "px"
        right_flare.style["z-index"] = -1
        if (right_flare.FindChildTraverse("shadow")) {
            right_flare.FindChildTraverse("shadow").DeleteAsync(0);
        }
        let shadow = $.CreatePanel("Panel", right_flare, "shadow");
        shadow.style["background-color"] = "gradient( linear, 100% 0%, 0% 0%, from( #00000000 ), color-stop( .4, #00000000 ), color-stop( .6, #00000088 ), color-stop( .7, #000000c8 ), color-stop( .8, #000000e8 ), to( #000000ff ) )"
        shadow.style["margin-top"] = "12px"
        shadow.style["width"] = "100%"
        shadow.style["height"] = "100%"
        right_flare.MoveChildBefore(shadow, right_flare.GetChild(0))
        // right_flare.style.visibility = "collapse";
        let inventory = FindDotaHudElement("inventory");
        inventory.style["img-shadow"] = "3px 3px 6px 3.0 #333333b0"
        let StatBranch = FindDotaHudElement("StatBranch");
        StatBranch.style.visibility = "collapse";
        let RootInnateDisplay = StatBranch.GetParent().GetChild(1);
        RootInnateDisplay.style.visibility = "collapse";
        let AghsStatusContainer = FindDotaHudElement("AghsStatusContainer");
        AghsStatusContainer.style.visibility = "collapse";
        // let AbilitiesAndStatBranch = FindDotaHudElement("AbilitiesAndStatBranch");
        // AbilitiesAndStatBranch.style["min-width"] = "1px";
        let quickbuy = FindDotaHudElement("quickbuy");
        quickbuy.style["width"] = 335 + "px"
        let QuickBuyRows = FindDotaHudElement("QuickBuyRows");
        QuickBuyRows.FindChildTraverse("Hint").style.visibility = "collapse";
        QuickBuyRows.FindChildTraverse("Row0").style.visibility = "collapse";
        QuickBuyRows.FindChildTraverse("Row1").style.visibility = "collapse";
        QuickBuyRows.GetChild(7).style.visibility = "collapse";
        // let shop_launcher_block = FindDotaHudElement("shop_launcher_block");
        // if (shop_launcher_block.FindChildTraverse("ResourceContainer")) {
        //     shop_launcher_block.FindChildTraverse("ResourceContainer").DeleteAsync(0);
        // }
        // let ResourceContainer = $("#ResourceContainer")
        // ResourceContainer.SetParent(shop_launcher_block)
        // shop_launcher_block.MoveChildBefore(ResourceContainer, shop_launcher_block.GetChild(0))
        // let StashContainer = FindDotaHudElement("StashContainer");
        // StashContainer.style["margin-top"] = "220px";
        let ItemBuild = FindDotaHudElement("ItemBuild");
        ItemBuild.style.visibility = "collapse";
        let shop = FindDotaHudElement("shop");
        shop.style.visibility = "collapse";
        let level_stats_frame = FindDotaHudElement("level_stats_frame");
        level_stats_frame.style.visibility = "collapse";
        let StickyItemSlotContainer = FindDotaHudElement("StickyItemSlotContainer");
        StickyItemSlotContainer.style.visibility = "collapse";
        let shop_launcher_bg = FindDotaHudElement("shop_launcher_bg");
        shop_launcher_bg.style["width"] = 355 + "px"
        let ShopCourierControls = FindDotaHudElement("ShopCourierControls");
        ShopCourierControls.style.visibility = "collapse";

        $("#ResourceContainer").style.visibility = "visible";
    }
    else {
        $("#ResourceContainer").style.visibility = "collapse";
    }

    
    // $.Schedule(0.1, ()=> {
    //     if (Game.IsInToolsMode()) {
    //         ToggleSpectatorLeader()
    //     }
    // })
    
};

function BuildRightBuildingPanel() {
    let parent = $("#BuildingGrid");
    if (parent) {
        let buildings_states = CustomNetTables.GetTableValue("buildings_created", "buildings_states") || {}
        if (buildings_states[Players.GetTeam(Game.GetLocalPlayerID())] ) {
            buildings_states = buildings_states[Players.GetTeam(Game.GetLocalPlayerID())]
        }
        parent.RemoveAndDeleteChildren();
        
        // Collect all buildings for the current tab, sorted by row then col
        let tabBuildings = [];
        for (let buttonId in building_deffinotion) {
            let data = building_deffinotion[buttonId];
            if (data.layout && data.layout.tab === currentBuildingTab) {
                tabBuildings.push({ id: buttonId, data: data, row: data.layout.row, col: data.layout.col });
            }
        }
        
        // Sort by row first, then by column
        tabBuildings.sort((a, b) => {
            if (a.row !== b.row) return a.row - b.row;
            return a.col - b.col;
        });
        
        // Create buttons in flow order (left to right, top to bottom)
        for (let item of tabBuildings) {
            let buttonId = item.id;
            let data = item.data;

            if (buildings_states && buildings_states[buttonId]) {
                data.is_locked = buildings_states[buttonId].is_locked || data.is_locked;
                data.unlock_condition = buildings_states[buttonId].unlock_condition || data.unlock_condition;
            }
            
            let button = $.CreatePanel("Button", parent, buttonId);
            button.AddClass("BuildButton");
            
            let nameLabel = $.CreatePanel("Label", button, "");
            nameLabel.AddClass("BuildingName");
            nameLabel.text = $.Localize(data.title || buttonId);

            if (data.is_locked === "1") {
                button.AddClass("Locked");
                // let lockedIcon = $.CreatePanel("Panel", button, "");
                // lockedIcon.AddClass("LockedIcon");
            }
            
            if (data.icon || data.icon_radiant || data.icon_dire) {
                let iconPanel = $.CreatePanel("Image", button, "");
                iconPanel.AddClass("BuildingIcon");
                let img_path = Players.GetTeam(Game.GetLocalPlayerID()) == DOTATeam_t.DOTA_TEAM_GOODGUYS ? (data.icon_radiant || data.icon) : (data.icon_dire || data.icon)
                iconPanel.SetImage(img_path);
                iconPanel.img_path = img_path;
            } else {
                let label = $.CreatePanel("Label", button, "");
                label.AddClass("PlusIconLabel");
                label.text = "+"; 
            }
            
            let costContainer = $.CreatePanel("Panel", button, "");
            costContainer.AddClass("CostContainer");
            
            RESOURCE_LIST.forEach(res => {
                let costKey = "cost_" + res;
                if (data[costKey]) {
                    let costItem = $.CreatePanel("Panel", costContainer, "");
                    costItem.AddClass("CostItem");
                    
                    let icon = $.CreatePanel("Panel", costItem, "");
                    icon.AddClass("CostIcon");
                    icon.AddClass(Capitalize(res)); 
                    
                    let label = $.CreatePanel("Label", costItem, "");
                    label.AddClass("CostLabel");
                    label.text = data[costKey];
                }
            });

            SetupButton(buttonId, data);
        }
    }
}

function SwitchBuildingTab(tabIndex) {
    currentBuildingTab = tabIndex;
    
    for (let i = 0; i < 4; i++) {
        let tab = $("#BuildingTab" + i);
        if (tab) {
            tab.SetHasClass("Active", i === tabIndex);
        }
    }
    
    BuildRightBuildingPanel();
}

function InitBottomPanel() {
    let playerContainer = $("#PlayerAbilitiesContainer");
    let throneContainer = $("#ThroneAbilitiesContainer");
    if (!playerContainer || !throneContainer) return;

    playerContainer.RemoveAndDeleteChildren();
    throneContainer.RemoveAndDeleteChildren();
    
    for (let abilityId in abilities_definition.player_abilities) {
        CreateAbilityButton(playerContainer, abilityId, abilities_definition.player_abilities[abilityId]);
    }

    for (let abilityId in abilities_definition.throne_abilities) {
        CreateAbilityButton(throneContainer, abilityId, abilities_definition.throne_abilities[abilityId]);
    }
}

function CreateAbilityButton(container, abilityId, data) {
    let btn = $.CreatePanel("Button", container, abilityId);
    btn.AddClass("BottomButton");
    
    let icon = $.CreatePanel("Image", btn, "");
    icon.AddClass("PlaceholderIcon");
    if (data.icon) icon.SetImage(data.icon); 

    if (data.hotkey) {
        let hotkey = $.CreatePanel("Label", btn, "Hotkey");
        hotkey.AddClass("HotkeyLabel");
        hotkey.text = data.hotkey;
    }
    
    if (data.is_locked === "1") {
         btn.AddClass("Locked");
         let lockedIcon = $.CreatePanel("Panel", btn, "");
         lockedIcon.AddClass("LockedIcon");
    }

    let container_custom = $.CreatePanel("Panel", btn, "Cooldown_Custom");
    container_custom.AddClass("Cooldown_Custom");
    let overlay_custom = $.CreatePanel("Panel", container_custom, "CooldownOverlay_Custom");
    overlay_custom.AddClass("CooldownOverlay_Custom");
    let timer_custom = $.CreatePanel("Label", container_custom, "CooldownTimer_Custom");
    timer_custom.AddClass("CooldownTimer_Custom");

    DisplayCustomTooltip(btn, abilityId + "_tooltip", TOOLTIP_LAYOUT_PATH, data);

    btn.SetPanelEvent("onactivate", function() {
        let resources = GetPlayerResources();
        if (!CheckCosts(data, resources)) {
             GameUI.SendCustomHUDError($.Localize("#insufficient_resources"), "General.CastFail_InvalidTarget");
             return;
        }
        let hero = Players.GetPlayerHeroEntityIndex(Game.GetLocalPlayerID());
        Abilities.ExecuteAbility( Entities.GetAbilityByName( hero, abilityId ), hero, false );
    });
}

function UpdateAbilityCooldowns() {
    $.Schedule(Game.GetGameFrameTime(), UpdateAbilityCooldowns);
    
    let hero = Players.GetPlayerHeroEntityIndex(Game.GetLocalPlayerID());
    if (!hero) return;

    if (!cachedBottomPanel) cachedBottomPanel = $("#BottomCenterPanel");
    if (!cachedBottomPanel) return;

    for (let listKey in abilities_definition) {
        let list = abilities_definition[listKey];
        for (let abilityId in list) {
            let btn = cachedBottomPanel.FindChildTraverse(abilityId);
            if (btn) {
                let ability = Entities.GetAbilityByName(hero, abilityId);
                let container_custom = btn.FindChildTraverse("Cooldown_Custom");
                
                if (container_custom && ability !== -1) {
                    let remaining = Abilities.GetCooldownTimeRemaining(ability);
                    
                    if (remaining > 0) {
                        let duration = Abilities.GetCooldownLength(ability);
                        container_custom.style.visibility = "visible";
                        btn.SetHasClass("IsOnCooldown", true);
                        btn.enabled = false;
                        
                        let label = container_custom.FindChildTraverse("CooldownTimer_Custom");
                        if (label) label.text = Math.ceil(remaining);
                        
                        let overlay = container_custom.FindChildTraverse("CooldownOverlay_Custom");
                        if (overlay && duration > 0) {
                            overlay.style.clip = "radial( 50.0% 50.0%, 0.0deg, " + (-360 * (remaining / duration)) + "deg)";
                        }
                    } else {
                        container_custom.style.visibility = "collapse";
                        btn.SetHasClass("IsOnCooldown", false);
                        if (!btn.enabled) UpdateButtonsState();
                    }
                } else if (container_custom) {
                    container_custom.style.visibility = "collapse";
                }
            }
        }
    }
}

function InitResourcePanel() {
    let container = $("#ResourceContainer");
    if (!container) return;
    container.RemoveAndDeleteChildren();
    
    RESOURCE_LIST.forEach(res => {
        let resPanel = $.CreatePanel("Panel", container, "Res_" + res);
        resPanel.AddClass("Resource");
        
        ShowTextForPanel(resPanel, $.Localize("#" + res + "_tooltip"))

        let bg = $.CreatePanel("Panel", resPanel, "Background");
        bg.AddClass("ResourceBackground");
        bg.AddClass(res); 

        let contentPanel = $.CreatePanel("Panel", resPanel, "Content");
        contentPanel.AddClass("ResourceContent");

        if (res === 'gold') {
            let textWrapper = $.CreatePanel("Panel", contentPanel, "TextWrapper");
            textWrapper.AddClass("ResourceTextWrapper");

            let label = $.CreatePanel("Label", textWrapper, "Value");
            label.AddClass("ResourceLabel");
            label.text = "0";

            let icon = $.CreatePanel("Panel", contentPanel, "Icon");
            icon.AddClass("ResourceIcon");
            icon.AddClass(Capitalize(res)); 
            
        }
        else {
            let icon = $.CreatePanel("Panel", contentPanel, "Icon");
            icon.AddClass("ResourceIcon");
            icon.AddClass(Capitalize(res)); 
            
            // Wrapper for text to center floating text on it
            let textWrapper = $.CreatePanel("Panel", contentPanel, "TextWrapper");
            textWrapper.AddClass("ResourceTextWrapper");
    
            let label = $.CreatePanel("Label", textWrapper, "Value");
            label.AddClass("ResourceLabel");
            label.text = "0";
        }

        // if (res === 'gold') {
        //     resPanel.SetPanelEvent("oncontextmenu", () => {
        //         if (is_leader) {
        //             print($("#GoldSliderPanel"))
        //             $("#GoldSliderPanel").ToggleClass("Hidden");
        //             let panel = $("#BottomCenterPanel");
        //             if (panel && IsSpectator()) {
        //                 panel.SetHasClass("ShowFullAbilities", !panel.BHasClass("ShowFullAbilities"));
        //             }
        //             $.DispatchEvent('DOTAHideTextTooltip', resPanel);
        //         }
        //     });
        // }
        resPanel.SetPanelEvent("onactivate", () => {
            if (is_leader) {
                $.DispatchEvent('DOTAHUDToggleShop');
            }
        });
    });
}

function CheckCosts(data, resources) {
    for (const [key, value] of Object.entries(data)) {
        if (key.startsWith("cost_")) {
            let res_name = key.replace("cost_", "");
            if ((resources[res_name] || 0) < (parseInt(value) || 0)) return false;
        }
    }
    return true;
}

function UpdateButtonsState() {
    let resources = GetPlayerResources();
    let rightParent = $("#RightBuildingPanel");
    
    // if (rightParent) {
    //     for (let buttonId in building_deffinotion) {
    //         let button = rightParent.FindChildTraverse(buttonId);
    //         if (button) {
    //             let data = building_deffinotion[buttonId];
    //             if (data.is_locked === "1") {
    //                 // button.enabled = false;
    //             } else {
    //                 // button.enabled = CheckCosts(data, resources);
    //             }
    //         }
    //     }
    // }

    // let bottomParent = $("#BottomCenterPanel");
    // if (bottomParent) {
    //     let count = Math.max(Object.keys(abilities_definition.player_abilities).length, Object.keys(abilities_definition.throne_abilities).length);
    //     if (bottomParent.BHasClass("ShowFullAbilities")) {
    //          count = Object.keys(abilities_definition.player_abilities).length;
    //     }
    //     bottomParent.style.width = (count * 90 + 60) + "px";

    //      for (let listKey in abilities_definition) {
    //          let list = abilities_definition[listKey];
    //          for (let abilityId in list) {
    //              let button = bottomParent.FindChildTraverse(abilityId);
    //              if (button) {
    //                  let data = list[abilityId];
    //                  if (data.is_locked === "1") {
    //                      button.enabled = false;
    //                  } else {
    //                      button.enabled = CheckCosts(data, resources);
    //                  }
    //              }
    //          }
    //      }
    // }
}

function InitSpectatorToggle() {
    const toggle = $("#SpectatorLeaderToggle");
    if (!toggle) return;
    toggle.SetPanelEvent("onactivate", ToggleSpectatorLeader);
    UpdateSpectatorToggleUI();
}

function ToggleSpectatorLeader() {
    spectatorLeaderOverride = !spectatorLeaderOverride;
    UpdateSpectatorToggleUI();
    CheckLeaderStatus();
    let unit = Players.GetLocalPlayerPortraitUnit();
    if (is_leader) {
        let inventory_composition_layer_container = FindDotaHudElement("inventory_composition_layer_container");
        inventory_composition_layer_container.style.visibility = "collapse";
        let right_flare = FindDotaHudElement("right_flare");
        right_flare.style["margin-right"] = 35 + "px"
        right_flare.style["z-index"] = -1
        if (right_flare.FindChildTraverse("shadow")) {
            right_flare.FindChildTraverse("shadow").DeleteAsync(0);
        }
        let shadow = $.CreatePanel("Panel", right_flare, "shadow");
        shadow.style["background-color"] = "gradient( linear, 100% 0%, 0% 0%, from( #00000000 ), color-stop( .4, #00000000 ), color-stop( .6, #00000088 ), color-stop( .7, #000000c8 ), color-stop( .8, #000000e8 ), to( #000000ff ) )"
        shadow.style["margin-top"] = "12px"
        shadow.style["width"] = "100%"
        shadow.style["height"] = "100%"
        right_flare.MoveChildBefore(shadow, right_flare.GetChild(0))
        // right_flare.style.visibility = "collapse";
        let inventory = FindDotaHudElement("inventory");
        inventory.style["img-shadow"] = "3px 3px 6px 3.0 #333333b0"
        let StatBranch = FindDotaHudElement("StatBranch");
        StatBranch.style.visibility = "collapse";
        let RootInnateDisplay = StatBranch.GetParent().GetChild(1);
        RootInnateDisplay.style.visibility = "collapse";
        let AghsStatusContainer = FindDotaHudElement("AghsStatusContainer");
        AghsStatusContainer.style.visibility = "collapse";
        // let AbilitiesAndStatBranch = FindDotaHudElement("AbilitiesAndStatBranch");
        // AbilitiesAndStatBranch.style["min-width"] = "1px";
        let quickbuy = FindDotaHudElement("quickbuy");
        quickbuy.style["width"] = 335 + "px"
        let QuickBuyRows = FindDotaHudElement("QuickBuyRows");
        QuickBuyRows.FindChildTraverse("Hint").style.visibility = "collapse";
        QuickBuyRows.FindChildTraverse("Row0").style.visibility = "collapse";
        QuickBuyRows.FindChildTraverse("Row1").style.visibility = "collapse";
        QuickBuyRows.GetChild(7).style.visibility = "collapse";
        // let shop_launcher_block = FindDotaHudElement("shop_launcher_block");
        // if (shop_launcher_block.FindChildTraverse("ResourceContainer")) {
        //     shop_launcher_block.FindChildTraverse("ResourceContainer").DeleteAsync(0);
        // }
        // let ResourceContainer = $("#ResourceContainer")
        // ResourceContainer.SetParent(shop_launcher_block)
        // shop_launcher_block.MoveChildBefore(ResourceContainer, shop_launcher_block.GetChild(0))
        // let StashContainer = FindDotaHudElement("StashContainer");
        // StashContainer.style["margin-top"] = "220px";
        let ItemBuild = FindDotaHudElement("ItemBuild");
        ItemBuild.style.visibility = "collapse";
        let shop = FindDotaHudElement("shop");
        shop.style.visibility = "collapse";
        let level_stats_frame = FindDotaHudElement("level_stats_frame");
        level_stats_frame.style.visibility = "collapse";
        let StickyItemSlotContainer = FindDotaHudElement("StickyItemSlotContainer");
        StickyItemSlotContainer.style.visibility = "collapse";
        let shop_launcher_bg = FindDotaHudElement("shop_launcher_bg");
        shop_launcher_bg.style["width"] = 355 + "px"
        let ShopCourierControls = FindDotaHudElement("ShopCourierControls");
        ShopCourierControls.style.visibility = "collapse";

        $("#ResourceContainer").style.visibility = "visible";
    }
    else {
        let inventory_composition_layer_container = FindDotaHudElement("inventory_composition_layer_container");
        inventory_composition_layer_container.style.visibility = "visible";
        let right_flare = FindDotaHudElement("right_flare");
        right_flare.style["margin-right"] = 2 + "px"
        right_flare.style["z-index"] = 0
        if (right_flare.FindChildTraverse("shadow")) {
            right_flare.FindChildTraverse("shadow").DeleteAsync(0);
        }
        // right_flare.style.visibility = "visible";
        let inventory = FindDotaHudElement("inventory");
        inventory.style["img-shadow"] = null
        let StatBranch = FindDotaHudElement("StatBranch");
        // StatBranch.style.visibility = null;
        let RootInnateDisplay = StatBranch.GetParent().GetChild(1);
        // RootInnateDisplay.style.visibility = null;
        let AghsStatusContainer = FindDotaHudElement("AghsStatusContainer");
        // AghsStatusContainer.style.visibility = null;
        // let AbilitiesAndStatBranch = FindDotaHudElement("AbilitiesAndStatBranch");
        // AbilitiesAndStatBranch.style["min-width"] = "1px";
        let quickbuy = FindDotaHudElement("quickbuy");
        quickbuy.style["width"] = null
        let QuickBuyRows = FindDotaHudElement("QuickBuyRows");
        QuickBuyRows.FindChildTraverse("Hint").style.visibility = "visible";
        QuickBuyRows.FindChildTraverse("Row0").style.visibility = "visible";
        QuickBuyRows.FindChildTraverse("Row1").style.visibility = "visible";
        QuickBuyRows.GetChild(7).style.visibility = "visible";
        // let shop_launcher_block = FindDotaHudElement("shop_launcher_block");
        // if (shop_launcher_block.FindChildTraverse("ResourceContainer")) {
        //     shop_launcher_block.FindChildTraverse("ResourceContainer").DeleteAsync(0);
        // }
        // let ResourceContainer = $("#ResourceContainer")
        // ResourceContainer.SetParent(shop_launcher_block)
        // shop_launcher_block.MoveChildBefore(ResourceContainer, shop_launcher_block.GetChild(0))
        // let StashContainer = FindDotaHudElement("StashContainer");
        // StashContainer.style["margin-top"] = "220px";
        let ItemBuild = FindDotaHudElement("ItemBuild");
        ItemBuild.style.visibility = "visible";
        let shop = FindDotaHudElement("shop");
        shop.style.visibility = "visible";
        let level_stats_frame = FindDotaHudElement("level_stats_frame");
        level_stats_frame.style.visibility = null;
        let StickyItemSlotContainer = FindDotaHudElement("StickyItemSlotContainer");
        StickyItemSlotContainer.style.visibility = "visible";
        let shop_launcher_bg = FindDotaHudElement("shop_launcher_bg");
        shop_launcher_bg.style["width"] = null
        let ShopCourierControls = FindDotaHudElement("ShopCourierControls");
        ShopCourierControls.style.visibility = "visible";

        if (Entities.IsRealHero(unit)) {
            AghsStatusContainer.style.visibility = "visible";
            StatBranch.style.visibility = "visible";
            RootInnateDisplay.style.visibility = "visible";
            AghsStatusContainer.style.visibility = null;
            StatBranch.style.visibility = null;
            RootInnateDisplay.style.visibility = null;
        }
        else {
            AghsStatusContainer.style.visibility = null;
            StatBranch.style.visibility = null;
            RootInnateDisplay.style.visibility = null;
        }
        $("#ResourceContainer").style.visibility = "collapse";
    }
        // let shop = FindDotaHudElement("shop");
        // shop.style.visibility = "visible";
        // $("#RightBuildingPanel").style.visibility = "collapse";
        let shop = FindDotaHudElement("shop");
        shop.style.visibility = "collapse";
        $("#RightBuildingPanel").style.visibility = "visible";
}

function UpdateSpectatorToggleUI() {
    const toggle = $("#SpectatorLeaderToggle");
    if (!toggle) return;
    const isSpectator = IsSpectator();
    toggle.style.visibility = isSpectator ? "visible" : "collapse";
    if (!isSpectator) return;

    toggle.SetHasClass("Active", spectatorLeaderOverride);
    const label = toggle.FindChildTraverse("SpectatorToggleLabel");
    if (label) {
        label.text = spectatorLeaderOverride ? "HUD ON" : "HUD OFF";
    }
}

function SetupButton(buttonId, data) {
    let panel = $("#" + buttonId);
    if (panel) {
        let bdeff = GetBuildingDefByButtonID(buttonId);
        DisplayCustomTooltip(panel, buttonId + "_tooltip", TOOLTIP_LAYOUT_PATH, data);
        
        if (data.is_locked === "1") {
            // panel.enabled = false;
            panel.SetPanelEvent("onactivate", function() {GameUI.SendCustomHUDError($.Localize("#condition_error"), "netresov");});
            return;
        }
        
        panel.SetPanelEvent("onactivate", function() {
            let resources = GetPlayerResources();
            if (!CheckCosts(bdeff, resources)) {
                // Game.EmitSound("General.CastFail_InvalidTarget")
                GameUI.SendCustomHUDError($.Localize("#insufficient_resources"), "netresov");
                return;
            }
            Game.EmitSound("estresi")
            let hero = Players.GetPlayerHeroEntityIndex(Game.GetLocalPlayerID());
            if (hero) {
                Abilities.ExecuteAbility( Entities.GetAbilityByName( hero, "ability_point_select" ), hero, false );
                StartBuildingPlacement(buttonId, $("#" + buttonId).GetChild(1).img_path);
                $.DispatchEvent('DOTAHUDToggleShop');
            }
        });
    }
}

function CheckLeaderStatus() {
    const spectator = IsSpectator();
    if (!spectator) {
        spectatorLeaderOverride = false;
    }

    is_leader = false;
    leader_player_id = -1;

    let tbl = CustomNetTables.GetTableValue("leaders_ids", "leaders_ids") || {}
    let allPlayers = Game.GetAllPlayerIDs();

    if (spectator) {
        is_leader = spectatorLeaderOverride;
        $("#SpectatorLeaderToggle").style.visibility = "visible";
    } else {
        $("#SpectatorLeaderToggle").style.visibility = "collapse";
    }


    for (let pId of allPlayers) {
        let steam_id = GetUniverseSteamID32(pId)
        for (let key in tbl || {}) {
            if (tbl[key] == steam_id && Players.GetTeam( pId ) == Players.GetTeam( Players.GetLocalPlayer())) {
                leader_player_id = pId
                if (pId == Game.GetLocalPlayerID()) {
                    is_leader = true
                }
                break
            }
        }
    }

    if (is_leader) {
        UpdateButtonsState();
        OnSelectionChanged();
    }
    else {
    }

    UpdateSpectatorToggleUI();
}

function ToggleStrategyHud() {
    var panel = $.GetContextPanel().FindChildTraverse('MeepoBuilderRulesPanel');
    if (panel) {
        panel.ToggleClass('Open');
    }
}

function InitGlobalHud() {
    // Dynamically load Strategy HUD (Rules) for everyone
    var rulesContainer = $.CreatePanel('Panel', $.GetContextPanel(), 'StrategyHudContainer');
    rulesContainer.BLoadLayout('file://{resources}/layout/custom_game/strategy_hud/strategy_hud.xml', false, false);
    print(IsSpectator())
    if (IsSpectator()) {
        var rulesContainer1 = $.CreatePanel('Panel', $.GetContextPanel(), '');
        rulesContainer1.BLoadLayout('file://{resources}/layout/custom_game/camera_defender/camera_defender.xml', false, false);
    }
}

function InitGoldSlider() {
    let slider = $("#GoldSlider");
    let label = $("#SliderValue");
    if (slider && label) {
        slider.SetPanelEvent("onvaluechanged", () => {
            let val = Math.round(slider.value);
            label.text = val + "%";
        })
        slider.min = 5
        slider.max = 80
        slider.value = 5
        slider.default = 5
    }
}

function OnApplyGoldSlider() {
    let val = Math.round($("#GoldSlider").value);
    GameEvents.SendCustomGameEventToServer("set_gold_slider_value", { value: val });
    $("#GoldSliderPanel").AddClass("Hidden");
}

/* --- Upgrade Panel Logic --- */

function InitSelectionTracker() {
    GameEvents.Subscribe("dota_player_update_selected_unit", OnSelectionChanged);
    GameEvents.Subscribe("dota_player_update_query_unit", OnSelectionChanged);
    // Start loop
    TrackSelectedUnitPosition();
}

let ignoredNextUpdate = false;
function OnSelectionChanged() {
    if (ignoredNextUpdate) {
        ignoredNextUpdate = false;
        return;
    }
    let panel = $("#SelectedUnitPanel");
    
    let unit = Players.GetLocalPlayerPortraitUnit();

    if (Entities.GetUnitName(unit) === "npc_dota_goodguys_fort" || Entities.GetUnitName(unit) === "npc_dota_badguys_fort") {
        let hero = Players.GetPlayerHeroEntityIndex(leader_player_id);
        GameUI.SelectUnit(hero, false);
        return;
    }
    // Check leader status first
    if (!is_leader) {
        selectedUpgradeUnitIndex = -1;
        panel.SetHasClass("Visible", false);
        return;
    }

    let hero = Players.GetPlayerHeroEntityIndex(Game.GetLocalPlayerID());
    let unitName = Entities.GetUnitName(unit);
    
    if (unit === hero) {
        let AghsStatusContainer = FindDotaHudElement("AghsStatusContainer");
        AghsStatusContainer.style.visibility = "collapse";
        let StatBranch = FindDotaHudElement("StatBranch");
        StatBranch.style.visibility = "collapse";
        let RootInnateDisplay = StatBranch.GetParent().GetChild(1);
        RootInnateDisplay.style.visibility = "collapse";
        let inventory_composition_layer_container = FindDotaHudElement("inventory_composition_layer_container");
        inventory_composition_layer_container.style.visibility = "collapse";
        let right_flare = FindDotaHudElement("right_flare");
        right_flare.style["margin-right"] = 35 + "px"
        right_flare.style["z-index"] = -1
        if (right_flare.FindChildTraverse("shadow")) {
            right_flare.FindChildTraverse("shadow").DeleteAsync(0);
        }
        let shadow = $.CreatePanel("Panel", right_flare, "shadow");
        shadow.style["background-color"] = "gradient( linear, 100% 0%, 0% 0%, from( #00000000 ), color-stop( .4, #00000000 ), color-stop( .6, #00000088 ), color-stop( .7, #000000c8 ), color-stop( .8, #000000e8 ), to( #000000ff ) )"
        shadow.style["margin-top"] = "12px"
        shadow.style["width"] = "100%"
        shadow.style["height"] = "100%"
        right_flare.MoveChildBefore(shadow, right_flare.GetChild(0))
    }
    else {
        let AghsStatusContainer = FindDotaHudElement("AghsStatusContainer");
        let StatBranch = FindDotaHudElement("StatBranch");
        let RootInnateDisplay = StatBranch.GetParent().GetChild(1);
        if (Entities.IsRealHero(unit)) {
            AghsStatusContainer.style.visibility = "visible";
            StatBranch.style.visibility = "visible";
            RootInnateDisplay.style.visibility = "visible";
            AghsStatusContainer.style.visibility = null;
            StatBranch.style.visibility = null;
            RootInnateDisplay.style.visibility = null;
        }
        else {
            AghsStatusContainer.style.visibility = null;
            StatBranch.style.visibility = null;
            RootInnateDisplay.style.visibility = null;
        }
        let inventory_composition_layer_container = FindDotaHudElement("inventory_composition_layer_container");
        inventory_composition_layer_container.style.visibility = "visible";
        let right_flare = FindDotaHudElement("right_flare");
        right_flare.style["margin-right"] = 2 + "px"
        right_flare.style["z-index"] = 0
        if (right_flare.FindChildTraverse("shadow")) {
            right_flare.FindChildTraverse("shadow").DeleteAsync(0);
        }
    }
    if (Entities.GetTeamNumber(unit) != Entities.GetTeamNumber(hero)) {
        return
    }
    // Find config
    let config = null;
    for (let key in building_deffinotion) {
        if (building_deffinotion[key].real_unit_name === unitName) {
            config = building_deffinotion[key];
            break;
        }
    }

    let container = $("#UpgradeContainer");
    let nameLabel = $("#SelectedUnitName");
    
    if (config && config.building_can_upgrade) {
        selectedUpgradeUnitIndex = unit; 
        panel.SetHasClass("Visible", true);
        
        if (nameLabel) {
            nameLabel.text = $.Localize("#" + unitName).toUpperCase();
        }

        container.RemoveAndDeleteChildren(); // Clear old buttons
        
        // Handle array of upgrades
        if (config.upgrades && Array.isArray(config.upgrades)) {
            // Sequential Upgrade Logic
            let currentLevel = GetBuildingLevel(unit);
            
            // Check if there is an upgrade available for this level
            if (currentLevel < config.upgrades.length) {
                let buff = FindModifier(unit, "modifier_building_create")
                print(Buffs.GetElapsedTime( unit, buff ), (config.upgrades[currentLevel - 1]?.building_time || config.building_time || 60))
                if (Buffs.GetElapsedTime( unit, buff ) > (config.upgrades[currentLevel - 1]?.building_time || config.building_time || 60) || Game.IsInToolsMode()) {
                    let upgradeData = config.upgrades[currentLevel];
                    CreateUpgradeButton(container, upgradeData, currentLevel);
                }
                else {
                    panel.SetHasClass("Visible", false);
                }
            } else {
                // Max level reached? Maybe show nothing or a max level label
                // For now, nothing
                panel.SetHasClass("Visible", false);
            }
        }
        // Fallback for single object (legacy support)
        else if (config.upgrade) {
             CreateUpgradeButton(container, config, 0);
        }
    } else {
        selectedUpgradeUnitIndex = -1;
        panel.SetHasClass("Visible", false);
    }
}

function GetBuildingLevel(unitIndex) {
    // Attempt to get level from NetTable "buildings_state"
    // Key is likely the entity index
    let state = CustomNetTables.GetTableValue("buildings_state", String(unitIndex));
    if (state && state.level !== undefined) {
        return state.level - 1;
    }
    return 0; // Default to level 0 (first upgrade)
}

function CreateUpgradeButton(container, data, index) {
    let btn = $.CreatePanel("Button", container, "UpgradeBtn_" + index);
    btn.AddClass("UpgradeBuildingBtn");
    
    let icon = $.CreatePanel("Panel", btn, "Icon");
    icon.AddClass("UpgradeIcon");
    
    // // Allow custom icon from config, else default arrow
    // if (data.icon) {
    //     icon.style.backgroundImage = 'url("' + data.icon + '")';
    //     // If it's the arrow, we might want to keep the green wash color, but if it's a gold icon, remove it?
    //     // For now let's assume if it is not the default arrow, we disable the wash color override in CSS or here
    //     if (data.icon.indexOf("arrow_top") === -1) {
    //         icon.style.washColor = "white";
    //     }
    // }

    let tooltipData = {};
    for (let key in data) {
         tooltipData[key] = data[key];
    }
    tooltipData.is_upgrade = 1;
    DisplayCustomTooltip(btn, "UpgradeTooltip" + index, TOOLTIP_LAYOUT_PATH, tooltipData);

    btn.SetPanelEvent("onactivate", function() {
        UpgradeBuilding(data, index);
        DeselectBuilding()
    });
}

function TrackSelectedUnitPosition() {
    $.Schedule(Game.GetGameFrameTime(), TrackSelectedUnitPosition); // Faster update for smoothness

    if (selectedUpgradeUnitIndex !== -1 && Entities.IsValidEntity(selectedUpgradeUnitIndex)) {
        let origin = Entities.GetAbsOrigin(selectedUpgradeUnitIndex);
        
        // Apply vertical offset in World Space (Z-axis) 
        // This ensures the panel stays "glued" to the top of the unit correctly during camera movement
        let hpOffset = Entities.GetHealthBarOffset(selectedUpgradeUnitIndex);
        if (hpOffset === -1) hpOffset = 150; // Default if not available
        origin[2] += hpOffset;
        origin[0] += 20;

        let screenX = Game.WorldToScreenX(origin[0], origin[1], origin[2]);
        let screenY = Game.WorldToScreenY(origin[0], origin[1], origin[2]);

        // If screenX/Y are valid
        if (screenX !== -1 && screenY !== -1) {
             let panel = $("#SelectedUnitPanel");
             
             // Convert Screen Pixels to Panorama 1080p-referenced Pixels
             // We scale both X and Y by the height ratio to preserve aspect and positioning in Dota's HUD system
             let h = Game.GetScreenHeight();
             let scale = 1080.0 / h;
             
             let x = screenX * scale;
             let y = screenY * scale; // This puts us exactly at the HealthBar top position
             
             // Apply Panel Offsets (in Panorama pixels)
             // Center panel horizontally
             let panelW = panel.actuallayoutwidth || 100;
             let panelH = panel.actuallayoutheight || 64;
             
             x -= (panelW / 2); 
             y -= panelH; // Raise it to sit above the point
             y -= 25; // Additional padding from healthbar

             panel.SetPositionInPixels( x, y, 0 );
        }
    }
}

function UpgradeBuilding(data, index) {
    if (selectedUpgradeUnitIndex !== -1) {
        let cost = {}
        for (const [key, value] of Object.entries(data)) {
            if (key.startsWith("cost_")) {
                let res_name = key.replace("cost_", "");
                cost[res_name] = value;
            }
        }
        GameEvents.SendCustomGameEventToServer("upgrade_building", { 
            unit: selectedUpgradeUnitIndex,
            building_cost: cost,
            building_time: data.building_time || 60,
            level: index + 1,
        });
    }
}

function DeselectBuilding() {
    let hero = Players.GetPlayerHeroEntityIndex(Game.GetLocalPlayerID());
    GameUI.SelectUnit(hero, false);
    $("#SelectedUnitPanel").SetHasClass("Visible", false);
    selectedUpgradeUnitIndex = -1;
}

function ShowNotification(data) {
    if (data.building_name) {
        let bdef = GetBuildingDefByButtonID(data.building_name);
        data.image = data.image || Players.GetTeam(Game.GetLocalPlayerID()) == DOTATeam_t.DOTA_TEAM_GOODGUYS ? (bdef.icon_radiant || bdef.icon) : (bdef.icon_dire || bdef.icon)
    }
    let imageSrc = data.image || "";
    let text = data.text
    let container = $("#NotificationContainer");
    Game.EmitSound("Outpost.Captured.Notification")
    if (container) {
        // Create a new notification panel
        let notificationPanel = $.CreatePanel("Panel", container, "");
        notificationPanel.style.transform = "translateX(500px)";
        notificationPanel.AddClass("NotificationItem");
        
        let image = $.CreatePanel("Image", notificationPanel, "");
        image.AddClass("NotificationImage");
        image.SetImage(imageSrc);
        
        let label = $.CreatePanel("Label", notificationPanel, "");
        label.AddClass("NotificationText");
        label.text = text;
        
        // Animate in
        // notificationPanel.style.opacity = "0";
        $.Schedule(0.1, () => {
            // notificationPanel.style.opacity = "1";
            notificationPanel.style.transform = "translateX(0px)";
        });
        
        // Hide after 5 seconds with animation
        $.Schedule(15, () => {
            // notificationPanel.style.opacity = "0";
            notificationPanel.style.transform = "translateX(500px)";
            $.Schedule(0.3, () => {
                notificationPanel.DeleteAsync(0);
            });
        });
    }
}

GameEvents.Subscribe("ShowNotification", ShowNotification);

Initialize()