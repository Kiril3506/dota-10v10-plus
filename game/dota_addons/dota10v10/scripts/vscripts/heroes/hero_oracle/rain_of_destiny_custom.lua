LinkLuaModifier("modifier_oracle_rain_of_destiny_custom", "heroes/hero_oracle/rain_of_destiny_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_oracle_rain_of_destiny_custom_buff", "heroes/hero_oracle/rain_of_destiny_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_oracle_rain_of_destiny_custom_debuff", "heroes/hero_oracle/rain_of_destiny_custom", LUA_MODIFIER_MOTION_NONE)

oracle_rain_of_destiny_custom = class({})

-- Кэширование ресурсов (чтобы работало, даже если Оракла нет в катке)
function oracle_rain_of_destiny_custom:Precache(context)
    -- Используйте путь к вашему кастомному партиклу или оригинальному
    PrecacheResource("particle", "particles/custom/units/heroes/oracle/oracle_rain_of_destiny_custom.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_oracle.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_keeper_of_the_light.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_ancient_apparition.vsndevts", context)
end

function oracle_rain_of_destiny_custom:GetIntrinsicModifierName()
    return "modifier_oracle_rain_of_destiny_custom"
end

function oracle_rain_of_destiny_custom:OnToggle()
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    
    if self:GetToggleState() then
        EmitSoundOn("Hero_KeeperOfTheLight.Illuminate.Charge", caster)
    else
        StopSoundOn("Hero_KeeperOfTheLight.Illuminate.Charge", caster)
    end
end

function oracle_rain_of_destiny_custom:GetCastRange()
    return self:GetSpecialValueFor("radius") + self:GetBonusRadius()
end

-- Таланты
function oracle_rain_of_destiny_custom:GetBonusRadius()
    local radius_talent = self:GetCaster():FindAbilityByName("special_bonus_unique_oracle_2")
    return radius_talent and radius_talent:GetLevel() > 0 and 200 or 0
end

function oracle_rain_of_destiny_custom:GetBonusSpellDamage()
    local spell_damage_talent = self:GetCaster():FindAbilityByName("special_bonus_unique_oracle_7")
    return spell_damage_talent and spell_damage_talent:GetLevel() > 0 and 40 or 0
end

--------------------------------------------------------------------------------
-- ГЛАВНЫЙ МОДИФИКАТОР (АУРА + ВИЗУАЛ)
--------------------------------------------------------------------------------
modifier_oracle_rain_of_destiny_custom = class({})

function modifier_oracle_rain_of_destiny_custom:IsHidden() return true end
function modifier_oracle_rain_of_destiny_custom:IsPurgable() return false end
function modifier_oracle_rain_of_destiny_custom:IsAura() return true end

