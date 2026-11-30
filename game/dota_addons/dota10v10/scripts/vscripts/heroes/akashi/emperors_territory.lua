emperors_territory = class({})
LinkLuaModifier("modifier_emperors_territory_aura", "heroes/akashi/emperors_territory.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_emperors_territory_buff", "heroes/akashi/emperors_territory.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_emperors_territory_debuff", "heroes/akashi/emperors_territory.lua", LUA_MODIFIER_MOTION_NONE)

function emperors_territory:Precache(ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_faceless_void/faceless_void_chronosphere.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_bounty_hunter/track_target.vpcf", ctx)
end

function emperors_territory:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")

    -- 1. Бафф на статы Акаши
    caster:AddNewModifier(caster, self, "modifier_emperors_territory_buff", { duration = duration + 5.0 })
    
    -- 2. Визуальная зона и раздатчик дебаффов
    caster:AddNewModifier(caster, self, "modifier_emperors_territory_aura", { duration = duration })
    
    EmitSoundOn("Hero_VoidSpirit.Pulse.Cast", caster)
end

function emperors_territory:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(2, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
-- ВИЗУАЛЬНАЯ ЗОНА И РАЗДАТЧИК ДЕБАФФОВ
modifier_emperors_territory_aura = class({})

function modifier_emperors_territory_aura:IsHidden() return true end 
function modifier_emperors_territory_aura:IsPurgable() return false end

function modifier_emperors_territory_aura:OnCreated()
    if not IsServer() then return end
    local radius = self:GetAbility():GetSpecialValueFor("radius")

    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_chronosphere.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(pfx, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(pfx, 1, Vector(radius, radius, radius))
    self:AddParticle(pfx, false, false, -1, false, false)

    self:StartIntervalThink(0.1)
end

function modifier_emperors_territory_aura:OnIntervalThink()
    if not IsServer() then return end
    local caster = self:GetParent()
    
    local is_zone = caster:HasModifier("modifier_akashi_zone_flow_active") or caster:HasModifier("modifier_kise_zone")
    local radius = is_zone and 99999 or self:GetAbility():GetSpecialValueFor("radius")
    local target_team = is_zone and DOTA_UNIT_TARGET_TEAM_BOTH or DOTA_UNIT_TARGET_TEAM_ENEMY
    
    -- Ищем ИСКЛЮЧИТЕЛЬНО героев (без DOTA_UNIT_TARGET_BASIC)
    local units = FindUnitsInRadius(
        caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, radius,
        target_team,
        DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS, FIND_ANY_ORDER, false
    )
    
    local akashi_buff = caster:FindModifierByName("modifier_emperors_territory_buff")
    local remaining_time = 5.0
    if akashi_buff then
        remaining_time = akashi_buff:GetRemainingTime()
    end
    
    for _, unit in pairs(units) do
        if unit ~= caster and unit:IsHero() then -- Проверка на героя
            unit:AddNewModifier(caster, self:GetAbility(), "modifier_emperors_territory_debuff", { duration = remaining_time })
        end
    end
end

--------------------------------------------------------------------------------
-- БАФФ НА АКАШИ (Считает стаки и выдает статы)
modifier_emperors_territory_buff = class({})

function modifier_emperors_territory_buff:IsHidden() return false end
function modifier_emperors_territory_buff:IsPurgable() return false end

function modifier_emperors_territory_buff:OnCreated()
    local ability = self:GetAbility()
    
    self.cast_point_step = ability:GetSpecialValueFor("cast_point_step") * 100
    self.ms_slow_step = ability:GetSpecialValueFor("ms_slow_step")
    self.as_slow_step = ability:GetSpecialValueFor("as_slow_step")
    self.damage_reduce_step = ability:GetSpecialValueFor("damage_reduce_step")
    self.hp_regen_step = ability:GetSpecialValueFor("hp_regen_step")

    if not IsServer() then return end
    self:StartIntervalThink(0.1)
end

function modifier_emperors_territory_buff:OnIntervalThink()
    if not IsServer() then return end
    local caster = self:GetParent()
    
    -- Ищем только ГЕРОЕВ по всей карте
    local units = FindUnitsInRadius(
        caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, 99999,
        DOTA_UNIT_TARGET_TEAM_BOTH,
        DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS, FIND_ANY_ORDER, false
    )
    
    local total_stacks = 0
    for _, unit in pairs(units) do
        local debuff = unit:FindModifierByName("modifier_emperors_territory_debuff")
        if debuff then
            total_stacks = total_stacks + debuff:GetStackCount()
        end
    end
    
    self:SetStackCount(total_stacks)
end

function modifier_emperors_territory_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,         
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,  
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,  
        MODIFIER_PROPERTY_DAMAGEOUT_PERCENTAGE,        
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,       
    }
end

function modifier_emperors_territory_buff:GetModifierPercentageCasttime() return (self.cast_point_step * self:GetStackCount()) end
function modifier_emperors_territory_buff:GetModifierMoveSpeedBonus_Percentage() return (self.ms_slow_step * self:GetStackCount()) end
function modifier_emperors_territory_buff:GetModifierAttackSpeedBonus_Constant() return (self.as_slow_step * self:GetStackCount()) end
function modifier_emperors_territory_buff:GetModifierDamageOutgoing_Percentage() return (self.damage_reduce_step * self:GetStackCount()) end
function modifier_emperors_territory_buff:GetModifierConstantHealthRegen() return (self.hp_regen_step * self:GetStackCount()) end

--------------------------------------------------------------------------------
-- ДЕБАФФ ГЕРОЯ (Постепенное урезание статов)
modifier_emperors_territory_debuff = class({})

function modifier_emperors_territory_debuff:IsHidden() return false end
function modifier_emperors_territory_debuff:IsPurgable() return false end

function modifier_emperors_territory_debuff:OnCreated()
    local ability = self:GetAbility()
    
    self.cast_point_step = ability:GetSpecialValueFor("cast_point_step") * 100
    self.ms_slow_step = ability:GetSpecialValueFor("ms_slow_step")
    self.as_slow_step = ability:GetSpecialValueFor("as_slow_step")
    self.miss_chance_step = ability:GetSpecialValueFor("miss_chance_step")
    self.damage_reduce_step = ability:GetSpecialValueFor("damage_reduce_step")
    self.hp_regen_step = ability:GetSpecialValueFor("hp_regen_step")
    self.radius = ability:GetSpecialValueFor("radius")
    
    if not IsServer() then return end
    
    self.think_interval = ability:GetSpecialValueFor("think_interval")
    if self.think_interval <= 0 then self.think_interval = 0.1 end
    
    self.drain_time_elapsed = 0
    self.max_drain_time = 5.0
    
    self:SetStackCount(1)
    self:StartIntervalThink(self.think_interval)
end

function modifier_emperors_territory_debuff:OnRefresh()
end

function modifier_emperors_territory_debuff:OnIntervalThink()
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    local parent = self:GetParent()
    
    if not caster or caster:IsNull() then return end
    -- Проверка: если цель не является героем, отменяем воровство
    if not parent or not parent:IsHero() then return end
    
    local is_zone = caster:HasModifier("modifier_akashi_zone_flow_active") or caster:HasModifier("modifier_kise_zone")
    local current_radius = is_zone and 99999 or self.radius
    
    local distance = (caster:GetAbsOrigin() - parent:GetAbsOrigin()):Length2D()
    
    -- ВОРОВСТВО: Только по героям внутри зоны
    if distance <= current_radius and self.drain_time_elapsed < self.max_drain_time then
        self:IncrementStackCount()
        self.drain_time_elapsed = self.drain_time_elapsed + self.think_interval
    end
end

function modifier_emperors_territory_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MISS_PERCENTAGE,
        MODIFIER_PROPERTY_DAMAGEOUT_PERCENTAGE,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,      
        MODIFIER_PROPERTY_FIXED_DAY_VISION,           
        MODIFIER_PROPERTY_FIXED_NIGHT_VISION,         
        MODIFIER_EVENT_ON_ABILITY_START,
    }
end

function modifier_emperors_territory_debuff:GetModifierPercentageCasttime() return -(self.cast_point_step * self:GetStackCount()) end
function modifier_emperors_territory_debuff:GetModifierMoveSpeedBonus_Percentage() return -(self.ms_slow_step * self:GetStackCount()) end
function modifier_emperors_territory_debuff:GetModifierAttackSpeedBonus_Constant() return -(self.as_slow_step * self:GetStackCount()) end
function modifier_emperors_territory_debuff:GetModifierMiss_Percentage() return (self.miss_chance_step * self:GetStackCount()) end
function modifier_emperors_territory_debuff:GetModifierDamageOutgoing_Percentage() return -(self.damage_reduce_step * self:GetStackCount()) end
function modifier_emperors_territory_debuff:GetModifierConstantHealthRegen() return -(self.hp_regen_step * self:GetStackCount()) end

function modifier_emperors_territory_debuff:GetFixedDayVision() return 200 end
function modifier_emperors_territory_debuff:GetFixedNightVision() return 200 end

-- ЛОГИКА ОТМЕНЫ СПЕЛЛОВ
function modifier_emperors_territory_debuff:OnAbilityStart(params)
    if not IsServer() then return end
    
    local parent = self:GetParent()
    local caster = self:GetCaster()
    
    if params.unit ~= parent or not parent:IsHero() then return end

    local ability = params.ability
    if not ability or ability:IsItem() then return end

    local passive = caster:FindModifierByName("modifier_eye_of_foresight_passive")
    if passive and passive.recorded_spells then
        local knowledge = passive.recorded_spells[ability:GetAbilityName()] or 0
        local threshold = self:GetAbility():GetSpecialValueFor("knowledge_threshold")
        
        if knowledge >= threshold then
            parent:Interrupt()
            ability:StartCooldown(ability:GetCooldown(ability:GetLevel()))
            
            EmitSoundOn("Hero_Silencer.GlobalSilence.Effect", parent)
            SendOverheadEventMessage(nil, OVERHEAD_ALERT_MANA_LOSS, parent, 0, nil)
            
            local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/track_target.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
            ParticleManager:ReleaseParticleIndex(pfx)
        end
    end
end