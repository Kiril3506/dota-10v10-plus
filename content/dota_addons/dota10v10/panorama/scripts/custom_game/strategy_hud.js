"use strict";

let is_leader = false;

var RULES_DEFAULT = [
    { text: "В вашей команде присутствует ПИДОРАС. Вы - опушенийный еблан.", style: "RuleTextInfo" },
    { type: 'separator' },
    { text: "ПИДОРАС может устанавливать хуйню которая вам нахуй не нужна которые", style: "RuleTextDefault" },
    { text: "Каждая постройка требует определенные ресурсы: золото, дерево, баунти руны, лотусы", style: "RuleTextDefault" },
    { text: "Вы можете помочь ПИДАРАСУ потому что он немощь ебаный, хуярить деревья, пиздить крипов у керри и собирая баунти руны с лотусами говна", style: "RuleTextDefault" },
    { text: "Способности ПИДОРАСА нихуя не помогут в игре, например вам больше не нужно вардить а сказать керри чтоб сам купил, покупать смоки или дасты и тд.", style: "RuleTextDefault" },
];

var RULES_LEADER = [
    { text: "Ваш стиль игры будет координально отличаться,", style: "RuleTextInfo" },
    { text: "Вам придется говорить всей команде что они бездари и занималься менеджментом ресурсов чтобы привести свою команду к поражений ведь больше они не заслуживают.", style: "RuleTextDefault" },
    { type: 'separator' },
    { text: "Вы можете устанавливать хуйню которая вам нахуй не нужна которые", style: "RuleTextDefault" },
    { text: "Каждая хуйня требует определенные ресурсы: золото, дерево, баунти руны, лотусы говна", style: "RuleTextDefault" },
    { text: "Вы можете устанавливать вашу хуйню только вблизи уже имеющихся хуйни", style: "RuleTextDefault" },
    { text: "В категории 'Ресурсы' все хуйни неуязвимы", style: "RuleTextDefault" },
    // { text: "Так же вы можете помогать вашей команде давая кратковременные бонусы", style: "RuleTextDefault" },
    { type: 'separator' },
    { text: "РЕСУРСЫ", style: "RuleTextHighlight" },
    { text: "Золото — С крипов которые пиздят саппи с определнным шансом выпадают мешочки с золотом, если ваши союхники пиздят крипа, то шанс выпадения выше. Мешочки можно поднять с пола нажав по ним ПКМ", style: "RuleTextDefault" },
    { text: "Дерево — Получаете когда союзники пиздят семью трента (1-3)", style: "RuleTextDefault" },
    { text: "Баунти — Получаете когда союзники поднимают баунти", style: "RuleTextDefault" },
    { text: "Лотусы — Учитываются лотосы говна, которые есть в инвентаре у ваших союзников <br> маленький - 1 <br> средний - 10 <br> большой - 30 <br>", style: "RuleTextDefault" },
    { type: 'separator' },
    { text: "ПОСТРОЙКИ", style: "RuleTextHighlight" },
    { text: "Каждая хуйня имеет уникальный эффект, откройте магазин чтобы узнать подробнее", style: "RuleTextDefault" },
    { text: "СПОСОБНОСТИ", style: "RuleTextHighlight" },
    { text: "Ваш ПИДОРАС имеет уникальные способности, грамотное использование которых приведет вашу команду к поражению", style: "RuleTextDefault" },
    { text: "Когда вы потеряете неуязвимость откроются дополнительные способности и вы станете аккбаером", style: "RuleTextDefault" },
];

function InitRules() {
    var container = $("#RulesContent");
    if (!container) {
        $.Msg("[strategy_hud] RulesContent not found");
        return;
    }

    var rightMain = FindDotaHudElement("RightContainerMain");
    if (rightMain) {
        rightMain.style.visibility = "collapse";
    }

    container.RemoveAndDeleteChildren();

    var currentRules = is_leader ? RULES_LEADER : RULES_DEFAULT;

    for (var i = 0; i < currentRules.length; i++) {
        var it = currentRules[i];

        // If explicit separator entry
        if (it && it.type === 'separator') {
            var sep = $.CreatePanel("Panel", container, "RuleSep_manual_" + i);
            sep.AddClass("RuleSeparator");
            continue;
        }

        // If shorthand separator using text '---'
        if (it && it.text === '---') {
            var sep2 = $.CreatePanel("Panel", container, "RuleSep_shorthand_" + i);
            sep2.AddClass("RuleSeparator");
            continue;
        }

        // Normal text item
        if (it && it.text) {
            var label = $.CreatePanel("Label", container, "RuleItem_" + i);
            label.AddClass("RuleItem");
            label.AddClass(it.style || "RuleTextDefault");
            label.html = true;
            label.text = it.text;
        }
    }
}

