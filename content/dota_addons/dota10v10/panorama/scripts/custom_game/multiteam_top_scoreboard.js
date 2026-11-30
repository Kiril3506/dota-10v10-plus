"use strict";

function UpdateTopBar() {
    // Получаем список всех игроков
    var allPlayerIDs = Game.GetAllPlayerIDs();

    for (var playerID of allPlayerIDs) {
        // Ищем панель игрока
        var playerPanel = $("#Player_" + playerID);
        if (playerPanel) {
            var heroEntityIndex = Players.GetPlayerHeroEntityIndex(playerID);
            
            // Обновляем таймер смерти
            if (!Entities.IsAlive(heroEntityIndex)) {
                playerPanel.AddClass("is_dead");
                var respawnTime = Math.ceil(Players.GetRespawnSeconds(playerID));
                playerPanel.FindChildInLayoutFile("RespawnTimer").text = respawnTime;
            } else {
                playerPanel.RemoveClass("is_dead");
            }

            // Обновляем ХП
            var health = Entities.GetHealthPercent(heroEntityIndex);
            playerPanel.FindChildInLayoutFile("HealthBar").value = health / 100;
        }
    }

    $.Schedule(0.1, UpdateTopBar);
}

// Инициализация при загрузке
(function() {
    UpdateTopBar();
})();