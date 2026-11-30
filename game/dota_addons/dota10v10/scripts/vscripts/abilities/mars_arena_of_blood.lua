-- Регистрация способности
mars_arena_of_blood_custom = class({})

LinkLuaModifier("modifier_mars_arena_debuff", "abilities/mars_arena_of_blood", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_mars_arena_buff", "abilities/mars_arena_of_blood", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_mars_arena_kill_buff", "abilities/mars_arena_of_blood", LUA_MODIFIER_MOTION_NONE)

-- Константы для частиц
local ARENA_PARTICLE = "particles/units/heroes/hero_mars/mars_arena_of_blood.vpcf"
local SPEAR_PARTICLE = "particles/units/heroes/hero_mars/mars_spear.vpcf"
local BUFF_PARTICLE = "particles/units/heroes/hero_mars/mars_arena_buff.vpcf"

function mars_arena_of_blood_custom:OnAbilityPhaseStart()
    local caster = self:GetCaster()
    caster:EmitSound("Hero_Mars.ArenaOfBlood.Start")
    return true
end

function mars_arena_of_blood_custom:OnSpellStart()
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    
    -- Если способность кастуется вокруг себя
    if self:GetSpecialValueFor("cast_around_self_and_leash") == 1 then
        point = caster:GetAbsOrigin()
    end
    
    local duration = self:GetSpecialValueFor("duration")
    local radius = self:GetSpecialValueFor("radius")
    
    -- Создание арены
    self:CreateArena(point, duration, radius)
    
    -- Применение эффектов к врагам и союзникам
    self:ApplyArenaEffects(point, radius, duration)
    
    -- Создание воинов по краям арены
    self:CreateWarriors(point, radius)
    
    -- Запуск таймера для постоянного нанесения урона
    self:StartArenaDamage(point, radius, duration)
end

function mars_arena_of_blood_custom:CreateArena(center, duration, radius)
    local caster = self:GetCaster()
    
    -- Создание частицы арены
    local arena_pfx = ParticleManager:CreateParticle(ARENA_PARTICLE, PATTACH_WORLDORIGIN, caster)
    ParticleManager:SetParticleControl(arena_pfx, 0, center)
    ParticleManager:SetParticleControl(arena_pfx, 1, Vector(radius, radius, radius))
    ParticleManager:SetParticleControl(arena_pfx, 2, Vector(duration, 0, 0))
    ParticleManager:ReleaseParticleIndex(arena_pfx)
    
    -- Создание зоны для блокировки перемещения (более простая версия)
    self:CreateArenaObstacle(center, radius, duration)
end

function mars_arena_of_blood_custom:CreateArenaObstacle(center, radius, duration)
    -- Создаем несколько точек по кругу для блокировки
    local points = 16
    for i = 1, points do
        local angle = math.rad((i-1) * 360 / points)
        local x = center.x + radius * math.cos(angle)
        local y = center.y + radius * math.sin(angle)
        local point = Vector(x, y, center.z)
        
        -- Создаем препятствие (упрощенная версия)
        local obstacle = SpawnEntityFromTableSynchronous("point_simple_obstacle", {
            origin = point,
            block_radius = 50,
        })
        
        -- Удаляем препятствие через время
        Timers:CreateTimer(duration, function()
            if obstacle and not obstacle:IsNull() then
                UTIL_Remove(obstacle)
            end
        end)
    end
end