function modifier_oracle_rain_of_destiny_custom:OnCreated()
    self.ability = self:GetAbility()
    self.caster = self:GetCaster()
    
    if not self.ability then return end

    -- Инициализируем радиус
    self:UpdateRadius()
    
    if not IsServer() then return end
    
    -- Создаем частицу с привязкой к герою (FOLLOW)
    self.pfx = ParticleManager:CreateParticle("particles/custom/units/heroes/oracle/oracle_rain_of_destiny_custom.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.caster)
    
    -- CP0: Центр эффекта (привязываем к точке коллизии героя)
    ParticleManager:SetParticleControlEnt(self.pfx, 0, self.caster, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self.caster:GetAbsOrigin(), true)
    
    -- CP1: Радиус. В оригинальном Rain of Destiny именно CP1 отвечает за визуальный размер области
    ParticleManager:SetParticleControl(self.pfx, 1, Vector(self.radius, 0, 0))
    
    EmitSoundOn("Hero_Ancient_Apparition.IceBlastRelease.Tick", self.caster)
end

function modifier_oracle_rain_of_destiny_custom:UpdateRadius()
    if self.ability then
        self.radius = self.ability:GetSpecialValueFor("radius") + self.ability:GetBonusRadius()
    end
end

function modifier_oracle_rain_of_destiny_custom:OnRefresh()
    self:UpdateRadius()
    
    if IsServer() and self.pfx then
        -- Обновляем CP1 при прокачке уровня скилла или таланта, чтобы партикл вырос
        ParticleManager:SetParticleControl(self.pfx, 1, Vector(self.radius, 0, 0))
    end
end

function modifier_oracle_rain_of_destiny_custom:GetAuraRadius()
    return self.radius
end

function modifier_oracle_rain_of_destiny_custom:GetAuraSearchTeam()
    if self.ability:GetToggleState() then
        return DOTA_UNIT_TARGET_TEAM_ENEMY
    else
        return DOTA_UNIT_TARGET_TEAM_FRIENDLY
    end
end

function modifier_oracle_rain_of_destiny_custom:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_oracle_rain_of_destiny_custom:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_NONE
end

function modifier_oracle_rain_of_destiny_custom:GetModifierAura()
    if self.ability:GetToggleState() then
        return "modifier_oracle_rain_of_destiny_custom_debuff"
    else
        return "modifier_oracle_rain_of_destiny_custom_buff"
    end
end

function modifier_oracle_rain_of_destiny_custom:OnDestroy()
    if not IsServer() then return end
    if self.pfx then
        ParticleManager:DestroyParticle(self.pfx, false)
        ParticleManager:ReleaseParticleIndex(self.pfx)
    end
    StopSoundOn("Hero_Ancient_Apparition.IceBlastRelease.Tick", self.caster)
    StopSoundOn("Hero_KeeperOfTheLight.Illuminate.Charge", self.caster)
end

function modifier_oracle_rain_of_destiny_custom:UpdateParticle()
    if not IsServer() then return end
    if (self.pfx) then
        ParticleManager:ClearParticle(self.pfx)
        self.pfx = ParticleManager:CreateParticle("particles/custom/units/heroes/oracle/oracle_rain_of_destiny_custom.vpcf", PATTACH_WORLDORIGIN, self.caster)
        ParticleManager:SetParticleControl(self.pfx, 0, self.caster:GetAbsOrigin())
        ParticleManager:SetParticleControl(self.pfx, 1, Vector(self.radius, self.radius, self.radius))
        self:AddParticle(self.pfx, false, false, -1, false, false)
    end
end

--------------------------------------------------------------------------------
-- БАФФ (без изменений)
--------------------------------------------------------------------------------
modifier_oracle_rain_of_destiny_custom_buff = class({})

function modifier_oracle_rain_of_destiny_custom_buff:IsHidden() return false end
function modifier_oracle_rain_of_destiny_custom_buff:IsPurgable() return true end
function modifier_oracle_rain_of_destiny_custom_buff:IsDebuff() return false end

function modifier_oracle_rain_of_destiny_custom_buff:OnCreated()
    self.ability = self:GetAbility()
    if not self.ability then return end
    
    self.heal_per_sec_pct = self.ability:GetSpecialValueFor("heal_per_sec_pct")
    self.ally_heal_amp_pct = self.ability:GetSpecialValueFor("ally_heal_amp_pct")
    self.ally_all_stats_bonus = self.ability:GetSpecialValueFor("ally_all_stats_bonus")
    self.ally_damage_bonus_pct = self.ability:GetSpecialValueFor("ally_damage_bonus_pct")
    self.ally_spell_amp_bonus_pct = self.ability:GetSpecialValueFor("ally_spell_amp_bonus_pct")
    
    if not IsServer() then return end
    
    self:ApplyHeal()
    self:StartIntervalThink(1.0)
end

function modifier_oracle_rain_of_destiny_custom_buff:OnRefresh()
    self:OnCreated()
end

function modifier_oracle_rain_of_destiny_custom_buff:OnIntervalThink()
    if not IsServer() then return end
    self:ApplyHeal()
end

function modifier_oracle_rain_of_destiny_custom_buff:ApplyHeal()
    if not self.ability then return end
    local heal_amount = self:GetParent():GetMaxHealth() * self.heal_per_sec_pct / 100
    self:GetParent():Heal(heal_amount, self.ability)
end

function modifier_oracle_rain_of_destiny_custom_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
        MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE
    }
