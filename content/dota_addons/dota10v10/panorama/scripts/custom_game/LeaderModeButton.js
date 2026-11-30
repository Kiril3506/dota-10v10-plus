function OnLeaderToggleChanged() {
    var toggle = $('#LeaderModeToggle');
    var isChecked = toggle.checked;
    
    // Обновляем текст статуса
    var statusLabel = $('#LeaderStatusLabel');
    statusLabel.text = isChecked ? 'Вкл' : 'Бань!';
    
    // Отправляем событие в Lua
    GameEvents.SendCustomGameEventToServer("leader_mode_toggled", {
        enabled: isChecked
    });
    
    // (Опционально) сохраняем в локальное хранилище игрока
    $.GetContextPanel().SetPersistentBool("leader_mode_pref", isChecked);
}