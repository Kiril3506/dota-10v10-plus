ability_point_select = class({})

function ability_point_select:Spawn()
    if not IsServer() then return end
    self:SetLevel(1)
end

function ability_point_select:OnSpellStart()
    if not IsServer() then return end

    -- Проверяем, существует ли глобальная таблица. Если нет — создаем.
    if _G.allow_building == nil then
        _G.allow_building = {}
    end

    local team = self:GetCaster():GetTeamNumber()
    
    -- Теперь индекс не будет nil
    _G.allow_building[team] = true
    
    print("Building allowed for team: " .. team)
end