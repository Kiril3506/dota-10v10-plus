LinkLuaModifier( "modifier_naval_meeting_talent", "abilities/heroes/navalny.lua", LUA_MODIFIER_MOTION_NONE )

Naval_meeting = class({})

function Naval_meeting:Precache(context)
    PrecacheResource("model", "models/heroes/ursa/ursa.vmdl", context)
    PrecacheUnitByNameSync("npc_schoolboy_1", context)
    PrecacheUnitByNameSync("npc_schoolboy_2", context)
    PrecacheUnitByNameSync("npc_schoolboy_3", context)
    PrecacheUnitByNameSync("npc_schoolboy_4", context)
    local particle_list = 
    {
        "particles/units/heroes/hero_alchemist/alchemist_acid_spray.vpcf",
        "particles/units/heroes/hero_alchemist/alchemist_acid_spray_debuff.vpcf",
        "particles/units/heroes/hero_alchemist/alchemist_acid_spray_debuff.vpcf",
        "particles/units/heroes/hero_dragon_knight/dragon_knight_transform_red_spotlight.vpcf",
        "particles/econ/items/omniknight/omni_ti8_head/omniknight_repel_buff_ti8.vpcf",
        "particles/econ/items/bloodseeker/bloodseeker_eztzhok_weapon/bloodseeker_bloodrage_eztzhok.vpcf",
    }
    for _, particle_name in pairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function Naval_meeting:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function Naval_meeting:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function Naval_meeting:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local level = self:GetLevel()
    local count = self:GetSpecialValueFor('schoolboys_number') + self:GetCaster():FindTalentValue("special_bonus_birzha_navalny_1")
    caster:EmitSound("navalmit")

    local bonus_hp = caster:GetStrength() * 6
    local bonus_dmg = caster:GetStrength() * 0.75

    for i = 1, count do
        local schoolboy = CreateUnitByName("npc_schoolboy_"..level, caster:GetAbsOrigin() + RandomVector(300), true, caster, nil, caster:GetTeamNumber())
        schoolboy:SetOwner(caster)
        schoolboy:SetControllableByPlayer(caster:GetPlayerID(), true)
        FindClearSpaceForUnit(schoolboy, schoolboy:GetAbsOrigin(), true)
        schoolboy:SetBaseMaxHealth(schoolboy:GetMaxHealth() + bonus_hp)
        schoolboy:SetHealth(schoolboy:GetMaxHealth())
        schoolboy:SetBaseDamageMin(schoolboy:GetBaseDamageMin() + bonus_dmg)
        schoolboy:SetBaseDamageMax(schoolboy:GetBaseDamageMax() + bonus_dmg)
        schoolboy:AddNewModifier(caster, self, "modifier_kill", {duration = self:GetSpecialValueFor("schoolboys_duration")})
        if caster:HasTalent("special_bonus_birzha_navalny_5") then
            schoolboy:AddNewModifier(caster, self, "modifier_magic_immune", {})
        end
        if caster:HasTalent("special_bonus_birzha_navalny_8") then
            schoolboy:AddNewModifier(caster, self, "modifier_naval_meeting_talent", {})
        end
        if caster:HasTalent("special_bonus_birzha_navalny_6") then
            schoolboy:AddNewModifier(caster, self, "modifier_phased", {})
        end
    end
end

modifier_naval_meeting_talent = class({})

function modifier_naval_meeting_talent:IsPurgable()
    return false
end

function modifier_naval_meeting_talent:IsHidden()
    return true
end

function modifier_naval_meeting_talent:OnCreated()
    if not IsServer() then return end
    local mult = self:GetCaster():FindTalentValue("special_bonus_birzha_navalny_8")
    if mult <= 0 then mult = 3 end
    self:GetParent():SetBaseDamageMin(self:GetParent():GetBaseDamageMin() * mult)
    self:GetParent():SetBaseDamageMax(self:GetParent():GetBaseDamageMax() * mult)
    self:GetParent():SetBaseMaxHealth(self:GetParent():GetMaxHealth() * mult)
    self:GetParent():SetHealth(self:GetParent():GetMaxHealth())