end

function modifier_oracle_rain_of_destiny_custom_buff:GetModifierBonusStats_Strength() return self.ally_all_stats_bonus or 0 end
function modifier_oracle_rain_of_destiny_custom_buff:GetModifierBonusStats_Agility() return self.ally_all_stats_bonus or 0 end
function modifier_oracle_rain_of_destiny_custom_buff:GetModifierBonusStats_Intellect() return self.ally_all_stats_bonus or 0 end
function modifier_oracle_rain_of_destiny_custom_buff:GetModifierBaseDamageOutgoing_Percentage() return self.ally_damage_bonus_pct or 0 end
function modifier_oracle_rain_of_destiny_custom_buff:GetModifierSpellAmplify_Percentage() return self.ally_spell_amp_bonus_pct or 0 end
function modifier_oracle_rain_of_destiny_custom_buff:GetModifierHealAmplify_PercentageTarget() return self.ally_heal_amp_pct or 0 end
function modifier_oracle_rain_of_destiny_custom_buff:GetModifierHPRegenAmplify_Percentage() return self.ally_heal_amp_pct or 0 end

--------------------------------------------------------------------------------
-- ДЕБАФФ (без изменений)
--------------------------------------------------------------------------------
modifier_oracle_rain_of_destiny_custom_debuff = class({})

function modifier_oracle_rain_of_destiny_custom_debuff:IsHidden() return false end
function modifier_oracle_rain_of_destiny_custom_debuff:IsPurgable() return true end
function modifier_oracle_rain_of_destiny_custom_debuff:IsDebuff() return true end

function modifier_oracle_rain_of_destiny_custom_debuff:OnCreated()
    self.ability = self:GetAbility()
    if not self.ability then return end
    
    self.damage_per_sec = self.ability:GetSpecialValueFor("damage_per_sec")
    self.enemy_heal_amp_pct = self.ability:GetSpecialValueFor("enemy_heal_amp_pct")
    self.enemy_damage_red_pct = self.ability:GetSpecialValueFor("enemy_damage_red_pct")
    self.enemy_as_slow_pct = self.ability:GetSpecialValueFor("enemy_as_slow_pct")
    self.bonus_spell_damage = self.ability:GetBonusSpellDamage()
    
    if not IsServer() then return end
    
    self:ApplyDamage()
    self:StartIntervalThink(1.0)
end

function modifier_oracle_rain_of_destiny_custom_debuff:OnRefresh()
    self:OnCreated()
end

function modifier_oracle_rain_of_destiny_custom_debuff:OnIntervalThink()
    if not IsServer() then return end
    self:ApplyDamage()
end

function modifier_oracle_rain_of_destiny_custom_debuff:ApplyDamage()
    if not self.ability then return end
    local total_damage = self.damage_per_sec
    if self.bonus_spell_damage > 0 then
        total_damage = total_damage * (1 + self.bonus_spell_damage / 100)
    end
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        ability = self.ability,
        damage = total_damage,
        damage_type = DAMAGE_TYPE_MAGICAL
    })
end

function modifier_oracle_rain_of_destiny_custom_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
        MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
    }
end

function modifier_oracle_rain_of_destiny_custom_debuff:GetModifierHealAmplify_PercentageTarget() return self.enemy_heal_amp_pct or 0 end
function modifier_oracle_rain_of_destiny_custom_debuff:GetModifierHPRegenAmplify_Percentage() return self.enemy_heal_amp_pct or 0 end
function modifier_oracle_rain_of_destiny_custom_debuff:GetModifierDamageOutgoing_Percentage() return self.enemy_damage_red_pct or 0 end
function modifier_oracle_rain_of_destiny_custom_debuff:GetModifierAttackSpeedBonus_Constant() return self.enemy_as_slow_pct or 0 end