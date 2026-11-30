-- blessings_manager.lua
-- Core Manager for Custom Hero Clash Innates & Blessings System in Regular Dota 2

BlessingsManager = BlessingsManager or {
    players = {},
    t1_triggered = false,
    t2_triggered = false,
}

pcall(function() require("modules/blessings/blessings_config") end)
pcall(function() require("scripts/vscripts/modules/blessings/blessings_config") end)

function BlessingsManager:Init()
    print("[BlessingsManager] Initializing Custom Hero Clash Blessings System...")

    -- Публикуем полный каталог всех 47 благословений в CustomNetTables
    local catalog = {}
    for i, b in ipairs(BlessingsConfig.LIST) do
        catalog[tostring(i)] = b
    end
    CustomNetTables:SetTableValue("blessings", "catalog", catalog)

    -- Слушатели событий из Panorama
    CustomGameEventManager:RegisterListener("blessing_choose", function(_, keys)
        self:OnPlayerChooseBlessing(keys)
    end)

    CustomGameEventManager:RegisterListener("blessing_upgrade", function(_, keys)
        self:OnPlayerUpgradeBlessing(keys)
    end)

end

function BlessingsManager:Think()
    -- Меню благословений НЕ должно появляться при заходе в игру / стадии пика / до 20-й минуты
    if GameRules:State_Get() < DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
        return
    end

    local dota_time = GameRules:GetDOTATime(false, false)
    if dota_time < BlessingsConfig.SECONDS_TIER_1 then
        return
    end

    -- 20-я минута (1200 сек) - Выдача благословений (Tier 1)
    if dota_time >= BlessingsConfig.SECONDS_TIER_1 and not self.t1_triggered then
        self.t1_triggered = true
        GameRules:SendCustomMessage("<font color='#ffd700'><b>[БЛАГОСЛОВЕНИЕ]</b></font> Наступила 10-я минута игры! Открылся выбор первого благословения! Нажмите на кнопку рядом с инвентарем.", 0, 0)
        EmitGlobalSound("General.BlessingReceived")

        for pID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
            if PlayerResource:IsValidPlayerID(pID) and PlayerResource:GetConnectionState(pID) == DOTA_CONNECTION_STATE_CONNECTED then
                local pData = self.players[pID]
                if not pData or not pData.id or pData.tier == 0 then
                    self:TriggerTier1Selection(pID)
                end
            end
        end
    end

    -- 40-я минута (2400 сек) - Улучшение благословения (Tier 2)
    if dota_time >= BlessingsConfig.SECONDS_TIER_2 and not self.t2_triggered then
        self.t2_triggered = true
        GameRules:SendCustomMessage("<font color='#ffd700'><b>[БЛАГОСЛОВЕНИЕ]</b></font> Наступила 20-я минута игры! Открылось улучшение вашего благословения! Нажмите на кнопку рядом с инвентарем.", 0, 0)
        EmitGlobalSound("General.BlessingReceived")

        for pID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
            if PlayerResource:IsValidPlayerID(pID) and PlayerResource:GetConnectionState(pID) == DOTA_CONNECTION_STATE_CONNECTED then
                local pData = self.players[pID]
                if pData and pData.id and pData.tier < 2 then
                    self:TriggerTier2Upgrade(pID)
                end
            end
        end
    end
end

