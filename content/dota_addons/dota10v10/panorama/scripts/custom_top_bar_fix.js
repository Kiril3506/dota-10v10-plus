// Функция для обновления иконки конкретного героя
function FixHeroIcons() {
    // Получаем корневой элемент всего HUD Доты
    var hudElements = $.GetContextPanel().GetROOT().FindChildInLayoutFile("HUDElements");
    if (!hudElements) return;

    // Находим стандартный верхний бар (Top Bar)
    var topBar = hudElements.FindChildInLayoutFile("topbar");
    if (!topBar) return;

    // Ищем контейнеры команд (Radiant и Dire)
    var radiantContainer = topBar.FindChildInLayoutFile("TopBarRadiantTeam");
    var direContainer = topBar.FindChildInLayoutFile("TopBarDireTeam");

    // Функция обхода игроков внутри контейнера команды
    var processTeamContainer = function(container) {
        if (!container) return;
        
        // Перебираем все дочерние панели (слоты игроков)
        var playerCount = container.GetChildCount();
        for (var i = 0; i < playerCount; i++) {
            var playerPanel = container.GetChild(i); // Это dota_hud_top_bar_player
            if (playerPanel) {
                // Ищем внутри слота игрока панель HeroImage, которую ты видел в дебаггере
                var heroImage = playerPanel.FindChildInLayoutFile("HeroImage");
                
                if (heroImage) {
                    // Получаем ID игрока, привязанного к этой панели
                    var playerID = playerPanel.GetAttributeInt("player_id", -1);
                    if (playerID !== -1) {
                        // Узнаем имя героя этого игрока
                        var heroName = Players.GetPlayerSelectedHeroName(playerID);
                        
                        // Если это наш кастомный демон и src еще не установлен или сброшен
                        if (heroName === "npc_dota_hero_accursed_demon") {
                            // Принудительно устанавливаем путь к картинке
                            heroImage.SetImage("file://{images}/heroes/npc_dota_hero_accursed_demon_png");
                        }
                    }
                }
            }
        }
    };

    // Запускаем проверку для обеих команд
    processTeamContainer(radiantContainer);
    processTeamContainer(direContainer);
}

// Зацикливаем функцию, чтобы она обновляла иконки при старте игры и респавне
function ScheduleFix() {
    FixHeroIcons();
    $.Schedule(1.0, ScheduleFix); // Проверка каждую секунду
}

// Запуск скрипта
(function() {
    ScheduleFix();
})();