end


LinkLuaModifier( "modifier_naval_acid_spray", "abilities/heroes/navalny.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_naval_acid_spray_debuff", "abilities/heroes/navalny.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_naval_acid_spray_ally", "abilities/heroes/navalny.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_naval_acid_spray_buff", "abilities/heroes/navalny.lua", LUA_MODIFIER_MOTION_NONE )

naval_acid_spray = class({})

function naval_acid_spray:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function naval_acid_spray:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function naval_acid_spray:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function naval_acid_spray:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function naval_acid_spray:OnSpellStart()
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local duration = self:GetSpecialValueFor( "duration" )

    CreateModifierThinker( caster, self, "modifier_naval_acid_spray", { duration = duration }, point, caster:GetTeamNumber(), false )
    if self:GetCaster():HasTalent("special_bonus_birzha_navalny_3") then
        CreateModifierThinker( caster, self, "modifier_naval_acid_spray_ally", { duration = duration }, point, caster:GetTeamNumber(), false )
    end
end

modifier_naval_acid_spray = class({})

function modifier_naval_acid_spray:IsPurgable()
    return false
end

function modifier_naval_acid_spray:OnCreated( kv )
    self.radius = self:GetAbility():GetSpecialValueFor( "radius" )
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle( "particles/units/heroes/hero_alchemist/alchemist_acid_spray.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControl( particle, 0, self:GetParent():GetOrigin() )
    ParticleManager:SetParticleControl( particle, 1, Vector( self.radius, 1, 1 ) )
    self:AddParticle(particle, false, false, -1, false, false )
    self:GetParent():EmitSound("Hero_Alchemist.AcidSpray")
end

modifier_naval_acid_spray_debuff = class({})

function modifier_naval_acid_spray_debuff:OnCreated( kv )
    local interval = self:GetAbility():GetSpecialValueFor( "tick_rate" )
    if interval <= 0 then interval = 0.5 end
    self.damage = self:GetAbility():GetSpecialValueFor( "damage" )
    self.armor = -self:GetAbility():GetSpecialValueFor( "armor_reduction" ) + self:GetCaster():FindTalentValue("special_bonus_birzha_navalny_2")
    self.blind_pct = self:GetAbility():GetSpecialValueFor( "blind_pct" )
    self.slow_pct = self:GetAbility():GetSpecialValueFor( "slow_pct" )

    if not IsServer() then return end
    self.damageTable = {
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.damage * interval,
        damage_type = self:GetAbility():GetAbilityDamageType(),
        ability = self:GetAbility(),
    }
    self:StartIntervalThink( interval )
end

function modifier_naval_acid_spray_debuff:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MISS_PERCENTAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }

    return funcs
end

function modifier_naval_acid_spray_debuff:GetModifierPhysicalArmorBonus()
    return self.armor
end

function modifier_naval_acid_spray_debuff:GetModifierMiss_Percentage()
    return self.blind_pct or 0
end

function modifier_naval_acid_spray_debuff:GetModifierMoveSpeedBonus_Percentage()
    return -(self.slow_pct or 0)
end

function modifier_naval_acid_spray_debuff:OnIntervalThink()
    if not IsServer() then return end
    self.damageTable.victim = self:GetParent()
    ApplyDamage( self.damageTable )
    self:GetParent():EmitSound("Hero_Alchemist.AcidSpray.Damage")
end

function modifier_naval_acid_spray:IsAura()
    return true
end

function modifier_naval_acid_spray:GetModifierAura()
    return "modifier_naval_acid_spray_debuff"
end

function modifier_naval_acid_spray:GetAuraRadius()
    return self.radius
end

function modifier_naval_acid_spray:GetAuraDuration()
    return 0.5
end

function modifier_naval_acid_spray:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_naval_acid_spray:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_naval_acid_spray:GetAuraSearchFlags()
    if self:GetCaster():HasTalent("special_bonus_birzha_navalny_4") then
        return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
    end
    return 0
end

function modifier_naval_acid_spray_debuff:GetEffectName()
    return "particles/units/heroes/hero_alchemist/alchemist_acid_spray_debuff.vpcf"
