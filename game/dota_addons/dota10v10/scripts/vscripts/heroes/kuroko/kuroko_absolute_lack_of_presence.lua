LinkLuaModifier("modifier_kuroko_absolute_lack_of_presence", "heroes/kuroko/kuroko_absolute_lack_of_presence.lua", LUA_MODIFIER_MOTION_NONE)

kuroko_absolute_lack_of_presence = class({})

function kuroko_absolute_lack_of_presence:GetIntrinsicModifierName()
    return "modifier_kuroko_absolute_lack_of_presence"
end

---------------------------------------------------------------------------------------------------

modifier_kuroko_absolute_lack_of_presence = class({})

function modifier_kuroko_absolute_lack_of_presence:IsHidden() return false end
function modifier_kuroko_absolute_lack_of_presence:IsPurgable() return false end
function modifier_kuroko_absolute_lack_of_presence:RemoveOnDeath() return false end
function modifier_kuroko_absolute_lack_of_presence:IsDebuff() return false end
function modifier_kuroko_absolute_lack_of_presence:GetTexture()
    return "kuroko/absolute_lack_of_presence"
end

function modifier_kuroko_absolute_lack_of_presence:OnCreated()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()

    self.last_seen_time = GameRules:GetGameTime()
    self.decay_elapsed = 0
    self.proximity_notice_elapsed = 0

    self.no_draw_applied = false
    self.global_visible_from_cast = false

    -- Персональное раскрытие
    self.attack_reveal_targets = {}   -- [entindex] = true
    self.touch_reveal_targets = {}    -- [entindex] = true
    self.personal_particles = {}      -- [playerID] = particle

    -- Визуалы стадий
    self.proxy_particles = {}         -- [playerID] = { particle = id, kind = string }

    -- Тестовые частицы.
    -- Потом можешь заменить на свои custom vpcf.
    self.particle_ally_silhouette = "particles/items_fx/dust_of_appearance.vpcf"
    self.particle_enemy_blur = "particles/units/heroes/hero_phantom_assassin/phantom_assassin_blur.vpcf"
    self.particle_local_reveal = "particles/items_fx/dust_of_appearance.vpcf"
    self.particle_personal_reveal = "particles/items_fx/dust_of_appearance.vpcf"

    if not IsServer() then return end

    self:SetStackCount(0)
    self:UpdatePresenceState()
    self:StartIntervalThink(self:GetSpecialValue("think_interval"))
end

function modifier_kuroko_absolute_lack_of_presence:OnDestroy()
    if not IsServer() then return end

    self:ClearAllProxyParticles()
    self:ClearAllPersonalParticles()

    if self.no_draw_applied and self.parent and not self.parent:IsNull() then
        self.parent:RemoveNoDraw()
        self.no_draw_applied = false
    end
end

function modifier_kuroko_absolute_lack_of_presence:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_EVENT_ON_ABILITY_EXECUTED,
    }
end

function modifier_kuroko_absolute_lack_of_presence:CheckState()
    local state = {}

    if self:IsGloballyVisibleNow() then
        return state
    end

    state[MODIFIER_STATE_INVISIBLE] = true
    state[MODIFIER_STATE_TRUESIGHT_IMMUNE] = true
    state[MODIFIER_STATE_NOT_ON_MINIMAP] = true
    state[MODIFIER_STATE_NO_HEALTH_BAR] = true

    -- До 500 зарядов нельзя взять в цель
    if self:GetStage() <= 2 then
        state[MODIFIER_STATE_UNTARGETABLE] = true
    end

    return state
end

---------------------------------------------------------------------------------------------------
-- СОБЫТИЯ

function modifier_kuroko_absolute_lack_of_presence:OnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self.parent then return end
    if not params.target or params.target:IsNull() then return end
    if params.target:GetTeamNumber() == self.parent:GetTeamNumber() then return end
    if not params.target:IsHero() then return end

    self:AddNotice(self:GetSpecialValue("attack_notice"))

    local idx = params.target:entindex()
    self.attack_reveal_targets[idx] = true
    self:ShowToSpecificEnemy(params.target)
end

function modifier_kuroko_absolute_lack_of_presence:OnAbilityExecuted(params)
    if not IsServer() then return end
    if params.unit ~= self.parent then return end
    if not params.ability then return end
    if params.ability == self.ability then return end

    if self:HasEnemyHeroInRadius(self:GetSpecialValue("cast_enemy_radius")) then
        self:AddNotice(self:GetSpecialValue("spell_notice"))
        self.global_visible_from_cast = true
        self:UpdatePresenceState()
    end