function mars_arena_of_blood_custom:ApplyArenaEffects(center, radius, duration)
    local caster = self:GetCaster()
    local team = caster:GetTeamNumber()
    
    -- Поиск всех юнитов в радиусе
    local enemies = FindUnitsInRadius(
        team,
        center,
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        FIND_ANY_ORDER,
        false
    )
    
    local allies = FindUnitsInRadius(
        team,
        center,
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    
    -- Применение дебаффа к врагам
    for _, enemy in pairs(enemies) do
        if enemy:IsAlive() then
            enemy:AddNewModifier(caster, self, "modifier_mars_arena_debuff", {
                duration = duration
            })
        end
    end
    
    -- Применение баффа к союзникам (включая кастера)
    for _, ally in pairs(allies) do
        if ally:IsAlive() then
            ally:AddNewModifier(caster, self, "modifier_mars_arena_buff", {
                duration = duration
            })
        end
    end
end

function mars_arena_of_blood_custom:CreateWarriors(center, radius)
    local warrior_count = self:GetSpecialValueFor("warrior_count")
    local spear_distance = self:GetSpecialValueFor("spear_distance_from_wall")
    local first_angle = self:GetSpecialValueFor("first_warrior_angle")
    
    for i = 0, warrior_count - 1 do
        local angle = first_angle + (i * 360 / warrior_count)
        local rad = math.rad(angle)
        
        local x = center.x + (radius - spear_distance) * math.cos(rad)
        local y = center.y + (radius - spear_distance) * math.sin(rad)
        local warrior_pos = Vector(x, y, center.z)
        
        -- Создание частицы копья
        local spear_pfx = ParticleManager:CreateParticle(SPEAR_PARTICLE, PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(spear_pfx, 0, warrior_pos)
        ParticleManager:SetParticleControlOrientation(spear_pfx, 0, Vector(math.cos(rad), math.sin(rad), 0), Vector(0, 0, 1), Vector(0, 0, 1))
        ParticleManager:ReleaseParticleIndex(spear_pfx)
    end
end

function mars_arena_of_blood_custom:StartArenaDamage(center, radius, duration)
    local caster = self:GetCaster()
    local tick_interval = 0.5
    local end_time = GameRules:GetGameTime() + duration
    local total_ticks = duration / tick_interval
    
    Timers:CreateTimer(0, function()
        local current_time = GameRules:GetGameTime()
        
        if current_time >= end_time then
            return nil
        end
        
        -- Поиск врагов в арене
        local enemies = FindUnitsInRadius(
            caster:GetTeamNumber(),
            center,
            nil,
            radius,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            DOTA_UNIT_TARGET_FLAG_NONE,
            FIND_ANY_ORDER,
            false
        )
        
        -- Нанесение урона врагам
        for _, enemy in pairs(enemies) do
            if enemy:IsAlive() then
                local damage = self:GetSpecialValueFor("spear_damage") * tick_interval
                
                local damageTable = {
                    victim = enemy,
                    attacker = caster,
                    damage = damage,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    ability = self
                }
                
                ApplyDamage(damageTable)
                
                -- Эффект попадания
                local hit_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_mars/mars_shield_bash_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, enemy)
                ParticleManager:ReleaseParticleIndex(hit_pfx)
            end
        end
        
        return tick_interval
    end)
end

-- Модификатор дебаффа для врагов в арене
modifier_mars_arena_debuff = class({})

function modifier_mars_arena_debuff:IsDebuff() return true end
function modifier_mars_arena_debuff:IsPurgable() return false end
function modifier_mars_arena_debuff:IsHidden() return false end

function modifier_mars_arena_debuff:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
end

function modifier_mars_arena_debuff:OnIntervalThink()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    
    if not ability or ability:IsNull() then return end
    
    local center = ability:GetCaster():GetAbsOrigin()
    local radius = ability:GetSpecialValueFor("radius")
    
    -- Проверяем расстояние до центра арены
    local distance = (parent:GetAbsOrigin() - center):Length2D()
    
    if distance > radius then
        -- Возвращаем юнита обратно в арену
        local direction = (center - parent:GetAbsOrigin()):Normalized()
        local new_pos = center - direction * (radius - 50)
        FindClearSpaceForUnit(parent, new_pos, true)
        
        -- Эффект отталкивания
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_mars/mars_arena_impact.vpcf", PATTACH_ABSORIGIN, parent)
        ParticleManager:ReleaseParticleIndex(pfx)
    end
end

function modifier_mars_arena_debuff:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true
    }
end

function modifier_mars_arena_debuff:GetEffectName()
    return "particles/units/heroes/hero_mars/mars_arena_debuff.vpcf"
end

function modifier_mars_arena_debuff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

-- Модификатор баффа для союзников в арене
modifier_mars_arena_buff = class({})

function modifier_mars_arena_buff:IsBuff() return true end
function modifier_mars_arena_buff:IsPurgable() return true end
function modifier_mars_arena_buff:IsHidden() return false end

function modifier_mars_arena_buff:OnCreated()
    if not IsServer() then return end
    
    -- Частица баффа
    local particle = ParticleManager:CreateParticle(BUFF_PARTICLE, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_mars_arena_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE
    }
end

function modifier_mars_arena_buff:GetModifierPhysicalArmorBonus()
    return self:GetAbility():GetSpecialValueFor("armor_bonus")
