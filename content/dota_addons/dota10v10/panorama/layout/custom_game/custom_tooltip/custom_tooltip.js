function SetupTooltip() {
    // $.Msg("Setting up custom tooltip");
    var panel = $.GetContextPanel();
    
    // Check upgrade
    var isUpgrade = panel.GetAttributeInt("is_upgrade", 0);
    var titleLabel = $("#TooltipTitle");
    
    // Title
    var title = panel.GetAttributeString("title", "");
    if (isUpgrade === 1) {
        titleLabel.text = $.Localize(title);
        // titleLabel.AddClass("IsUpgrade");
    } else {
        titleLabel.text = $.Localize(title);
        // titleLabel.RemoveClass("IsUpgrade");
    }
    
    // Building Time in Header
    var buildingTime = panel.GetAttributeString("building_time", "");
    var btContainer = $("#BuildingTimeContainer");
    var btLabel = $("#BuildingTimeLabel");
    if (btContainer && btLabel) {
        if (buildingTime && buildingTime !== "" && buildingTime !== 0 && buildingTime !== "0") {
             btLabel.text = buildingTime + "s";
             btContainer.style.visibility = "visible";
        } else {
             btContainer.style.visibility = "collapse";
        }
    }

    // Stats (Cooldown, Range, AOE)
    var statsContainer = $("#StatsContainer");
    if (statsContainer) {
        statsContainer.RemoveAndDeleteChildren();
        var cooldown = panel.GetAttributeString("cooldown", "");
        if (cooldown && cooldown !== "" && cooldown !== 0 && cooldown !== "0") CreateStat(statsContainer, "Cooldown", cooldown);

        var castRange = panel.GetAttributeString("radius", "");
        if (castRange && castRange !== "" && castRange !== 0 && castRange !== "0") CreateStat(statsContainer, "CastRange", castRange);

        var aoe = panel.GetAttributeString("aoe", "");
        if (aoe && aoe !== "" && aoe !== 0 && aoe !== "0") CreateStat(statsContainer, "Radius", aoe);
        
        statsContainer.style.visibility = statsContainer.GetChildCount() > 0 ? "visible" : "collapse";
    }

    // Description
    var desc = panel.GetAttributeString("description", "");
    desc = desc.replace("%+%", "+");
    $("#TooltipDescription").html = true
    $("#TooltipDescription").text = $.Localize(desc);

    
    // Produced Resources
    var producedContainer = $("#ProducedResourcesContainer");
    if (producedContainer) {
        producedContainer.RemoveAndDeleteChildren();
        var producedStr = panel.GetAttributeString("produced_resources", "");
        if (producedStr !== "") {
            try {
                var produced = JSON.parse(producedStr);
                
                for (var key in produced) {
                    CreateResourceItem(producedContainer, key, produced[key]);
                }
            } catch(e) { $.Msg("Error parsing produced_resources: " + e); }
        }
        producedContainer.style.visibility = producedContainer.GetChildCount() > 0 ? "visible" : "collapse";
    }

    var condition = panel.GetAttributeString("unlock_condition", "")
    var conditionLabel = $("#UnlockCondition");
    conditionLabel.text = $.Localize(condition);

    // Check for locked state to style the tooltip red
    var isLocked = panel.GetAttributeInt("is_locked", 0);
    if (isLocked === 1) {
        panel.AddClass("Locked");
        conditionLabel.style.visibility = "visible";
    } else {
        panel.RemoveClass("Locked");
        conditionLabel.style.visibility = "collapse";
    }

    // Sub Descriptions
    var subDescStr = panel.GetAttributeString("sub_descriptions", "");
    var container = $("#SubDescriptionsContainer");
    container.RemoveAndDeleteChildren();
    
    if (subDescStr !== "") {
        try {
            // Try JSON parse first
            var subs = JSON.parse(subDescStr);
            if (Array.isArray(subs)) {
                for (var i = 0; i < subs.length; i++) {
                     CreateSubDescription(container, subs[i], i);
                }
            } else if (typeof subs === 'object') {
                 // Key-Value pairs?
                 for (var key in subs) {
                     CreateSubDescription(container, subs[key], key);
                 }
            }
        } catch(e) {
            // Fallback to ;; splitter
            var subs = subDescStr.split(";;");
            for (var i = 0; i < subs.length; i++) {
                CreateSubDescription(container, subs[i], i);
            }
        }
    }
    
    // Costs
    var resources = GetPlayerResources();
    UpdateCost("CostWood", "wood", resources["wood"]);
    UpdateCost("CostStone", "stone", resources["stone"]);
    UpdateCost("CostGold", "gold", resources["gold"]);
    UpdateCost("CostBounty", "bounty", resources["bounty"]);
    UpdateCost("CostLotus", "lotus", resources["lotus"]);
}