end

---------------------------------------------------------------------------------------------------
-- THINK

function modifier_kuroko_absolute_lack_of_presence:OnIntervalThink()
    if not IsServer() then return end
    if not self.parent:IsAlive() then return end

    local interval = self:GetSpecialValue("think_interval")
    local game_time = GameRules:GetGameTime()

    -- Накопление заметности рядом с врагом
    local enemies600 = self:GetEnemyHeroesInRadius(self:GetSpecialValue("proximity_radius"))
    if #enemies600 > 0 then
        self.proximity_notice_elapsed = self.proximity_notice_elapsed + interval
        if self.proximity_notice_elapsed >= 1.0 then
            self.proximity_notice_elapsed = 0
            self:AddNotice(self:GetSpecialValue("proximity_notice_per_second"))
        end
    else
        self.proximity_notice_elapsed = 0
    end

    -- Персональное раскрытие на 150
    self:UpdateTouchReveal()

    -- Персональное раскрытие после удара до 400
    self:UpdateAttackReveal()

    -- Глобальное раскрытие после каста, пока рядом есть враг
    if self.global_visible_from_cast then
        if not self:HasEnemyHeroInRadius(self:GetSpecialValue("cast_enemy_radius")) then
            self.global_visible_from_cast = false
        end
    end

    -- Спад стаков
    if self:IsSeenByEnemyForDecay() then
        self.last_seen_time = game_time
        self.decay_elapsed = 0
    else
        if game_time - self.last_seen_time >= self:GetSpecialValue("decay_delay") then
            self.decay_elapsed = self.decay_elapsed + interval
            if self.decay_elapsed >= self:GetSpecialValue("decay_interval") then
                self.decay_elapsed = 0
                self:AddNotice(-self:GetSpecialValue("decay_amount"), true)
            end
        end
    end

    self:UpdatePresenceState()
    self:UpdateAllParticlePositions()
end

---------------------------------------------------------------------------------------------------
-- СТАКИ / СТАДИИ

function modifier_kuroko_absolute_lack_of_presence:AddNotice(amount, is_decay)
    if not IsServer() then return end

    local new_value = math.max(0, self:GetStackCount() + amount)
    self:SetStackCount(new_value)

    if not is_decay then
        self.last_seen_time = GameRules:GetGameTime()
        self.decay_elapsed = 0
    end
end

function modifier_kuroko_absolute_lack_of_presence:GetStage()
    local stacks = self:GetStackCount()

    local t1 = self:GetSpecialValue("threshold_ally_silhouette")
    local t2 = self:GetSpecialValue("threshold_local_visible")
    local t3 = self:GetSpecialValue("threshold_fully_visible")

    if stacks >= t3 then
        return 4 -- 1000+
    elseif stacks >= t2 then
        return 3 -- 500-999
    elseif stacks >= t1 then
        return 2 -- 200-499
    end

    return 1 -- 0-199
end

function modifier_kuroko_absolute_lack_of_presence:IsGloballyVisibleNow()
    return self.global_visible_from_cast or self:GetStage() >= 4
end

---------------------------------------------------------------------------------------------------
-- ОСНОВНАЯ ВИДИМОСТЬ

function modifier_kuroko_absolute_lack_of_presence:UpdatePresenceState()
    if not IsServer() then return end

    local stage = self:GetStage()

    if self:IsGloballyVisibleNow() then
        if self.no_draw_applied then
            self.parent:RemoveNoDraw()
            self.no_draw_applied = false
        end

        self:ClearAllProxyParticles()
        self:ClearAllPersonalParticles()
        return
    end

    -- До полного раскрытия реальная модель скрыта,
    -- а видимость стадий даётся через отдельные world-origin эффекты
    if not self.no_draw_applied then
        self.parent:AddNoDraw()
        self.no_draw_applied = true
    end

    self:RefreshStageProxyParticles(stage)
end

function modifier_kuroko_absolute_lack_of_presence:RefreshStageProxyParticles(stage)
    local desired = {}

    for playerID = 0, 23 do
        if PlayerResource:IsValidPlayerID(playerID) then
            local kind = self:GetDesiredStageVisualForPlayer(playerID, stage)
            if kind then
                desired[playerID] = kind
                self:EnsureProxyParticleForPlayer(playerID, kind)
            end
        end
    end

    for playerID, data in pairs(self.proxy_particles) do
        if not desired[playerID] then
            self:DestroyProxyParticleForPlayer(playerID)
        end
    end