end

function modifier_mars_arena_buff:GetModifierMagicalResistanceBonus()
    return self:GetAbility():GetSpecialValueFor("resistance_bonus_pct")
end

function modifier_mars_arena_buff:GetModifierConstantHealthRegen()
    return self:GetAbility():GetSpecialValueFor("health_regen") or 0
end

function modifier_mars_arena_buff:GetModifierBaseDamageOutgoing_Percentage()
    return self:GetAbility():GetSpecialValueFor("allied_damage_bonus_pct")
end

function modifier_mars_arena_buff:GetModifierSpellAmplify_Percentage()
    return self:GetAbility():GetSpecialValueFor("allied_spell_damage_bonus_pct")
end

-- Модификатор за убийство в арене
modifier_mars_arena_kill_buff = class({})

function modifier_mars_arena_kill_buff:IsBuff() return true end
function modifier_mars_arena_kill_buff:IsPurgable() return true end
function modifier_mars_arena_kill_buff:IsHidden() return false end

function modifier_mars_arena_kill_buff:OnCreated()
    if not IsServer() then return end
    
    self.damage_bonus_pct = self:GetAbility():GetSpecialValueFor("arena_kill_buff_damage_pct")
    self.heal_pct = self:GetAbility():GetSpecialValueFor("arena_kill_buff_heal_pct")
    self.reduction_pct = self:GetAbility():GetSpecialValueFor("allied_reduction_pct")
    
    -- Визуальный эффект
    local particle = ParticleManager:CreateParticle(BUFF_PARTICLE, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 1, Vector(255, 0, 0))
    self:AddParticle(particle, false, false, -1, false, false)
    
    -- Мгновенное лечение при получении баффа
    local heal_amount = self:GetParent():GetMaxHealth() * (self.heal_pct / 100)
    self:GetParent():Heal(heal_amount, self:GetAbility())
    
    -- Звуковой эффект
    self:GetParent():EmitSound("Hero_Mars.Shield.Cast")
end

function modifier_mars_arena_kill_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
    }
end

function modifier_mars_arena_kill_buff:GetModifierBaseDamageOutgoing_Percentage()
    return self.damage_bonus_pct
end

function modifier_mars_arena_kill_buff:GetModifierIncomingDamage_Percentage()
    return -self.reduction_pct
end

-- Функция для обработки убийств (добавьте этот хук в addon_game_mode.lua)
function OnEntityKilled(keys)
    local killed = EntIndexToHScript(keys.entindex_killed)
    local attacker = EntIndexToHScript(keys.entindex_attacker or -1)
    
    if not killed or not attacker then return end
    
    -- Проверяем, есть ли у убийцы способность арены
    local ability = attacker:FindAbilityByName("mars_arena_of_blood_custom")
    if ability and not ability:IsNull() then
        -- Проверяем, находится ли убийца в арене
        local debuff = attacker:FindModifierByNameAndCaster("modifier_mars_arena_debuff", attacker)
        local buff = attacker:FindModifierByNameAndCaster("modifier_mars_arena_buff", attacker)
        
        if debuff or buff then
            ability:OnArenaKill(killed, attacker)
        end
    end
end

-- Добавьте эту функцию в класс способности
function mars_arena_of_blood_custom:OnArenaKill(victim, killer)
    if not IsServer() then return end
    
    local buff_duration = self:GetSpecialValueFor("arena_kill_buff_duration")
    
    if buff_duration > 0 and killer then
        -- Даем бафф убийце
        killer:AddNewModifier(killer, self, "modifier_mars_arena_kill_buff", {
            duration = buff_duration
        })
        
        -- Эффект для союзников в радиусе
        local allies = FindUnitsInRadius(
            killer:GetTeamNumber(),
            killer:GetAbsOrigin(),
            nil,
            self:GetSpecialValueFor("radius"),
            DOTA_UNIT_TARGET_TEAM_FRIENDLY,
            DOTA_UNIT_TARGET_HERO,
            DOTA_UNIT_TARGET_FLAG_NONE,
            FIND_ANY_ORDER,
            false
        )
        
        for _, ally in pairs(allies) do
            if ally ~= killer then
                ally:AddNewModifier(killer, self, "modifier_mars_arena_kill_buff", {
                    duration = buff_duration
                })
            end
        end
    end
end