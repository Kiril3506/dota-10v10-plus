io_overcharge_custom = class({})
LinkLuaModifier("modifier_io_overcharge_custom", "abilities/io_overcharge_custom.lua", LUA_MODIFIER_MOTION_NONE)

function io_overcharge_custom:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")

    caster:AddNewModifier(caster, self, "modifier_io_overcharge_custom", {duration = duration})

    local allies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, 1800, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, ally in pairs(allies) do
        if ally ~= caster and (ally:HasModifier("modifier_wisp_tether") or ally:HasModifier("modifier_wisp_tether_haste")) then
            ally:AddNewModifier(caster, self, "modifier_io_overcharge_custom", {duration = duration})
        end
    end

    caster:EmitSound("Hero_Wisp.Overcharge")
end

modifier_io_overcharge_custom = class({})

function modifier_io_overcharge_custom:IsHidden() return false end
function modifier_io_overcharge_custom:IsPurgable() return false end

function modifier_io_overcharge_custom:OnCreated()
    local ability = self:GetAbility()
    self.status_res = ability:GetSpecialValueFor("status_resistance")
    self.transfer_pct = ability:GetSpecialValueFor("damage_transfer_pct")
    self.hp_regen_pct = ability:GetSpecialValueFor("hp_regen")
    
    if IsServer() then
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_wisp/wisp_overcharge.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        self:AddParticle(pfx, false, false, -1, false, false)
    end
end

function modifier_io_overcharge_custom:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
    }
end

-- Индивидуальный реген: берем % от макс. ХП того, на ком висит бафф
function modifier_io_overcharge_custom:GetModifierConstantHealthRegen()
    local parent = self:GetParent()
    return parent:GetMaxHealth() * (self.hp_regen_pct / 100)
end

function modifier_io_overcharge_custom:GetModifierStatusResistanceStacking()
    return self.status_res
end

function modifier_io_overcharge_custom:GetModifierIncomingDamage_Percentage(params)
    if IsServer() then
        local parent = self:GetParent()
        local caster = self:GetCaster()
        if parent ~= caster and caster:IsAlive() then
            local damage_to_transfer = params.damage * (self.transfer_pct / 100)
            ApplyDamage({
                victim = caster,
                attacker = params.attacker,
                damage = damage_to_transfer,
                damage_type = DAMAGE_TYPE_PURE,
                ability = self:GetAbility(),
                damage_flags = DOTA_DAMAGE_FLAG_HPLOSS + DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
            })
            return -self.transfer_pct
        end
    end
    return 0
end