-- Генерация 4 случайных благословений для выбора
function BlessingsManager:GenerateRandomBlessings(count)
    count = count or 4
    local pool = {}
    if BlessingsConfig and BlessingsConfig.LIST then
        for _, b in ipairs(BlessingsConfig.LIST) do
            table.insert(pool, b.id)
        end
    end

    local result = {}
    for i = 1, count do
        if #pool == 0 then break end
        local idx = RandomInt(1, #pool)
        table.insert(result, pool[idx])
        table.remove(pool, idx)
    end
    return result
end

-- Триггер выбора Тир 1 (20 мин)
function BlessingsManager:TriggerTier1Selection(playerID)
    local player = PlayerResource:GetPlayer(playerID)
    if not player then return end

    local options = self:GenerateRandomBlessings(4)
    if not self.players[playerID] then
        self.players[playerID] = {
            id = nil,
            tier = 0,
            options = options
        }
    else
        self.players[playerID].options = options
    end

    self:SyncPlayerState(playerID)

    CustomGameEventManager:Send_ServerToPlayer(player, "blessing_open_selection", {
        tier = 1,
        blessing_id = "",
        opt1 = options[1] or "",
        opt2 = options[2] or "",
        opt3 = options[3] or "",
        opt4 = options[4] or "",
        options = options
    })
end

-- Триггер улучшения Тир 2 (40 мин)
function BlessingsManager:TriggerTier2Upgrade(playerID)
    local player = PlayerResource:GetPlayer(playerID)
    if not player then return end

    local pData = self.players[playerID]
    if not pData or not pData.id then
        self:TriggerTier1Selection(playerID)
        return
    end

    CustomGameEventManager:Send_ServerToPlayer(player, "blessing_open_selection", {
        tier = 2,
        blessing_id = pData.id
    })
end

-- Вспомогательная функция полной очистки способности благословения с героя
function BlessingsManager:ClearHeroBlessing(hero, blessing_id)
    if not hero or hero:IsNull() or not blessing_id then return end

    local old_ability = hero:FindAbilityByName(blessing_id)
    if old_ability then
        if old_ability.GetIntrinsicModifierName then
            local mod_name = old_ability:GetIntrinsicModifierName()
            if mod_name and hero:HasModifier(mod_name) then
                hero:RemoveModifierByName(mod_name)
            end
        end
        hero:RemoveAbility(blessing_id)
    end

    -- Удаляем возможные остаточные модификаторы
    local mod1 = "modifier_" .. blessing_id
    if hero:HasModifier(mod1) then hero:RemoveModifierByName(mod1) end
    local short_id = blessing_id:gsub("^innate_", "")
    local mod2 = "modifier_innate_" .. short_id
    if hero:HasModifier(mod2) then hero:RemoveModifierByName(mod2) end
    local mod3 = "modifier_" .. short_id
    if hero:HasModifier(mod3) then hero:RemoveModifierByName(mod3) end
end

-- Обработка выбора/смены благословения игроком
function BlessingsManager:OnPlayerChooseBlessing(keys)
    local playerID = keys.PlayerID
    local blessing_id = keys.blessing_id
    if not playerID or not blessing_id then return end

    local blessing = BlessingsConfig.MAP[blessing_id]
    if not blessing then return end

    local hero = PlayerResource:GetSelectedHeroEntity(playerID)
    if not hero or hero:IsNull() then return end

    local oldData = self.players[playerID]
    -- СТРОГО: на 40-й минуте (или если уже выбран Тир 1) сменить благословение на другое нельзя!
    if oldData and oldData.id and oldData.tier and oldData.tier >= 1 then
        local matchTime = GameRules:GetDOTATime(false, false)
        if matchTime >= BlessingsConfig.SECONDS_TIER_2 or oldData.tier >= 2 then
            print("[Blessings] Player " .. tostring(playerID) .. " attempted to change blessing at 40+ min, which is strictly forbidden!")
            return
        end
        self:ClearHeroBlessing(hero, oldData.id)
    end

    -- Запрещаем выбор нерабочих благословений
    if not BlessingsConfig.MAP or not BlessingsConfig.MAP[blessing_id] then
        print("[Blessings] Attempted to choose non-working blessing: " .. tostring(blessing_id))
        return
    end

    -- Добавляем выбранную способность (скрытую, чтобы не отображалась как скилл в панели)
    local ability = hero:FindAbilityByName(blessing_id)
    if not ability then
        ability = hero:AddAbility(blessing_id)
    end
    if ability then
        ability:SetLevel(1)
        ability:SetHidden(true)
        if _G._HasInnateUpgrade then
            ability.HasInnateUpgrade = _G._HasInnateUpgrade
            ability.AddInnateUpgrade = _G._AddInnateUpgrade
            ability.HasUpgrade = _G._HasInnateUpgrade
        end
        local class_tbl = _G[blessing_id] or _G["innate_" .. blessing_id] or _G[blessing_id:gsub("^innate_", "")]
        if class_tbl and _G._HasInnateUpgrade then
            class_tbl.HasInnateUpgrade = class_tbl.HasInnateUpgrade or _G._HasInnateUpgrade
            class_tbl.AddInnateUpgrade = class_tbl.AddInnateUpgrade or _G._AddInnateUpgrade
            class_tbl.HasUpgrade = class_tbl.HasUpgrade or _G._HasInnateUpgrade
        end
        ability._innate_upgrades = {}
    end

    self.players[playerID] = {
        id = blessing_id,
        tier = 1,
        options = nil,
        upgrade_id = nil
    }
    self:SyncPlayerState(playerID)

    local playerName = PlayerResource:GetPlayerName(playerID)
    local text = "<font color='#70C0FF'>" .. playerName .. "</font> получил благословение: <font color='#FFD700'>" .. blessing.name .. "</font>!"
    GameRules:SendCustomMessage(text, 0, 0)
    EmitSoundOnClient("Item.MoonShard.Consume", PlayerResource:GetPlayer(playerID))

    local player = PlayerResource:GetPlayer(playerID)
    if player then
        CustomGameEventManager:Send_ServerToPlayer(player, "blessing_close_selection", {})
    end
end

-- Обработка улучшения благословения (Тир 2)
function BlessingsManager:OnPlayerUpgradeBlessing(keys)
    local playerID = keys.PlayerID
    local upgrade_id = keys.upgrade_id
    if not playerID then return end

    local pData = self.players[playerID]
    if not pData or not pData.id then return end

    local blessing = BlessingsConfig.MAP[pData.id]
    if not blessing then return end

    local hero = PlayerResource:GetSelectedHeroEntity(playerID)
    if not hero or hero:IsNull() then return end

    local ability = hero:FindAbilityByName(pData.id)
    if not ability then
        ability = hero:AddAbility(pData.id)
        if ability then
            ability:SetLevel(1)
            ability:SetHidden(true)
        end
    else
        ability:SetHidden(true)
    end

    -- Очищаем предыдущие улучшения и применяем выбранное
    local upgrade_name = "Улучшение"
    if ability then
        if _G._HasInnateUpgrade then
            ability.HasInnateUpgrade = _G._HasInnateUpgrade
            ability.AddInnateUpgrade = _G._AddInnateUpgrade
            ability.HasUpgrade = _G._HasInnateUpgrade
        end
        local class_tbl = _G[pData.id] or _G["innate_" .. pData.id] or _G[pData.id:gsub("^innate_", "")]
        if class_tbl and _G._HasInnateUpgrade then
            class_tbl.HasInnateUpgrade = class_tbl.HasInnateUpgrade or _G._HasInnateUpgrade
            class_tbl.AddInnateUpgrade = class_tbl.AddInnateUpgrade or _G._AddInnateUpgrade
            class_tbl.HasUpgrade = class_tbl.HasUpgrade or _G._HasInnateUpgrade
        end
        ability._innate_upgrades = {}
    end

    if upgrade_id and upgrade_id ~= "" and ability then
        if ability.AddInnateUpgrade then
            ability:AddInnateUpgrade(upgrade_id)
        else
            ability._innate_upgrades[upgrade_id] = true
        end
        if blessing.upgrades then
            for idx, u in ipairs(blessing.upgrades) do
                if u.id == upgrade_id then
                    upgrade_name = u.name
                    ability._chosen_upgrade_index = idx
                    break
                end
            end
        end
    elseif ability and blessing.upgrades and #blessing.upgrades > 0 then
        local default_up = blessing.upgrades[1]
        if ability.AddInnateUpgrade then
            ability:AddInnateUpgrade(default_up.id)
        else
            ability._innate_upgrades[default_up.id] = true
        end
        upgrade_name = default_up.name
        upgrade_id = default_up.id
        ability._chosen_upgrade_index = 1
    end

    -- Также регистрируем псевдонимы (aliases) для совместимости со старыми скриптами
    if ability and upgrade_id and _G.INNATE_UPGRADE_ALIASES then
        local alias = _G.INNATE_UPGRADE_ALIASES[upgrade_id]
        if alias and ability.AddInnateUpgrade then
            ability:AddInnateUpgrade(alias)
        end
        local r_alias = _G.REVERSE_INNATE_UPGRADE_ALIASES and _G.REVERSE_INNATE_UPGRADE_ALIASES[upgrade_id]
        if r_alias and ability.AddInnateUpgrade then
            ability:AddInnateUpgrade(r_alias)
        end
    end

    -- Обновляем ВСЕ связанные модификаторы этой способности на герое
    if hero and not hero:IsNull() and ability then
        local short_id = pData.id:gsub("^innate_", "")
        local mods = hero:FindAllModifiers()
        for _, mod in ipairs(mods) do
            if not mod:IsNull() then
                local m_ab = mod.GetAbility and mod:GetAbility()
                local m_name = (mod.GetName and mod:GetName()) or ""
                if m_ab == ability or (m_ab and m_ab:GetAbilityName() == pData.id) or m_name:find(short_id) then
                    if mod.ForceRefresh then
                        pcall(function() mod:ForceRefresh() end)
                    elseif mod.OnRefresh then
                        pcall(function() mod:OnRefresh({}) end)
                    end
                end
            end
        end
    end

    self.players[playerID].tier = 2
    self.players[playerID].upgrade_id = upgrade_id or ""
    self:SyncPlayerState(playerID)

    local playerName = PlayerResource:GetPlayerName(playerID)
    local text = "<font color='#70C0FF'>" .. playerName .. "</font> улучшил <font color='#FFD700'>" .. blessing.name .. "</font> (улучшение: <font color='#00FF88'>" .. upgrade_name .. "</font>)!"
    GameRules:SendCustomMessage(text, 0, 0)
    EmitSoundOnClient("Hero_Dawnbreaker.Solar_Guardian.Cast", PlayerResource:GetPlayer(playerID))

    local player = PlayerResource:GetPlayer(playerID)
    if player then
        CustomGameEventManager:Send_ServerToPlayer(player, "blessing_close_selection", {})
    end
end

-- Синхронизация состояния игрока в CustomNetTables
function BlessingsManager:SyncPlayerState(playerID)
    local pData = self.players[playerID] or { id = "", tier = 0 }
    local optionsNet = {}
    if pData.options then
        for i, opt in ipairs(pData.options) do
            optionsNet[tostring(i)] = opt
        end
    end

    CustomNetTables:SetTableValue("blessings", "player_" .. tostring(playerID), {
        id = pData.id or "",
        tier = pData.tier or 0,
        upgrade_id = pData.upgrade_id or "",
        options = optionsNet
    })
end

return BlessingsManager
