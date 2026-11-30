LinkLuaModifier("modifier_aomine_sound_controller", "heroes/aomine/modifier_aomine_sound_controller.lua", LUA_MODIFIER_MOTION_NONE)
modifier_aomine_sound_controller = class({})

-- Делаем модификатор скрытым
function modifier_aomine_sound_controller:IsHidden() return true end
function modifier_aomine_sound_controller:IsPurgable() return false end
function modifier_aomine_sound_controller:RemoveOnDeath() return false end

function modifier_aomine_sound_controller:OnCreated()
    if not IsServer() then return end
    -- Подписываемся на события
    ListenToGameEvent("entity_killed", Dynamic_Wrap(self, 'OnEntityKilled'), self)
    ListenToGameEvent("npc_spawned", Dynamic_Wrap(self, 'OnNPCSpawned'), self)
end

-- Проверка на смерть и убийство
function modifier_aomine_sound_controller:OnEntityKilled(event)
    local attacker = EntIndexToHScript(event.entindex_attacker or -1)
    local killed_unit = EntIndexToHScript(event.entindex_killed or -1)
    local parent = self:GetParent()

    -- Если Аомине убил вражеского героя
    if attacker == parent and killed_unit:IsRealHero() and killed_unit:GetTeam() ~= parent:GetTeam() then
        parent:EmitSound("aomine_kill") -- Название звука из вашим soundevents
    end

    -- Если сам Аомине умер
    if killed_unit == parent then
        parent:EmitSound("Hero_Aomine.Death")
    end
end

-- Проверка на появление (респаун)
function modifier_aomine_sound_controller:OnNPCSpawned(event)
    local spawned_unit = EntIndexToHScript(event.entindex or -1)
    local parent = self:GetParent()

    if spawned_unit == parent and not parent:IsIllusion() then
        -- Проверка, что это не первый спаун (по желанию)
        if parent:GetTimeUntilRespawn() <= 0 then
            parent:EmitSound("aomine_spawn")
        end
    end
end

-- Проверка на поражение (через состояние игры)
function modifier_aomine_sound_controller:OnIntervalThink()
    if not IsServer() then return end
    
    local parent = self:GetParent()
    local team = parent:GetTeamNumber()
    local winner = GameRules:GetGameWinner()

    if winner ~= 0 and winner ~= team then
        parent:EmitSound("aomine_defeat")
        self:StartIntervalThink(-1) -- Останавливаем проверку
    end
end