end

function modifier_naval_acid_spray_debuff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

modifier_naval_acid_spray_ally = class({})

function modifier_naval_acid_spray_ally:IsPurgable()
    return false
end

function modifier_naval_acid_spray_ally:OnCreated( kv )
    self.radius = self:GetAbility():GetSpecialValueFor( "radius" )
end

function modifier_naval_acid_spray_ally:IsAura()
    return true
end

function modifier_naval_acid_spray_ally:GetModifierAura()
    return "modifier_naval_acid_spray_buff"
end

function modifier_naval_acid_spray_ally:GetAuraRadius()
    return self.radius
end

function modifier_naval_acid_spray_ally:GetAuraDuration()
    return 0.5
end

function modifier_naval_acid_spray_ally:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_naval_acid_spray_ally:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_naval_acid_spray_ally:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_INVULNERABLE
end

modifier_naval_acid_spray_buff = class({})

function modifier_naval_acid_spray_buff:OnCreated( kv )
    self.armor = self:GetAbility():GetSpecialValueFor( "armor_reduction" )
    self.hp_regen = (self:GetAbility():GetSpecialValueFor( "armor_reduction" ) or 5) * 8
    self.movespeed = 25
end

function modifier_naval_acid_spray_buff:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }

    return funcs
end

function modifier_naval_acid_spray_buff:GetModifierPhysicalArmorBonus()
    return self.armor
end

function modifier_naval_acid_spray_buff:GetModifierConstantHealthRegen()
    return self.hp_regen
end

function modifier_naval_acid_spray_buff:GetModifierMoveSpeedBonus_Percentage()
    return self.movespeed
end

function modifier_naval_acid_spray_buff:GetEffectName()
    return "particles/units/heroes/hero_alchemist/alchemist_acid_spray_debuff.vpcf"
end

function modifier_naval_acid_spray_buff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

LinkLuaModifier( "modifier_Naval_Youtube", "abilities/heroes/navalny.lua", LUA_MODIFIER_MOTION_NONE )

Naval_Youtube = class({})

function Naval_Youtube:GetIntrinsicModifierName()
    return "modifier_Naval_Youtube"
end

function Naval_Youtube:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

modifier_Naval_Youtube = class({})

function modifier_Naval_Youtube:IsHidden()
    return false
end

function modifier_Naval_Youtube:IsPurgable() return false end

function modifier_Naval_Youtube:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
end

function modifier_Naval_Youtube:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
    return funcs
end

function modifier_Naval_Youtube:GetModifierBonusStats_Strength()
    if self:GetAbility() then
        return self:GetAbility():GetSpecialValueFor("bonus_stats_per_tier")
    end
    return 0
end

function modifier_Naval_Youtube:GetModifierAttackSpeedBonus_Constant()
    if self:GetAbility() then
        return (self:GetAbility():GetSpecialValueFor("bonus_stats_per_tier") or 0) * 1.5
    end
    return 0
end

function modifier_Naval_Youtube:OnDeath(params)
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() or caster:IsIllusion() then return end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() or ability:GetLevel() <= 0 then return end

    local attacker = params.attacker
    if attacker and (attacker == caster or (attacker:GetOwner() == caster and string.find(attacker:GetUnitName(), "npc_schoolboy"))) then
        local victim = params.unit
        if victim and victim ~= caster and victim:GetTeamNumber() ~= caster:GetTeamNumber() then
            local bonus_gold = ability:GetSpecialValueFor("bonus_gold_per_kill") or 100
            if victim:IsRealHero() then
                bonus_gold = bonus_gold * 4
            end
            if bonus_gold > 0 then
                caster:ModifyGold(bonus_gold, true, 0)
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, caster, bonus_gold, nil)
            end
        end
    end
end

function modifier_Naval_Youtube:OnIntervalThink()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() or caster:IsIllusion() then return end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() or ability:GetLevel() <= 0 then return end

    if ability:IsFullyCastable() then
        local money = ability:GetSpecialValueFor( "Gold_Tick" )
        if money > 0 then
            ability:UseResources(false, false, false, true)
            caster:ModifyGold( money, true, 0 )
            SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, caster, money, nil)
            caster:EmitSound("General.Coins")
            local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_dragon_knight/dragon_knight_transform_red_spotlight.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster) 
            ParticleManager:ReleaseParticleIndex(particle)
        end
    end
