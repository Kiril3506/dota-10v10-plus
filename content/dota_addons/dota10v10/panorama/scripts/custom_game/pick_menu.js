var ALL_PICKABLE_HEROES = [

    { name: "accursed_demon", attr: "agility" },

    { name: "abyss_sword", attr: "agility" },

    { name: "Akame", attr: "agility" },

    { name: "akashi", attr: "agility" },

    { name: "felix", attr: "intelligence" },

    { name: "frisk", attr: "agility" },

    { name: "kelthuzad", attr: "intelligence" },

    { name: "megumin", attr: "intelligence" },

    { name: "merlin", attr: "intelligence" },

    { name: "migi", attr: "strength" },

    { name: "polnaref", attr: "agility" },

    { name: "pump", attr: "intelligence" },

    { name: "pyramide", attr: "strength" },

    { name: "saitama", attr: "strength" },

    { name: "scp173", attr: "agility" },

    { name: "scp192", attr: "strength" },

    { name: "sword_master", attr: "agility" },

    { name: "venom", attr: "strength" },

    { name: "aang", attr: "intelligence" },

    { name: "abdul", attr: "strength" },

    { name: "azazin", attr: "strength" },

    { name: "aomine", attr: "agility" },

    { name: "ashab_tamaev", attr: "strength" },

    { name: "ayano", attr: "strength" },

    { name: "bigrussianboss", attr: "strength" },

    { name: "gachi", attr: "agility" },

    { name: "bukin", attr: "strength" },

    { name: "v1lat", attr: "intelligence" },

    { name: "valakas", attr: "strength" },

    { name: "van", attr: "agility" },

    { name: "versuta", attr: "strength" },

    { name: "vjlink", attr: "strength" },

    { name: "garold", attr: "strength" },

    { name: "guts", attr: "strength" },

    { name: "gitelman", attr: "agility" },

    { name: "gojo", attr: "intelligence" },

    { name: "goku", attr: "universal" },

    { name: "golovach", attr: "strength" },

    { name: "homunculus", attr: "intelligence" },

    { name: "gorin", attr: "agility" },

    { name: "gorshok", attr: "universal" },

    { name: "grem", attr: "strength" },

    { name: "johncena", attr: "strength" },

    { name: "mina", attr: "universal" },

    { name: "dio", attr: "intelligence" },

    { name: "doljan", attr: "intelligence" },

    { name: "druzhko", attr: "intelligence" },

    { name: "durov", attr: "strength" },

    { name: "stone_dwayne", attr: "strength" },

    { name: "bogdan", attr: "universal" },

    { name: "vernon", attr: "strength" },

    { name: "evrei", attr: "universal" },

    { name: "mum", attr: "strength" },

    { name: "zema", attr: "intelligence" },

    { name: "illidan", attr: "universal" },

    { name: "kadet", attr: "agility" },

    { name: "kakashi", attr: "universal" },

    { name: "bullet", attr: "strength" },

    { name: "kaneki", attr: "strength" },

    { name: "kirito", attr: "agility" },

    { name: "kise", attr: "universal" },

    { name: "klichko", attr: "strength" },

    { name: "rat", attr: "universal" },

    { name: "kudes", attr: "strength" },

    { name: "kurumi", attr: "agility" },

    { name: "midorima", attr: "intelligence" },

    { name: "girl", attr: "agility" },

    { name: "monika", attr: "agility" },

    { name: "morgenshtern", attr: "intelligence" },

    { name: "murasakibara", attr: "strength" },

    { name: "navalny", attr: "strength" },

    { name: "knuckles", attr: "agility" },

    { name: "never", attr: "agility" },

    { name: "nix_streamer", attr: "strength" },

    { name: "nolik", attr: "universal" },

    { name: "ns", attr: "intelligence" },

    { name: "overlord", attr: "strength" },

    { name: "overlord_anime", attr: "intelligence" },

    { name: "pocik", attr: "agility" },

    { name: "ponasenkov", attr: "intelligence" },

    { name: "papich", attr: "strength" },

    { name: "pistoletov", attr: "universal" },

    { name: "custom_oracle", attr: "intelligence" },

    { name: "poroshenko", attr: "strength" },

    { name: "puchkov", attr: "universal" },

    { name: "pucci", attr: "universal" },

    { name: "ram", attr: "intelligence" },

    { name: "red21", attr: "strength" },

    { name: "ranger", attr: "agility" },

    { name: "rem", attr: "agility" },

    { name: "ricardo", attr: "intelligence" },

    { name: "rin", attr: "agility" },

    { name: "robbie", attr: "agility" },

    { name: "ruby", attr: "agility" },

    { name: "sasake", attr: "agility" },

    { name: "serega_pirat", attr: "agility" },

    { name: "silver", attr: "agility" },

    { name: "slidan", attr: "intelligence" },

    { name: "sobolev", attr: "agility" },

    { name: "old_god", attr: "agility" },

    { name: "stray", attr: "universal" },

    { name: "tailer", attr: "universal" },

    { name: "tereshin", attr: "strength" },

    { name: "train_thomas", attr: "intelligence" },

    { name: "travoman", attr: "universal" },

    { name: "face", attr: "strength" },

    { name: "freddy", attr: "intelligence" },

    { name: "haku", attr: "agility" },

    { name: "hisoka", attr: "universal" },

    { name: "hovan", attr: "strength" },

    { name: "horo", attr: "agility" },

    { name: "gypsy", attr: "intelligence" },

    { name: "thomas_bebra", attr: "agility" },

    { name: "edwardbill", attr: "strength" },

    { name: "jull", attr: "intelligence" },

    { name: "yuno", attr: "agility" },

    { name: "yakubovich", attr: "intelligence" }

];



