function get_hud() {
    var p = $.GetContextPanel();
    while (p !== null && p.id !== "Hud") {
        p = p.GetParent();
    }
    return p;
}

function find_hud_element(find) {
    return get_hud().FindChildTraverse(find);
}

function FindDotaHudElement(id) {
    return find_hud_element(id);
}

if (!GameEvents.Subscribe_custom) {
    GameEvents.Subscribe_custom = function(eventName, callback) {
        return GameEvents.Subscribe(eventName, callback);
    };
}

if (!Game.GetHeroImage) {
    Game.GetHeroImage = function(id, hero_name) {
        if (!hero_name && id !== undefined) {
            var info = Game.GetPlayerInfo(id);
            if (info && info.player_selected_hero) {
                hero_name = info.player_selected_hero;
            }
        }
        return hero_name || "npc_dota_hero_default";
    };
}

function GetSteamAccountID() {
    var localPlayerInfo = Game.GetLocalPlayerInfo();
    if (!localPlayerInfo || !localPlayerInfo.player_steamid) {
        return "0";
    }
    var steamId64 = String(localPlayerInfo.player_steamid);
    try {
        return (BigInt(steamId64) - BigInt("76561197960265728")).toString();
    } catch (e) {
        if (typeof Long !== "undefined") {
            return Long.fromString(steamId64, true).sub(Long.fromString("76561197960265728", true)).toString();
        }
        return "0";
    }
}

function GetPlayer(steamAccountID) {
    var id = steamAccountID || GetSteamAccountID();
    var playerData = CustomNetTables.GetTableValue("player_table", id);
    if (!playerData) {
        return null;
    }
    return playerData;
}

function SubscribePlayer(callback) {
    var steamId = GetSteamAccountID();
    return CustomNetTables.SubscribeNetTableListener("player_table", function (_tableName, key, value) {
        if (key === steamId && value) {
            callback(value);
        }
    });
}