end

function modifier_kuroko_absolute_lack_of_presence:GetDesiredStageVisualForPlayer(playerID, stage)
    if stage <= 1 then
        return nil
    end

    local viewerTeam = PlayerResource:GetTeam(playerID)

    -- 200-499
    if stage == 2 then
        if viewerTeam == self.parent:GetTeamNumber() then
            return "ally_silhouette"
        else
            return "enemy_blur"
        end
    end

    -- 500-999
    if stage == 3 then
        local viewerHero = PlayerResource:GetSelectedHeroEntity(playerID)
        if not viewerHero or viewerHero:IsNull() then
            return nil
        end

        local dist = (viewerHero:GetAbsOrigin() - self.parent:GetAbsOrigin()):Length2D()
        if dist <= self:GetSpecialValue("local_reveal_radius") then
            return "local_reveal"
        end

        return nil
    end

    return nil
end

function modifier_kuroko_absolute_lack_of_presence:EnsureProxyParticleForPlayer(playerID, kind)
    local current = self.proxy_particles[playerID]
    if current and current.kind == kind then
        return
    end

    if current then
        self:DestroyProxyParticleForPlayer(playerID)
    end

    local player = PlayerResource:GetPlayer(playerID)
    if not player then return end

    local particle_name = self:GetParticleNameForKind(kind)
    if not particle_name or particle_name == "" then return end

    local pfx = ParticleManager:CreateParticleForPlayer(
        particle_name,
        PATTACH_WORLDORIGIN,
        nil,
        player
    )

    ParticleManager:SetParticleControl(pfx, 0, self.parent:GetAbsOrigin())

    self.proxy_particles[playerID] = {
        particle = pfx,
        kind = kind
    }
end

function modifier_kuroko_absolute_lack_of_presence:DestroyProxyParticleForPlayer(playerID)
    local data = self.proxy_particles[playerID]
    if not data then return end

    ParticleManager:DestroyParticle(data.particle, false)
    ParticleManager:ReleaseParticleIndex(data.particle)
    self.proxy_particles[playerID] = nil
end

function modifier_kuroko_absolute_lack_of_presence:ClearAllProxyParticles()
    for playerID, data in pairs(self.proxy_particles) do
        ParticleManager:DestroyParticle(data.particle, false)
        ParticleManager:ReleaseParticleIndex(data.particle)
    end

    self.proxy_particles = {}
end

function modifier_kuroko_absolute_lack_of_presence:GetParticleNameForKind(kind)
    if kind == "ally_silhouette" then
        return self.particle_ally_silhouette
    elseif kind == "enemy_blur" then
        return self.particle_enemy_blur
    elseif kind == "local_reveal" then
        return self.particle_local_reveal
    end

    return nil
end

---------------------------------------------------------------------------------------------------
-- ПЕРСОНАЛЬНОЕ РАСКРЫТИЕ

function modifier_kuroko_absolute_lack_of_presence:UpdateAttackReveal()
    local break_distance = self:GetSpecialValue("attack_reveal_break_distance")

    for entindex, _ in pairs(self.attack_reveal_targets) do
        local enemy = EntIndexToHScript(entindex)

        if not enemy or enemy:IsNull() or not enemy:IsAlive() then
            self.attack_reveal_targets[entindex] = nil
            self:HideFromSpecificEnemyByEntIndex(entindex)
        else
            local dist = (enemy:GetAbsOrigin() - self.parent:GetAbsOrigin()):Length2D()
            if dist > break_distance then
                self.attack_reveal_targets[entindex] = nil
                if not self.touch_reveal_targets[entindex] then
                    self:HideFromSpecificEnemy(enemy)
                end
            else
                self:ShowToSpecificEnemy(enemy)
            end
        end
    end
end

function modifier_kuroko_absolute_lack_of_presence:UpdateTouchReveal()
    local touch_radius = self:GetSpecialValue("touch_reveal_radius")
    local current_touch = {}

    local enemies = self:GetEnemyHeroesInRadius(touch_radius)
    for _, enemy in pairs(enemies) do
        local idx = enemy:entindex()
        current_touch[idx] = true
        self.touch_reveal_targets[idx] = true
        self:ShowToSpecificEnemy(enemy)
    end

    for entindex, _ in pairs(self.touch_reveal_targets) do
        if not current_touch[entindex] then
            local enemy = EntIndexToHScript(entindex)
            self.touch_reveal_targets[entindex] = nil

            if enemy and not enemy:IsNull() and not self.attack_reveal_targets[entindex] then
                self:HideFromSpecificEnemy(enemy)
            end
        end
    end