var currentAttrFilter = 'all';

var currentHero = "";

var hasPicked = false;



var HERO_NAME_MAP = {

    "venom":          "npc_dota_hero_venom",

    "migi":           "npc_dota_hero_migi",

    "pyramide":       "npc_dota_hero_pyramide",

    "saitama":        "npc_dota_hero_saitama",

    "akashi":         "npc_dota_hero_akashi",

    "accursed_demon": "npc_dota_hero_accursed_demon",

    "sword_master":   "npc_dota_hero_sword_master",

    "Akame":          "npc_dota_hero_Akame",

    "abyss_sword":    "npc_dota_hero_abyss_sword",

    "frisk":          "npc_dota_hero_frisk",

    "polnaref":       "npc_dota_hero_polnaref",

    "merlin":         "npc_dota_hero_merlin",

    "megumin":        "npc_dota_hero_megumin",

    "felix":          "npc_dota_hero_felix",

    "pump":           "npc_dota_hero_pump",

    "kelthuzad":      "npc_dota_hero_kelthuzad",

    "custom_oracle":  "npc_dota_hero_custom_oracle",

    "kise":           "npc_dota_hero_kise",

    "aomine":         "npc_dota_hero_aomine",

    "murasakibara":   "npc_dota_hero_murasakibara",

    "midorima":       "npc_dota_hero_midorima",

};



(function() {

    $.Schedule(0.2, function() {

        ApplyCustomHeroCardColors();
        OnAttrFilter('strength');

        OnHeroSelected('venom');

    });



    // Сервер разрешил героя в обход herolist.txt и командует клиенту пикнуть

    GameEvents.Subscribe("execute_native_hero_pick", OnExecuteNativePick);

    // Успешный пик — закрываем лавочку

    GameEvents.Subscribe("custom_hero_pick_success", OnHeroPickSuccess);

})();




var CUSTOM_GREEN_HEROES = {
    "migi": true,
    "pyramide": true,
    "saitama": true,
    "venom": true,
    "accursed_demon": true,
    "abyss_sword": true,
    "Akame": true,
    "akashi": true,
    "frisk": true,
    "polnaref": true,
    "sword_master": true,
    "aomine": true,
    "murasakibara": true,
    "midorima": true,
    "felix": true,
    "kelthuzad": true,
    "megumin": true,
    "merlin": true,
    "pump": true,
    "pucci": true,
    "face": true,
    "grem": true,
    "ayano": true,
    "azazin": true,
    "mina": true,
    "red21": true,
    "bigrussianboss": true,
    "poroshenko": true,
    "durov": true,
    "guts": true,
    "overlord": true,
    "overlord_anime": true
};

var CUSTOM_YELLOW_HEROES = {
    "kirito": true,
    "ram": true,
    "rat": true,
    "stone_dwayne": true,
    "morgenshtern": true,
    "navalny": true
};

function ApplyCustomHeroCardColors() {
    var grids = [$("#HeroesGrid"), $("#DisabledHeroesGrid")];
    for (var g = 0; g < grids.length; g++) {
        var grid = grids[g];
        if (!grid) continue;
        var heroes = grid.Children();
        for (var i = 0; i < heroes.length; i++) {
            var card = heroes[i];
            var onact = card.GetAttributeString("onactivate", "");
            for (var heroName in CUSTOM_GREEN_HEROES) {
                if (onact.indexOf("'" + heroName + "'") !== -1 || onact.indexOf('"' + heroName + '"') !== -1) {
                    card.AddClass("CustomGreen");
                    break;
                }
            }
            for (var heroName in CUSTOM_YELLOW_HEROES) {
                if (onact.indexOf("'" + heroName + "'") !== -1 || onact.indexOf('"' + heroName + '"') !== -1) {
                    card.RemoveClass("CustomGreen"); card.AddClass("CustomYellow");
                    break;
                }
            }
        }
    }
}
var isCurrentHeroDisabled = false;



function OnAttrFilter(attr) {

    currentAttrFilter = attr;

    // Фильтруем обе сетки: основную и неработающих героев

    var grids = [$("#HeroesGrid"), $("#DisabledHeroesGrid")];

    

    for (var g = 0; g < grids.length; g++) {

        var grid = grids[g];

        if (!grid) continue;

        

        var heroes = grid.Children();

        for (var i = 0; i < heroes.length; i++) {

            var heroCard = heroes[i];

            if (attr === "all" || heroCard.BHasClass(attr)) {

                heroCard.RemoveClass("FilteredOut"); 

            } else {

                heroCard.AddClass("FilteredOut"); 

            }

        }

    }



    var attrButtons = $("#AttributeButtons").Children();

    var btnClass = attr.charAt(0).toUpperCase() + attr.slice(1);

    for (var j = 0; j < attrButtons.length; j++) {

        attrButtons[j].SetHasClass("Active", attrButtons[j].BHasClass(btnClass));

    }

}



