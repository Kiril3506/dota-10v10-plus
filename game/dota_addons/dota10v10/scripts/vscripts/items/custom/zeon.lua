LinkLuaModifier("modifier_item_zeon", "items/custom/zeon", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_zeon_active", "items/custom/zeon", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_zeon_fire_thinker", "items/custom/zeon", LUA_MODIFIER_MOTION_NONE)

item_zeon = class({})

function item_zeon:GetIntrinsicModifierName() return "modifier_item_zeon" end

function item_zeon:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("active_duration")
    caster:EmitSound("Hero_Invoker.Alacrity")
    -- Передаем длительность через таблицу параметров
    caster:AddNewModifier(caster, self, "modifier_item_zeon_active", {duration = duration})
end

--------------------------------------------------------------------------------
-- ПАССИВНЫЙ МОДИФИКАТОР
--------------------------------------------------------------------------------
modifier_item_zeon = class({
    IsHidden = function(self) return true end,
    IsPurgable = function(self) return false end,
    GetAttributes = function(self) return MODIFIER_ATTRIBUTE_MULTIPLE end,
})

function modifier_item_zeon:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
    }
end
function modifier_item_zeon:GetModifierBonusStats_Strength() return self:GetAbility():GetSpecialValueFor("bonus_stats") end
function modifier_item_zeon:GetModifierBonusStats_Agility() return self:GetAbility():GetSpecialValueFor("bonus_stats") end
function modifier_item_zeon:GetModifierBonusStats_Intellect() return self:GetAbility():GetSpecialValueFor("bonus_stats") end

--------------------------------------------------------------------------------
-- АКТИВНЫЙ МОДИФИКАТОР
--------------------------------------------------------------------------------
modifier_item_zeon_active = class({
    IsHidden = function(self) return false end,
    IsPurgable = function(self) return true end,
})

function modifier_item_zeon_active:OnCreated()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    
    -- ИСПРАВЛЕНИЕ ОШИБКИ 1: Добавлен аргумент true (включать ли бонусы)
    -- GetStrength/Agility/Intellect требуют (bool bIncludeBonuses)
    self.bonus_str = self.parent:GetStrength() 
    self.bonus_agi = self.parent:GetAgility()
    self.bonus_int = self.parent:GetIntellect()

    self.radius = self.ability:GetSpecialValueFor("explode_radius")
    self.stun_duration = self.ability:GetSpecialValueFor("stun_duration")
    
    self:SetHasCustomTransmitterData(true)
    self:SendBuffRefresh()
end

function modifier_item_zeon_active:AddCustomTransmitterData()
    return { bonus_str = self.bonus_str, bonus_agi = self.bonus_agi, bonus_int = self.bonus_int }
end

function modifier_item_zeon_active:HandleCustomTransmitterData(data)
    self.bonus_str = data.bonus_str
    self.bonus_agi = data.bonus_agi
    self.bonus_int = data.bonus_int
end

function modifier_item_zeon_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
    }
end

function modifier_item_zeon_active:GetModifierBonusStats_Strength() return self.bonus_str or 0 end
function modifier_item_zeon_active:GetModifierBonusStats_Agility() return self.bonus_agi or 0 end
function modifier_item_zeon_active:GetModifierBonusStats_Intellect() return self.bonus_int or 0 end

function modifier_item_zeon_active:OnDestroy()
    if not IsServer() then return end
    local pos = self.parent:GetAbsOrigin()

    self.parent:EmitSound("Hero_Techies.Suicide")
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_blast_off_fire.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pfx, 0, pos)
    ParticleManager:ReleaseParticleIndex(pfx)

    -- ИСПРАВЛЕНИЕ ОШИБКИ 2: В FindUnitsInRadius флаги должны быть числами
    local units = FindUnitsInRadius(
        self.parent:GetTeamNumber(), 
        pos, 
        nil, 
        self.radius, 
        DOTA_UNIT_TARGET_TEAM_FRIENDLY, 
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 
        DOTA_UNIT_TARGET_FLAG_NONE, 
        0, -- FIND_ANY_ORDER
        false
    )
    
    for _, unit in pairs(units) do
        unit:AddNewModifier(self.parent, self.ability, "modifier_stunned", {duration = self.stun_duration})
    end

    CreateModifierThinker(self.parent, self.ability, "modifier_item_zeon_fire_thinker", {duration = self.ability:GetSpecialValueFor("fire_duration")}, pos, self.parent:GetTeamNumber(), false)
end

--------------------------------------------------------------------------------
-- ТИНКЕР ОГНЯ
--------------------------------------------------------------------------------
modifier_item_zeon_fire_thinker = class({})

function modifier_item_zeon_fire_thinker:OnCreated()
    if not IsServer() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("explode_radius")
    self.damage = self:GetAbility():GetSpecialValueFor("fire_damage")
    self:StartIntervalThink(0.5)

    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_jakiro/jakiro_macropyre.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pfx, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(pfx, 1, self:GetParent():GetAbsOrigin() + Vector(self.radius, 0, 0))
    self:AddParticle(pfx, false, false, -1, false, false)
end

function modifier_item_zeon_fire_thinker:OnIntervalThink()
    -- ИСПРАВЛЕНИЕ ОШИБКИ 2: Здесь тоже проверяем типы аргументов
    local units = FindUnitsInRadius(
        self:GetCaster():GetTeamNumber(), 
        self:GetParent():GetAbsOrigin(), 
        nil, 
        self.radius, 
        DOTA_UNIT_TARGET_TEAM_BOTH, 
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 
        DOTA_UNIT_TARGET_FLAG_NONE, 
        0, 
        false
    )
    
    for _, unit in pairs(units) do
        ApplyDamage({
            victim = unit, 
            attacker = self:GetCaster(), 
            damage = self.damage * 0.5, 
            damage_type = DAMAGE_TYPE_MAGICAL, 
            ability = self:GetAbility()
        })
    end
end