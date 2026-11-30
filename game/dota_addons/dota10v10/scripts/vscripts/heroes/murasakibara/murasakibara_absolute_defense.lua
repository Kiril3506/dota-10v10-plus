LinkLuaModifier("modifier_murasakibara_absolute_defense", "heroes/murasakibara/murasakibara_absolute_defense.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_murasakibara_absolute_defense_ally_emitter", "heroes/murasakibara/murasakibara_absolute_defense.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_murasakibara_absolute_defense_aura_ally", "heroes/murasakibara/murasakibara_absolute_defense.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_murasakibara_absolute_defense_aura_enemy", "heroes/murasakibara/murasakibara_absolute_defense.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_murasakibara_absolute_defense_shard_active", "heroes/murasakibara/murasakibara_absolute_defense.lua", LUA_MODIFIER_MOTION_NONE)

murasakibara_absolute_defense = class({})

function murasakibara_absolute_defense:GetIntrinsicModifierName()
    return "modifier_murasakibara_absolute_defense"
end

function murasakibara_absolute_defense:GetBehavior()
    if self:GetCaster():HasModifier("modifier_item_aghanims_shard") then
        return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IMMEDIATE + DOTA_ABILITY_BEHAVIOR_IGNORE_PSEUDO_QUEUE
    end
    return DOTA_ABILITY_BEHAVIOR_PASSIVE
end

function murasakibara_absolute_defense:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("shard_duration")
    
    caster:AddNewModifier(caster, self, "modifier_murasakibara_absolute_defense_shard_active", {duration = duration})
    caster:EmitSound("Item.LotusOrb.Target")
end

function murasakibara_absolute_defense:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(2, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
modifier_murasakibara_absolute_defense = class({})

function modifier_murasakibara_absolute_defense:IsHidden() return true end

function modifier_murasakibara_absolute_defense:OnCreated()
    self.caster = self:GetCaster()
    self.ability = self:GetAbility()
    
    if IsServer() then
        self.caster:AddNewModifier(self.caster, self.ability, "modifier_murasakibara_absolute_defense_ally_emitter", {})
    end
end

function modifier_murasakibara_absolute_defense:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT
    }
end

function modifier_murasakibara_absolute_defense:GetModifierConstantHealthRegen()
    return self.ability:GetSpecialValueFor("health_regen")
end

function modifier_murasakibara_absolute_defense:GetModifierConstantMoveSpeedBonus()
    if self.caster:HasModifier("modifier_zone_flow") or self.caster:HasModifier("modifier_kise_zone") then
        return self.ability:GetSpecialValueFor("move_speed_bonus")
    end
    return 0
end

function modifier_murasakibara_absolute_defense:IsAura() return true end
function modifier_murasakibara_absolute_defense:GetModifierAura() return "modifier_murasakibara_absolute_defense_aura_enemy" end
function modifier_murasakibara_absolute_defense:GetAuraRadius() return self.ability:GetSpecialValueFor("radius") end
function modifier_murasakibara_absolute_defense:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_murasakibara_absolute_defense:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end

--------------------------------------------------------------------------------
modifier_murasakibara_absolute_defense_ally_emitter = class({})

function modifier_murasakibara_absolute_defense_ally_emitter:IsHidden() return true end
function modifier_murasakibara_absolute_defense_ally_emitter:IsAura() return true end
function modifier_murasakibara_absolute_defense_ally_emitter:GetModifierAura() return "modifier_murasakibara_absolute_defense_aura_ally" end
function modifier_murasakibara_absolute_defense_ally_emitter:GetAuraRadius() return self:GetAbility():GetSpecialValueFor("radius") end
function modifier_murasakibara_absolute_defense_ally_emitter:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_murasakibara_absolute_defense_ally_emitter:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_murasakibara_absolute_defense_ally_emitter:GetAuraEntityReject(target)
    return target == self:GetCaster()
end

--------------------------------------------------------------------------------
modifier_murasakibara_absolute_defense_aura_ally = class({})

function modifier_murasakibara_absolute_defense_aura_ally:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_murasakibara_absolute_defense_aura_ally:GetModifierIncomingDamage_Percentage(params)
    local caster = self:GetCaster()
    local has_shard = caster:HasModifier("modifier_murasakibara_absolute_defense_shard_active")
    local in_zone = caster:HasModifier("modifier_zone_flow") or caster:HasModifier("modifier_kise_zone")
    
    if caster:PassivesDisabled() and not has_shard then return 0 end
    if in_zone and not has_shard then return 0 end
    if bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS then return 0 end

    local pct = self:GetAbility():GetSpecialValueFor("damage_redirection")
    if has_shard then pct = 100 end

    return -pct
end

function modifier_murasakibara_absolute_defense_aura_ally:OnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end

    local caster = self:GetCaster()
    local has_shard = caster:HasModifier("modifier_murasakibara_absolute_defense_shard_active")
    local in_zone = caster:HasModifier("modifier_zone_flow") or caster:HasModifier("modifier_kise_zone")
    
    if caster:PassivesDisabled() and not has_shard then return end
    if in_zone and not has_shard then return end
    if bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS then return end

    local pct = self:GetAbility():GetSpecialValueFor("damage_redirection") / 100
    if has_shard then pct = 1.0 end

    local redirected_damage = params.original_damage * pct

    if redirected_damage > 0 then
        ApplyDamage({
            victim = caster,
            attacker = params.attacker,
            damage = redirected_damage,
            damage_type = params.damage_type,
            damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
            ability = self:GetAbility()
        })
    end
end

--------------------------------------------------------------------------------
modifier_murasakibara_absolute_defense_aura_enemy = class({})

function modifier_murasakibara_absolute_defense_aura_enemy:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_murasakibara_absolute_defense_aura_enemy:GetModifierAttackSpeedBonus_Constant()
    return self:GetAbility():GetSpecialValueFor("attack_speed_slow") * -1
end

function modifier_murasakibara_absolute_defense_aura_enemy:GetModifierPhysicalArmorBonus()
    if self:GetCaster():HasModifier("modifier_zone_flow") or self:GetCaster():HasModifier("modifier_kise_zone") then
        return self:GetAbility():GetSpecialValueFor("armor_reduction") * -1
    end
    return 0
end

--------------------------------------------------------------------------------
modifier_murasakibara_absolute_defense_shard_active = class({})

function modifier_murasakibara_absolute_defense_shard_active:IsHidden() return false end
function modifier_murasakibara_absolute_defense_shard_active:IsPurgable() return false end
function modifier_murasakibara_absolute_defense_shard_active:GetTexture() return "murasakibara/absolute_defense" end