function OnHeroSelected(heroShortName) {

    if (hasPicked) return;

    currentHero = heroShortName;



    // Проверяем, находится ли герой в списке неработающих

    isCurrentHeroDisabled = false;

    var disabledGrid = $("#DisabledHeroesGrid");

    if (disabledGrid) {

        var disabledHeroes = disabledGrid.Children();

        for (var d = 0; d < disabledHeroes.length; d++) {

            // Если карточка в нижней сетке была нажата или совпадает

            if (disabledHeroes[d].BHasHoverStyle()) {

                isCurrentHeroDisabled = true;

                break;

            }

        }

    }



    // Меняем текст/доступность кнопки пика, если герой не работает

    var pickBtn = $("#PickHeroButton");

    if (pickBtn) {

        var label = pickBtn.GetChild(0);

        if (isCurrentHeroDisabled) {

            pickBtn.style.saturation = "0.0";

            if (label) label.text = "ГЕРОЙ НЕ РАБОТАЕТ";

        } else {

            pickBtn.style.saturation = "1.0";

            if (label) label.text = "ВЫБРАТЬ ГЕРОЯ";

        }

    }



    var rightZone = $("#RightZone");

    if (rightZone) {

        var children = rightZone.Children();

        for (var i = 0; i < children.length; i++) {

            var panel = children[i];

            if (panel.BHasClass("AbilityGroup")) {

                panel.SetHasClass("Visible", panel.id === "Abilities_" + heroShortName);

            }

            if (panel.BHasClass("AspectGroup")) {

                panel.SetHasClass("Visible", panel.id === "Aspects_" + heroShortName);

            }

        }

    }



    var previewPanel = $("#HeroPreview");

    if (previewPanel) {

        var fullHeroName = HERO_NAME_MAP[heroShortName] || ("npc_dota_hero_" + heroShortName);

        previewPanel.SetUnit(fullHeroName, "default", true);

    }



    Game.EmitSound("UI.ButtonClickMinor");

}



function RandomPick() {
    if (hasPicked) return;

    var pool = [];
    if (currentAttrFilter && currentAttrFilter !== 'all') {
        for (var i = 0; i < ALL_PICKABLE_HEROES.length; i++) {
            var hName = ALL_PICKABLE_HEROES[i].name;
            if (ALL_PICKABLE_HEROES[i].attr === currentAttrFilter && !CUSTOM_GREEN_HEROES[hName] && !CUSTOM_YELLOW_HEROES[hName]) {
                pool.push(hName);
            }
        }
    }

    if (pool.length === 0) {
        for (var j = 0; j < ALL_PICKABLE_HEROES.length; j++) {
            var hNameAll = ALL_PICKABLE_HEROES[j].name;
            if (!CUSTOM_GREEN_HEROES[hNameAll] && !CUSTOM_YELLOW_HEROES[hNameAll]) {
                pool.push(hNameAll);
            }
        }
    }

    if (pool.length === 0) return;

    var randomIndex = Math.floor(Math.random() * pool.length);
    var chosenHero = pool[randomIndex];

    Game.EmitSound("UI.ButtonClick");
    OnHeroSelected(chosenHero);
    ConfirmPick();
}



function ConfirmPick() {

    // Блокируем выбор, если герой в списке неработающих

    if (hasPicked || !currentHero || currentHero === "" || isCurrentHeroDisabled) {

        Game.EmitSound("General.CastFail_InvalidTarget_Hero");

        return;

    }



    Game.EmitSound("UI.ButtonClick");



    GameEvents.SendCustomGameEventToServer("player_selected_hero_custom", {

        hero_name: currentHero

    });

}



function OnExecuteNativePick(data) {

    if (data && data.full_hero_name) {

        // Теперь, когда сервер выдал нам персональный доступ к герою, заставляем Доту пикнуть его штатно!

        Game.ServerCmd("dota_select_hero " + data.full_hero_name);

    }

}



function OnHeroPickSuccess(data) {

    hasPicked = true;

    HidePickButton();

    

    $.GetContextPanel().RemoveClass("MenuVisible");

    var openMenuBtn = $("#CustomPickButton");

    if (openMenuBtn) {

        openMenuBtn.style.visibility = "collapse";

    }

}



function HidePickButton() {

    var container = $("#PickActionsContainer");

    if (container) {

        container.style.visibility = "collapse";

    }

    var pickBtn = $("#PickHeroButton");

    if (pickBtn) {

        pickBtn.style.visibility = "collapse";

    }

    var randBtn = $("#RandomHeroButton");

    if (randBtn) {

        randBtn.style.visibility = "collapse";

    }

}



function ToggleMenu() {

    if (hasPicked) return;

    $.GetContextPanel().ToggleClass("MenuVisible");

    Game.EmitSound("UI.ButtonClick");

}