end

function modifier_kuroko_absolute_lack_of_presence:ShowToSpecificEnemy(enemy)
    if not enemy or enemy:IsNull() then return end
    if not enemy:IsHero() then return end

    local playerID = enemy:GetPlayerOwnerID()
    if playerID == nil or playerID < 0 then return end

    if self.personal_particles[playerID] then
        return
    end

    local player = PlayerResource:GetPlayer(playerID)
    if not player then return end

    local pfx = ParticleManager:CreateParticleForPlayer(
        self.particle_personal_reveal,
        PATTACH_WORLDORIGIN,
        nil,
        player
    )

    ParticleManager:SetParticleControl(pfx, 0, self.parent:GetAbsOrigin())

    self.personal_particles[playerID] = pfx
end

function modifier_kuroko_absolute_lack_of_presence:HideFromSpecificEnemy(enemy)
    if not enemy or enemy:IsNull() then return end

    local playerID = enemy:GetPlayerOwnerID()
    if playerID == nil or playerID < 0 then return end

    local pfx = self.personal_particles[playerID]
    if pfx then
        ParticleManager:DestroyParticle(pfx, false)
        ParticleManager:ReleaseParticleIndex(pfx)
        self.personal_particles[playerID] = nil
    end
end

function modifier_kuroko_absolute_lack_of_presence:HideFromSpecificEnemyByEntIndex(entindex)
    local enemy = EntIndexToHScript(entindex)
    if enemy and not enemy:IsNull() then
        self:HideFromSpecificEnemy(enemy)
    end
end

function modifier_kuroko_absolute_lack_of_presence:ClearAllPersonalParticles()
    for playerID, pfx in pairs(self.personal_particles) do
        ParticleManager:DestroyParticle(pfx, false)
        ParticleManager:ReleaseParticleIndex(pfx)
    end

    self.personal_particles = {}
end

---------------------------------------------------------------------------------------------------
-- ОБНОВЛЕНИЕ ПОЗИЦИИ ВСЕХ ЧАСТИЦ

function modifier_kuroko_absolute_lack_of_presence:UpdateAllParticlePositions()
    local origin = self.parent:GetAbsOrigin()

    for _, data in pairs(self.proxy_particles) do
        if data and data.particle then
            ParticleManager:SetParticleControl(data.particle, 0, origin)
        end
    end

    for _, pfx in pairs(self.personal_particles) do
        if pfx then
            ParticleManager:SetParticleControl(pfx, 0, origin)
        end
    end
end

---------------------------------------------------------------------------------------------------
-- ЛОГИКА СПАДАНИЯ

function modifier_kuroko_absolute_lack_of_presence:IsSeenByEnemyForDecay()
    if self:IsGloballyVisibleNow() then
        return true
    end

    for _, _ in pairs(self.attack_reveal_targets) do
        return true
    end

    for _, _ in pairs(self.touch_reveal_targets) do
        return true
    end

    -- 200-499: враги получают blur
    if self:GetStage() == 2 then
        local enemies = self:GetEnemyHeroesInRadius(FIND_UNITS_EVERYWHERE)
        if #enemies > 0 then
            return true
        end
    end

    -- 500-999: враги видят в 800
    if self:GetStage() == 3 then
        local enemies = self:GetEnemyHeroesInRadius(self:GetSpecialValue("local_reveal_radius"))
        if #enemies > 0 then
            return true
        end
    end

    return false
end

---------------------------------------------------------------------------------------------------
-- ВСПОМОГАТЕЛЬНОЕ

function modifier_kuroko_absolute_lack_of_presence:GetEnemyHeroesInRadius(radius)
    return FindUnitsInRadius(
        self.parent:GetTeamNumber(),
        self.parent:GetAbsOrigin(),
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
        FIND_ANY_ORDER,
        false
    )
end

function modifier_kuroko_absolute_lack_of_presence:HasEnemyHeroInRadius(radius)
    local enemies = self:GetEnemyHeroesInRadius(radius)
    return #enemies > 0
end

function modifier_kuroko_absolute_lack_of_presence:GetSpecialValue(name)
    if not self.ability then return 0 end
    return self.ability:GetSpecialValueFor(name)
end