function CheckLeaderStatus() {
    let steam_id = GetUniverseSteamID32(Game.GetLocalPlayerID());
    let tbl = CustomNetTables.GetTableValue("leaders_ids", "leaders_ids") || {};
    let was_leader = is_leader;
    is_leader = false; 
    
    for (let key in tbl) {
        if (tbl[key] == steam_id) {
            is_leader = true;
            break;
        }
    }
    
    if (was_leader !== is_leader) {
        InitRules();
        UpdateLeaderPanel();
    }
    UpdateLeaderPanel();
}

function UpdateLeaderPanel() {
    var panel = $("#StrategyLeaderPanel");
    if (panel) {
        panel.SetHasClass("Visible", is_leader);
    }
}

CustomNetTables.SubscribeNetTableListener("leaders_ids", () => CheckLeaderStatus());

function UpdateRulesPanelState() {
    var panel = $("#MeepoBuilderRulesPanel");
    if (!panel) return;

    var state = Game.GetState();
    var right = FindDotaHudElement("RightContainer");
    if (right) {
        right.FindChildrenWithClassTraverse("StrategyGameRulesPanel").forEach(child => {
            if (child !== panel) {
                child.DeleteAsync(0);
            }
        })
    }

    if (state <= DOTA_GameState.DOTA_GAMERULES_STATE_STRATEGY_TIME) {
        let RadiantTeamPlayers = FindDotaHudElement("RadiantTeamPlayers")
        let DireTeamPlayers = FindDotaHudElement("DireTeamPlayers")
        if (RadiantTeamPlayers) {
            for (let i = 0; i < RadiantTeamPlayers.GetChildCount(); i++) {
                let HeroImage = RadiantTeamPlayers.GetChild(i).FindChildTraverse("HeroImage")
                if (HeroImage && HeroImage.heroname == "morphling") 
                {
                    let fix_hero_portrait = HeroImage.FindChildTraverse("fix_hero_portrait")
                    if (fix_hero_portrait == null)
                    {
                        fix_hero_portrait = $.CreatePanel('Panel', HeroImage, "fix_hero_portrait");
                        fix_hero_portrait.style.width = "100%"
                        fix_hero_portrait.style.height = "100%"
                        fix_hero_portrait.style.backgroundImage = 'url( "s2r://' + 'panorama/images/heroes/npc_dota_hero_allied_coach_psd.vtex")';
                        fix_hero_portrait.style.backgroundSize = "100% 100%"
                    } 
                }
            }
        }
        if (DireTeamPlayers) {
            for (let i = 0; i < RadiantTeamPlayers.GetChildCount(); i++) {
                let HeroImage = DireTeamPlayers.GetChild(i).FindChildTraverse("HeroImage")
                if (HeroImage && HeroImage.heroname == "rubick")
                {
                    let fix_hero_portrait = HeroImage.FindChildTraverse("fix_hero_portrait")
                    if (fix_hero_portrait == null)
                    {
                        fix_hero_portrait = $.CreatePanel('Panel', HeroImage, "fix_hero_portrait");
                        fix_hero_portrait.style.width = "100%"
                        fix_hero_portrait.style.height = "100%"
                        fix_hero_portrait.style.backgroundImage = 'url( "s2r://' + 'panorama/images/heroes/npc_dota_hero_enemy_coach_psd.vtex")';
                        fix_hero_portrait.style.backgroundSize = "100% 100%"
                    } 
                }
            }
        }
        if (right && panel.GetParent() !== right) {
            panel.SetParent(right);
        }
        panel.RemoveClass("Centered");
        panel.RemoveClass("Open");
        panel.style.visibility = "visible"; 
    } else {

        var root = $.GetContextPanel(); 
        if (panel.GetParent() !== root) {
            panel.SetParent(root);
        }
        panel.AddClass("Centered");
    }
}

(function () {
    $.Schedule(0.5 , ()=>{
        CheckLeaderStatus();
        InitRules();
        UpdateRulesPanelState();
    });
})();