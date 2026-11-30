LinkLuaModifier("modifier_golovach_q_debuff", "abilities/heroes/golovach/golovach_q.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_birzha_stunned", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE)

golovach_q = class({})

function golovach_q:Precache(context)
    PrecacheResource("particle", "particles/golovach/golovach_q.vpcf", context)
end

function golovach_q:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function golovach_q:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function golovach_q:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function golovach_q:GetCastPoint()
    local caster = self:GetCaster()
    if caster:HasModifier("modifier_golovach_r") then
        return 0
    end
end

function golovach_q:GetAOERadius()
    if self:GetCaster():HasShard() then
        return self:GetSpecialValueFor("shard_radius")
    end
    return 0
end

function golovach_q:GetBehavior()
    local behavior = DOTA_ABILITY_BEHAVIOR_UNIT_TARGET
    if self:GetCaster():HasShard() then
        behavior = DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_AOE
    end
    return behavior
end

function golovach_q:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if target:TriggerSpellAbsorb(self) then return end
    local duration = self:GetSpecialValueFor("duration")
    target:AddNewModifier(caster, self, "modifier_golovach_q_debuff", {duration = duration})
    if self:GetCaster():HasShard() then
        local shard_radius = self:GetSpecialValueFor("shard_radius")
        local enemies = FindUnitsInRadius(caster:GetTeamNumber(), target:GetAbsOrigin(), nil, shard_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
        for _, enemy in pairs(enemies) do
            if enemy ~= target then
                if not enemy:TriggerSpellAbsorb(self) then
                    enemy:AddNewModifier(caster, self, "modifier_golovach_q_debuff", {duration = duration})
                end
            end
        end
    end
end

modifier_golovach_q_debuff = class({})
function modifier_golovach_q_debuff:IsHidden() return false end
function modifier_golovach_q_debuff:IsDebuff() return true end 
function modifier_golovach_q_debuff:IsStunDebuff() return false end
function modifier_golovach_q_debuff:IsPurgable() return true end

function modifier_golovach_q_debuff:OnCreated()
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.stun_duration = self:GetAbility():GetSpecialValueFor("stun_duration")
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.interval = self:GetAbility():GetSpecialValueFor("interval")
    self:StartIntervalThink(self.interval)
    self:OnIntervalThink()
    EmitSoundOn("golovach_q", self.parent)
end

function modifier_golovach_q_debuff:OnRefresh()
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.stun_duration = self:GetAbility():GetSpecialValueFor("stun_duration")
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.interval = self:GetAbility():GetSpecialValueFor("interval")
end

function modifier_golovach_q_debuff:OnIntervalThink()
    if not IsServer() then return end
    local damageTable = {
        victim = self.parent,
        attacker = self.caster,
        damage = self.damage,
        damage_type = self:GetAbility():GetAbilityDamageType(),
        ability = self:GetAbility()
    }
    ApplyDamage(damageTable)
    self.parent:AddNewModifier(self.caster, self:GetAbility(), "modifier_birzha_stunned", {duration = self.stun_duration})
    EmitSoundOn("golovach_q_gaga", self.caster)
end

function modifier_golovach_q_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
    }
end

function modifier_golovach_q_debuff:GetModifierPhysicalArmorBonus()
    return self:GetAbility():GetSpecialValueFor("armor_reduction")
end

function modifier_golovach_q_debuff:GetEffectName()
    return "particles/golovach/golovach_q.vpcf"
end
