LinkLuaModifier( "modifier_undying_tombstone_intrinsic_lua", "heroes/undying/undying_tombstone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier( "modifier_undying_tombstone_lua", "heroes/undying/undying_tombstone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier( "modifier_undying_tombstone_zombie", "heroes/undying/undying_tombstone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier( "modifier_undying_tombstone_bunker_lua", "heroes/undying/undying_tombstone", LUA_MODIFIER_MOTION_NONE)

-- ============================================================================
-- МОДИФИКАТОР БУНКЕРА (Герой сидит внутри Томбы)
-- ============================================================================
modifier_undying_tombstone_bunker_lua = class({})

function modifier_undying_tombstone_bunker_lua:IsHidden() return false end
function modifier_undying_tombstone_bunker_lua:IsDebuff() return false end
function modifier_undying_tombstone_bunker_lua:IsPurgable() return false end

function modifier_undying_tombstone_bunker_lua:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ORDER,
    }
end

function modifier_undying_tombstone_bunker_lua:OnCreated(kv)
    self.caster = self:GetCaster()   -- Томба
    self.parent = self:GetParent()   -- Герой

    if not IsServer() then return end

    -- Проверка лимита: Не больше 1 человека в Томбе
    if self.caster.bunkered_hero and IsValidEntity(self.caster.bunkered_hero) and self.caster.bunkered_hero ~= self.parent then
        self:Destroy()
        return
    end

    self.caster.bunkered_hero = self.parent
    self.parent:AddNoDraw()

    -- Флаг блокировки вылезания на первые 2 секунды
    self.can_exit = false
    Timers:CreateTimer(2.0, function()
        if not self:IsNull() then
            self.can_exit = true
        end
    end)

    self:StartIntervalThink(0.03)
end

function modifier_undying_tombstone_bunker_lua:OnOrder(params)
    if not IsServer() then return end

    -- Проверяем, что приказ отдает сам герой, находящийся внутри
    if params.unit == self.parent then
        -- Если игрок нажимает ПКМ (MOVE, ATTACK, PICKUP и т.д.)
        if params.order_type == DOTA_UNIT_ORDER_MOVE_TO_POSITION or 
           params.order_type == DOTA_UNIT_ORDER_MOVE_TO_TARGET or 
           params.order_type == DOTA_UNIT_ORDER_ATTACK_MOVE or 
           params.order_type == DOTA_UNIT_ORDER_ATTACK_TARGET then
            
            -- Вылезаем только если прошло 2 секунды!
            if self.can_exit then
                self:Destroy()
            end
        end
    end
end

function modifier_undying_tombstone_bunker_lua:OnIntervalThink()
    if not IsServer() then return end

    -- Если Томба сломана или уничтожена
    if not IsValidEntity(self.caster) or not self.caster:IsAlive() then
        self.destroyed_by_tomb_death = true
        self:Destroy()
        return
    end

    self.parent:SetAbsOrigin(self.caster:GetAbsOrigin())
end

function modifier_undying_tombstone_bunker_lua:OnDestroy()
    if not IsServer() then return end

    if IsValidEntity(self.caster) then
        self.caster.bunkered_hero = nil
    end

    self.parent:RemoveNoDraw()

    -- Выталкиваем героя на свободное место
    FindClearSpaceForUnit(self.parent, self.parent:GetAbsOrigin(), true)

    -- Если Томбу сломали — стан 2 секунды!
    if self.destroyed_by_tomb_death then
        self.parent:AddNewModifier(self.caster, self:GetAbility(), "modifier_stunned", { duration = 2.0 })
        self.parent:EmitSound("Hero_Undying.Tombstone.Destroy")
    else
        self.parent:EmitSound("Hero_Undying.Tombstone.Close")
    end
end

function modifier_undying_tombstone_bunker_lua:CheckState()
    return {
        [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

-- ============================================================================
-- ОСНОВНАЯ СПОСОБНОСТЬ ТОМБЫ
-- ============================================================================
undying_tombstone_custom = class({})

function undying_tombstone_custom:Spawn()
    if IsClient() then return end
    self.zombies = {}
end

function undying_tombstone_custom:GetCooldown(level)
    local cooldown = self.BaseClass.GetCooldown(self, level)
    local caster = self:GetCaster()

    if IsValidEntity(caster) then
        local talent = caster:FindAbilityByName("special_bonus_unique_undying_7")
        if talent and talent:GetLevel() > 0 then
            cooldown = cooldown - talent:GetSpecialValueFor("value")
        end
    end

    return cooldown
end

function undying_tombstone_custom:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function undying_tombstone_custom:GetIntrinsicModifierName()
    return "modifier_undying_tombstone_intrinsic_lua"
end

function undying_tombstone_custom:GetBehavior()
    local caster = self:GetCaster()

    -- Если есть ШАРД — разрешаем нажимать И на точку, И на юнита
    if IsValidEntity(caster) and caster:HasModifier("modifier_item_aghanims_shard") then
        return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AOE + DOTA_ABILITY_BEHAVIOR_UNIT_TARGET
    end

    -- Если ШАРДА НЕТ — исключительно на точку!
    return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AOE
end

function undying_tombstone_custom:CastFilterResultTarget(target)
    if not IsServer() then return end
    local caster = self:GetCaster()

    -- Если Шарда нет — клик на юнита вообще невозможен
    if not caster:HasModifier("modifier_item_aghanims_shard") then
        return UF_FAIL_CUSTOM
    end

    if target:IsBuilding() or target:IsAncient() or target:IsOther() then 
        return UF_FAIL_CUSTOM 
    end

    return UnitFilter(
        target,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NONE,
        caster:GetTeamNumber()
    )
end

function undying_tombstone_custom:GetCustomCastErrorTarget(target)
    return "#dota_hud_error_cant_cast_on_other"
end

function undying_tombstone_custom:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    local target_unit = self:GetCursorTarget()
    
    local cast_position = (target_unit and target_unit:IsRealHero()) and target_unit:GetAbsOrigin() or self:GetCursorPosition()

    GridNav:DestroyTreesAroundPoint(cast_position, 300, false)

    local tombstone = CreateUnitByName(
        "npc_dota_unit_tombstone" .. self:GetLevel(), cast_position, true, caster, caster, caster:GetTeamNumber()
    )

    tombstone:AddNewModifier(caster, self, "modifier_undying_tombstone_lua", { duration = duration } )
    tombstone:AddNewModifier(caster, self, "modifier_kill", { duration = duration } )

    local base_health = self:GetSpecialValueFor("hits_to_destroy_tooltip") * 4
    tombstone:SetBaseMaxHealth(base_health)
    tombstone:SetMaxHealth(base_health)
    tombstone:SetHealth(base_health)

    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_undying/undying_tombstone.vpcf", PATTACH_CUSTOMORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, cast_position)
    ParticleManager:SetParticleControlEnt(particle, 1, caster, duration, "attach_attack1", caster:GetOrigin(), true)
    ParticleManager:SetParticleControl(particle, 2, Vector( duration, duration, duration ))
    ParticleManager:ReleaseParticleIndex(particle)

    tombstone:EmitSound("Hero_Undying.Tombstone")
    ResolveNPCPositions(tombstone:GetAbsOrigin(), 64)

    -- Если кастовали прямо на союзного героя — заталкиваем его в Томбу мгновенно!
    if target_unit and target_unit:IsRealHero() and caster:HasModifier("modifier_item_aghanims_shard") then
        target_unit:AddNewModifier(tombstone, self, "modifier_undying_tombstone_bunker_lua", {})
    end
end

function undying_tombstone_custom:SpawnOrUpgradeZombie(target, source)
    local zombie = self:SpawnZombie(target)
    table.insert(self.zombies, zombie)

    local modifier = zombie:FindModifierByName("modifier_undying_tombstone_zombie")
    if modifier then
        modifier:AddStack(source)
    end
end

function undying_tombstone_custom:SpawnZombie(target)
    local caster = self:GetCaster()

    local unit_name = RandomInt(0,1) == 1 and "npc_dota_unit_undying_zombie_torso" or "npc_dota_unit_undying_zombie"
    local unit = CreateUnitByName(unit_name, target:GetAbsOrigin() + RandomVector(16), true, caster, caster, caster:GetTeam())

    local zombie_damage = self:GetSpecialValueFor("zombie_damage")

    unit:SetBaseDamageMin(zombie_damage - 1)
    unit:SetBaseDamageMax(zombie_damage + 1)

    unit:FindAbilityByName("undying_tombstone_zombie_deathstrike"):SetLevel(self:GetLevel())
    unit:FindAbilityByName("neutral_spell_immunity"):SetLevel(1)
    
    local mod = unit:AddNewModifier(caster, self, "modifier_undying_tombstone_zombie", nil)
    if mod then
        mod.target = target
    end

    unit:SetForceAttackTarget(target)

    return unit
end

-- ============================================================================
-- МОДИФИКАТОР ТОМБЫ
-- ============================================================================
modifier_undying_tombstone_lua = class({})

function modifier_undying_tombstone_lua:IsHidden() return true end
function modifier_undying_tombstone_lua:IsPurgable() return false end

function modifier_undying_tombstone_lua:CheckState()
    return {
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_CANNOT_BE_MOTION_CONTROLLED] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_undying_tombstone_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_AVOID_DAMAGE,
        MODIFIER_PROPERTY_HEALTHBAR_PIPS,
        MODIFIER_EVENT_ON_ORDER,
    }
end

function modifier_undying_tombstone_lua:OnOrder(params)
    if not IsServer() then return end

    -- Залезание снаружи по ПКМ
    if params.target == self:GetParent() and (params.order_type == DOTA_UNIT_ORDER_MOVE_TO_TARGET or params.order_type == DOTA_UNIT_ORDER_ATTACK_TARGET) then
        local unit = params.unit
        local tombstone = self:GetParent()

        if unit and unit:IsRealHero() and unit:GetTeamNumber() == tombstone:GetTeamNumber() then
            local caster = self:GetAbility():GetCaster()
            
            if caster:HasModifier("modifier_item_aghanims_shard") then
                -- В Томбе уже кто-то сидит?
                if tombstone.bunkered_hero and IsValidEntity(tombstone.bunkered_hero) then
                    return
                end

                local distance = (unit:GetAbsOrigin() - tombstone:GetAbsOrigin()):Length2D()
                if distance <= 300 then
                    unit:AddNewModifier(tombstone, self:GetAbility(), "modifier_undying_tombstone_bunker_lua", {})
                end
            end
        end
    end
end

function modifier_undying_tombstone_lua:OnCreated()
    self.ability = self:GetAbility()
    self.parent = self:GetParent()
    self.caster = self:GetCaster()

    if not IsServer() then return end

    self.radius     = self.ability:GetSpecialValueFor("radius")
    self.interval   = self.ability:GetSpecialValueFor("zombie_interval")

    self:StartIntervalThink(self.interval)

    Timers:CreateTimer(0.01, function()
        self:OnIntervalThink()
    end)
end

function modifier_undying_tombstone_lua:OnDestroy()
    if IsClient() then return end

    if not self.ability or not self.ability.zombies then return end

    for i = #self.ability.zombies, 1, -1 do
        local zombie = self.ability.zombies[i]
        if IsValidEntity(zombie) and zombie:IsAlive() then
            local modifier = zombie:FindModifierByName("modifier_undying_tombstone_zombie")
            if modifier then
                modifier:RemoveStacks(self.parent)
            end
        else
            table.remove(self.ability.zombies, i)
        end
    end
end

function modifier_undying_tombstone_lua:OnIntervalThink()
    if not self.ability then return end

    local targets = FindUnitsInRadius(self.parent:GetTeam(),
        self.parent:GetAbsOrigin(),
        nil,
        self.radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE,
        FIND_ANY_ORDER,
        false)

    for _, target in pairs(targets) do
        self.ability:SpawnOrUpgradeZombie(target, self.parent)
    end

    local particle = ParticleManager:CreateParticle("particles/econ/items/undying/undying_pale_augur/undying_pale_augur_decay_smoke_swirl.vpcf", PATTACH_CUSTOMORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, self.parent:GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector( self.radius, 0, 0 ))
    ParticleManager:ReleaseParticleIndex(particle)

    self.parent:EmitSound("Tombstone.RaiseDead")
end

function modifier_undying_tombstone_lua:GetModifierAvoidDamage(params)
    local parent = self:GetParent()
    local health = parent:GetHealth()

    if params.damage_category == DOTA_DAMAGE_CATEGORY_SPELL then
        return 1
    end

    local damage = params.attacker:IsRealHero() and 4 or 1

    if health > damage then
        parent:SetHealth(health - damage)
    else
        parent:Kill(nil, params.attacker)
    end

    return 1
end

function modifier_undying_tombstone_lua:GetModifierHealthBarPips()
    return math.ceil(self.parent:GetMaxHealth() / 4)
end

-- ============================================================================
-- МОДИФИКАТОР ЗОМБИ И ИНТРИНСИК
-- ============================================================================
modifier_undying_tombstone_zombie = class({})

function modifier_undying_tombstone_zombie:IsHidden() return true end
function modifier_undying_tombstone_zombie:IsPurgable() return false end

function modifier_undying_tombstone_zombie:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_AVOID_DAMAGE,
        MODIFIER_PROPERTY_DISABLE_HEALING,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MODEL_SCALE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end

function modifier_undying_tombstone_zombie:OnCreated(kv)
    self.parent = self:GetParent()

    self.deathstrike = self.parent:FindAbilityByName("undying_tombstone_zombie_deathstrike")
    self.health_threshold = self.deathstrike:GetSpecialValueFor("health_threshold_pct")
    self.bonus_move_speed = self.deathstrike:GetSpecialValueFor("bonus_move_speed")
    self.bonus_attack_speed = self.deathstrike:GetSpecialValueFor("bonus_attack_speed")

    self:StartIntervalThink(0.2)

    if IsClient() then return end

    self.parent.tombstone_stacks = {}
    self.parent.timed_tombstone_stacks = {}
end

function modifier_undying_tombstone_zombie:OnDestroy()
    if IsServer() then
        if self.parent:IsAlive() then
            self.parent:ForceKill(false)
        end

        Timers:CreateTimer(4, function()
            if IsValidEntity(self.parent) then
                self.parent:RemoveSelf()
            end
        end)
    end
end

function modifier_undying_tombstone_zombie:OnIntervalThink()
    self.deathlust_activated = IsValidEntity(self.target) and self.target:GetHealthPercent() < self.health_threshold

    if IsClient() then return end

    if not IsValidEntity(self.target) or not self.target:IsAlive() or self.target:IsInvisible() then
        self.parent:ForceKill(false)
    end
end

function modifier_undying_tombstone_zombie:GetUpgradeStacks()
    return math.floor((self.parent:GetHealth() - 2) / 2)
end

function modifier_undying_tombstone_zombie:GetModifierAttackSpeedBonus_Constant()
    local speed_bonus = self:GetUpgradeStacks() * 100

    if self.deathlust_activated then
        speed_bonus = speed_bonus + self.bonus_attack_speed
    end

    return speed_bonus
end

function modifier_undying_tombstone_zombie:GetModifierMoveSpeedBonus_Percentage()
    if self.deathlust_activated then
        return self.bonus_move_speed
    end
end

function modifier_undying_tombstone_zombie:GetModifierModelScale()
    return self:GetUpgradeStacks() * 10
end

function modifier_undying_tombstone_zombie:GetModifierAvoidDamage(params)
    if params.damage_category == DOTA_DAMAGE_CATEGORY_SPELL then 
        return 1
    end

    local damage = params.attacker:IsRealHero() and 2 or 1

    for i = 1, damage do
        local max_stacks_source
        local max_stacks = 0

        for source, stacks in pairs(self.parent.tombstone_stacks) do
            if stacks > max_stacks then
                max_stacks_source = source
                max_stacks = stacks
            end
        end

        if not max_stacks_source then break end
        self:SpendStack(max_stacks_source, 1)
    end

    self:RecalcHealth(params.attacker)

    return 1
end

function modifier_undying_tombstone_zombie:AddStack(source)
    self.parent.tombstone_stacks[source] = (self.parent.tombstone_stacks[source] or 0) + 2
    self:RecalcHealth()

    if source:IsRealHero() then
        local timer = Timers:CreateTimer(15, function()
            if not self:IsNull() then
                self:SpendStack(source, 2)
            end
        end)

        table.insert(self.parent.timed_tombstone_stacks, timer)
    end
end

function modifier_undying_tombstone_zombie:SpendStack(source, count)
    local stacks = self.parent.tombstone_stacks
    stacks[source] = stacks[source] - count

    if source:IsRealHero() then
        if stacks[source] <= 0 then
            stacks[source] = nil

            for _, timer in pairs(self.parent.timed_tombstone_stacks) do
                Timers:RemoveTimer(timer)
            end
            self.parent.timed_tombstone_stacks = {}

        elseif stacks[source] % 2 == 0 then
            Timers:RemoveTimer(table.remove(self.parent.timed_tombstone_stacks, 1))
        end
    end

    self:RecalcHealth()
end

function modifier_undying_tombstone_zombie:RemoveStacks(source)
    self.parent.tombstone_stacks[source] = nil
    self:RecalcHealth()
end

function modifier_undying_tombstone_zombie:RecalcHealth(attacker)
    local hp = 0
    
    for _, stacks in pairs(self.parent.tombstone_stacks) do
        hp = hp + stacks
    end

    if hp > 0 then
        if hp > self.parent:GetMaxHealth() then
            self.parent:SetBaseMaxHealth(hp)
            self.parent:SetMaxHealth(hp)
        end

        self.parent:SetHealth(hp)
    elseif attacker then
        self.parent:Kill(nil, attacker)
    else
        self.parent:ForceKill(false)
    end
end

function modifier_undying_tombstone_zombie:GetDisableHealing()
    return 1
end

modifier_undying_tombstone_intrinsic_lua = class({})

function modifier_undying_tombstone_intrinsic_lua:IsPurgable() return false end
function modifier_undying_tombstone_intrinsic_lua:IsHidden() return true end

function modifier_undying_tombstone_intrinsic_lua:OnCreated()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()

    if not IsServer() then return end

    -- Проверяем наличие Шарда каждые 0.5 сек для динамического обновления кликабельности
    self:StartIntervalThink(0.5)
end

function modifier_undying_tombstone_intrinsic_lua:OnIntervalThink()
    if not IsServer() then return end

    -- Заставляет движок игры перепроверить функцию GetBehavior()
    if self.ability and not self.ability:IsNull() then
        self.ability:ReapplyBehavior()
    end
end

function modifier_undying_tombstone_intrinsic_lua:OnRefresh()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()

    self.debuff_duration = self.ability:GetSpecialValueFor("slow_duration")
end

if not IsServer() then return end

function modifier_undying_tombstone_intrinsic_lua:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK
    }
end

function modifier_undying_tombstone_intrinsic_lua:OnDeath(params)
    if params.unit ~= self.parent then return end
    if self.parent:IsIllusion() then return end
    if self.ability:GetSpecialValueFor("spawn_on_death") <= 0 then return end
    if self.ability:GetLevel() == 0 then return end

    self.parent:SetCursorPosition(self.parent:GetAbsOrigin())
    self.ability:OnSpellStart()
end

function modifier_undying_tombstone_intrinsic_lua:GetModifierProcAttack_Feedback(params)
    if self.parent:IsIllusion() then return end
    if not self.parent:HasModifier("modifier_undying_flesh_golem") then return end
    if self.ability:GetLevel() == 0 then return end

    local spawn_zombie_on_attack = self.ability:GetSpecialValueFor("spawn_zombie_on_attack") == 1
    if not spawn_zombie_on_attack then return end

    self.ability:SpawnOrUpgradeZombie(params.target, self.parent)
end