end


LinkLuaModifier( "modifier_naval_president", "abilities/heroes/navalny.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_naval_president_aghanim", "abilities/heroes/navalny.lua", LUA_MODIFIER_MOTION_NONE )

Naval_President = class({})

function Naval_President:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function Naval_President:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function Naval_President:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor( "duration" ) + self:GetCaster():FindTalentValue("special_bonus_birzha_navalny_7")

    caster:Purge(false, true, false, true, true)
    caster:AddNewModifier( caster, self, "modifier_naval_president", { duration = duration})
    if caster:HasScepter() then
        caster:AddNewModifier( caster, self, "modifier_naval_president_aghanim", { duration = duration})
    end
    caster:EmitSound("navalprez")

    local units = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, 2500, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC, 0, 0, false)
    for _, u in pairs(units) do
        if u:GetOwner() == caster and string.find(u:GetUnitName(), "npc_schoolboy") then
            u:AddNewModifier(caster, self, "modifier_naval_president", { duration = duration })
        end
    end
end

modifier_naval_president = class({})

function modifier_naval_president:OnCreated()
    self.bonus_damage = self:GetAbility():GetSpecialValueFor( "bonus_damage" )
    self.hp_regen = self:GetAbility():GetSpecialValueFor( "hp_regen" )
    self.hp_regen_pct = self:GetAbility():GetSpecialValueFor( "hp_regen_pct" )
    self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor( "bonus_attack_speed" )
    self.bonus_movespeed = self:GetAbility():GetSpecialValueFor( "bonus_movespeed" )
    self.status_resistance = self:GetAbility():GetSpecialValueFor( "status_resistance" )

    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle( "particles/econ/items/bloodseeker/bloodseeker_eztzhok_weapon/bloodseeker_bloodrage_eztzhok.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent() )
    self:AddParticle(particle, false, false, -1, false, false )
end

function modifier_naval_president:IsPurgable() return false end

function modifier_naval_president:OnDestroy()
    if not IsServer() then return end
    if self:GetParent() == self:GetCaster() then
        self:GetCaster():StopSound("navalprez")
    end
end

function modifier_naval_president:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MODEL_SCALE,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
    }

    return funcs
end

function modifier_naval_president:GetModifierModelScale()
    return 60
end

function modifier_naval_president:GetModifierConstantHealthRegen()
    return self.hp_regen or 0
end

function modifier_naval_president:GetModifierHealthRegenPercentage()
    return self.hp_regen_pct or 0
end

function modifier_naval_president:GetModifierAttackSpeedBonus_Constant()
    return self.bonus_attack_speed or 0
end

function modifier_naval_president:GetModifierPreAttack_BonusDamage()
    local str_bonus = 0
    if self:GetParent():IsHero() and self:GetParent().GetStrength then
        str_bonus = self:GetParent():GetStrength() * 1.0
    end
    return (self.bonus_damage or 0) + str_bonus
end

function modifier_naval_president:GetModifierMoveSpeedBonus_Constant()
    return self.bonus_movespeed or 0
end

function modifier_naval_president:GetModifierStatusResistanceStacking()
    return self.status_resistance or 0
end

modifier_naval_president_aghanim = class({})

function modifier_naval_president_aghanim:IsPurgable() return false end
function modifier_naval_president_aghanim:IsHidden() return false end

function modifier_naval_president_aghanim:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle( "particles/econ/items/omniknight/omni_ti8_head/omniknight_repel_buff_ti8.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    self:AddParticle(particle, false, false, -1, false, false )
end

function modifier_naval_president_aghanim:CheckState()
    return {
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
        [MODIFIER_STATE_DEBUFF_IMMUNE] = true,
    }
end

function modifier_naval_president_aghanim:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
    }
end

function modifier_naval_president_aghanim:GetModifierMagicalResistanceBonus()
    return 30
end