function CreateStat(parent, type, value) {
    var item = $.CreatePanel("Panel", parent, "");
    item.AddClass("StatItem");
    
    var icon = $.CreatePanel("Panel", item, "");
    icon.AddClass("StatIcon");
    icon.AddClass(type);
    
    var label = $.CreatePanel("Label", item, "");
    label.AddClass("StatValue");
    label.text = value;
}

function CreateResourceItem(parent, resourceName, value) {
    var className = resourceName.charAt(0).toUpperCase() + resourceName.slice(1).toLowerCase();
    
    var item = $.CreatePanel("Panel", parent, "");
    item.AddClass("ResourceItem");
    
    var label = $.CreatePanel("Label", item, "");
    label.html = true;
    
    var color = "#ffffff";
    var res = resourceName.toLowerCase();
    if (res === "wood") color = "#A47551";     // Brown
    else if (res === "lotus") color = "#da70d6"; // Purple/Orchid
    else if (res === "gold") color = "#FFD700";   // Gold/Yellow
    else if (res === "bounty") color = "#FFA500"; // Yellow-Orange

    value = String(value).replace("%+%", "+");

    var segments = value.split("+");
    var coloredSegments = [];
    
    for (var i = 0; i < segments.length; i++) {
        var seg = segments[i].trim();
        if (seg === "") continue;
        
        var prefix = (i === 0 && seg.charAt(0) !== "+" && seg.charAt(0) !== "-") ? "+" : "";
        
        if (seg.indexOf("/") !== -1) {
            var parts = seg.split("/");
            // Color only the first part of each segment (the amount)
            coloredSegments.push("<font color='" + color + "'>" + prefix + parts[0].trim() + "</font>/" + parts[1].trim());
        } else {
            coloredSegments.push("<font color='" + color + "'>" + prefix + seg + "</font>");
        }
    }
    
    label.text = coloredSegments.join(" + ");

    var icon = $.CreatePanel("Panel", item, "");
    icon.AddClass("ResourceIcon");
    icon.AddClass(className);
}

function CreateSubDescription(container, text, index) {
    var label = $.CreatePanel("Label", container, "SubDesc" + index);
    label.html = true;
    
    // If text is object, maybe extract text field?
    if (typeof text === 'object' && text.text) {
        label.text = text.text.replace("%+%", "+");
    } else {
        label.text = String(text).replace("%+%", "+");
    }
    label.AddClass("SubDescriptionLabel");
}

function GetPlayerResources() {
    // Default 0 if table not found
    var defaultRes = { gold: 0, lumber: 0, bounty: 0, lotus: 0 };
    var teamId = Players.GetTeam(Game.GetLocalPlayerID());
    var resources = CustomNetTables.GetTableValue("teams_resouces", String(teamId));
    
    if (resources) {
        return resources;
    }
    return defaultRes;
}

function UpdateCost(elementIdPrefix, resourceName, currentAmount) {
    // looking for attributes like cost_wood, cost_stone
    var attr = "cost_" + resourceName;
    var costValStr = $.GetContextPanel().GetAttributeString(attr, "0");
    var costVal = parseInt(costValStr);
    
    var panel = $("#" + elementIdPrefix + "Panel");
    var label = $("#" + elementIdPrefix);
    
    if (label) {
        label.text = costValStr;
        
        // Check for insufficient resources
        // Ensure currentAmount is treated as number
        var current = parseInt(currentAmount) || 0;
        if (current < costVal) {
            label.AddClass("InsufficientResource");
        } else {
            label.RemoveClass("InsufficientResource");
        }
    }
    
    if (panel) {
        if (costValStr === "0" || costValStr === "") {
            panel.style.visibility = "collapse";
        } else {
            panel.style.visibility = "visible";
        }
    }
}

(function() {
    SetupTooltip();
})();