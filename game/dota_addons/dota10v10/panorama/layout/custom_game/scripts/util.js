function GetDotaHud() {
    let panel = $.GetContextPanel();
    while (panel && panel.id !== 'Hud') {
        panel = panel.GetParent();
    }
    if (!panel) {
        return $.GetContextPanel();
    }
    return panel;
}

function FindDotaHudElement(id) {
    var hud = GetDotaHud();
    if (hud) {
        return hud.FindChildTraverse(id);
    }
    return null;
}

const Localize = (str) => $.Localize(`#${str}`);

function print(...args) {
    let str = args.shift();
    let i = 0;
    str = str.replace(/%s/g, () => String(args[i++]));
    $.Msg(str);
}

function GetKeyBind(name) {
    var contextPanel = $.GetContextPanel();
    $.CreatePanel(`DOTAHotkey`, contextPanel, '', {
        keybind: name,
    });
    var keyElement = contextPanel.GetChild(contextPanel.GetChildCount() - 1);
    keyElement.DeleteAsync(0);
    return keyElement.GetChild(0).text;
}

if (!GameUI.CustomUIConfig().player_fullnames) {
    GameUI.CustomUIConfig().player_fullnames = {};
}

function RequestGuildName(player_id) {
    let playerInfo = Game.GetPlayerInfo(player_id);
    if (playerInfo == undefined) return;
    GameUI.CustomUIConfig().player_fullnames[player_id] = GameUI.CustomUIConfig().player_fullnames[player_id] || playerInfo.player_name;
    let name_panel = $.CreatePanel("DOTAUserName", $.GetContextPanel(), "");
    name_panel.steamid = playerInfo.player_steamid;
    let name_label = name_panel.GetChild(0);
    $.Schedule(0.1, () => {
        if (name_label.text != undefined && name_label.text != "[!g:user_account_id]") {
            GameUI.CustomUIConfig().player_fullnames[player_id] = name_label.text;
        }
        name_panel.DeleteAsync(0);
    });
}

function RequestAllGuildNames() {
    for (let i = 0; i < 5; i++) {
        RequestGuildName(i);
    }
}

const ACCURATE_PLAYER_COLORS = {
    "4294931763": "#3375FF",
    "4290772838": "#66FFBF",
    "4290707647": "#BF00BF",
    "4278972659": "#F3F00B",
    "4278217727": "#FF6B00"
};

function GetRealPlayerColor(player_id) {
    return ACCURATE_PLAYER_COLORS[Players.GetPlayerColor(player_id)] || "#FFFFFF";
}

function IsInSelectionArea(pt, radius) {
    return (pt[0]*pt[0] + pt[1]*pt[1] >= (radius || 100)*(radius || 100));
}

function sign(p1, p2, p3) {
    return (p1[0] - p3[0]) * (p2[1] - p3[1]) - (p2[0] - p3[0]) * (p1[1] - p3[1]);
}

function IsInTriangle(pt, vec1, vec2, vec3) {
    let d1, d2, d3, has_neg, has_pos;
    d1 = sign(pt, vec1, vec2);
    d2 = sign(pt, vec2, vec3);
    d3 = sign(pt, vec3, vec1);
    has_neg = (d1 < 0) || (d2 < 0) || (d3 < 0);
    has_pos = (d1 > 0) || (d2 > 0) || (d3 > 0);
    return !(has_neg && has_pos);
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

// Global CustomUIConfig exposure
GameUI.CustomUIConfig().GetDotaHud = GetDotaHud;
GameUI.CustomUIConfig().FindDotaHudElement = FindDotaHudElement;
GameUI.CustomUIConfig().HasModifier = HasModifier;
GameUI.CustomUIConfig().GetCurrentStacks = GetCurrentStacks;
