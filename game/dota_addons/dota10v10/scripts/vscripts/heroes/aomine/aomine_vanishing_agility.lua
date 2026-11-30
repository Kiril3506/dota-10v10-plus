LinkLuaModifier("modifier_aomine_vanishing_agility", "heroes/aomine/aomine_vanishing_agility.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_aomine_vanishing_agility_buff", "heroes/aomine/aomine_vanishing_agility.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_aomine_vanishing_agility_zone_active", "heroes/aomine/aomine_vanishing_agility.lua", LUA_MODIFIER_MOTION_NONE)

aomine_vanishing_agility = class({})

function aomine_vanishing_agility:GetIntrinsicModifierName()
    return "modifier_aomine_vanishing_agility"
end

-- Доступно во время Потока Аомине ИЛИ Зоны Кисе
function aomine_vanishing_agility:CastFilterResult()
    local caster = self:GetCaster()
    if not (caster:HasModifier("modifier_aomine_the_zone_active") or caster:HasModifier("modifier_kise_zone")) then
        return UF_FAIL_CUSTOM
    end
    return UF_SUCCESS
end

function aomine_vanishing_agility:GetCustomCastError()
    return "Доступно только во время Потока или Зоны"
end

function aomine_vanishing_agility:OnSpellStart()
    local caster = self:GetCaster()
    caster:EmitSound("DOTA_Item.Butterfly")
    
    caster:AddNewModifier(caster, self, "modifier_aomine_vanishing_agility_zone_active", { duration = 5.0 })
end

function aomine_vanishing_agility:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(2, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
modifier_aomine_vanishing_agility_zone_active = class({})

function modifier_aomine_vanishing_agility_zone_active:IsHidden() return false end
function modifier_aomine_vanishing_agility_zone_active:IsPurgable() return true end
function modifier_aomine_vanishing_agility_zone_active:DeclareFunctions() return { MODIFIER_PROPERTY_EVASION_CONSTANT } end
function modifier_aomine_vanishing_agility_zone_active:GetModifierEvasion_Constant() return 40 end

--------------------------------------------------------------------------------
modifier_aomine_vanishing_agility = class({})
function modifier_aomine_vanishing_agility:IsHidden() return true end
function modifier_aomine_vanishing_agility:IsPurgable() return false end
function modifier_aomine_vanishing_agility:RemoveOnDeath() return false end
function modifier_aomine_vanishing_agility:DeclareFunctions() return { MODIFIER_PROPERTY_EVASION_CONSTANT, MODIFIER_EVENT_ON_ATTACK_LANDED } end

function modifier_aomine_vanishing_agility:GetModifierEvasion_Constant()
    local ability = self:GetAbility()
    if not ability or ability:GetLevel() <= 0 then return 0 end
    return ability:GetSpecialValueFor("evasion_chance")
end

function modifier_aomine_vanishing_agility:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target == self:GetParent() and params.target_evaded then
        local parent = self:GetParent()
        local ability = self:GetAbility()
        if ability then
            parent:AddNewModifier(parent, ability, "modifier_aomine_vanishing_agility_buff", { duration = ability:GetSpecialValueFor("duration") })
            parent:EmitSound("DOTA_Item.Butterfly")
            local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_phantom_lancer/phantom_lancer_doppelwalk_exit.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
            ParticleManager:ReleaseParticleIndex(pfx)
        end
    end
end

modifier_aomine_vanishing_agility_buff = class({})
function modifier_aomine_vanishing_agility_buff:IsHidden() return false end
function modifier_aomine_vanishing_agility_buff:IsPurgable() return true end
function modifier_aomine_vanishing_agility_buff:IsBuff() return true end
function modifier_aomine_vanishing_agility_buff:DeclareFunctions() return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE } end
function modifier_aomine_vanishing_agility_buff:GetModifierMoveSpeedBonus_Percentage()
    local ability = self:GetAbility()
    if not ability or ability:GetLevel() <= 0 then return 0 end
    return ability:GetSpecialValueFor("ms_bonus_pct")
end
function modifier_aomine_vanishing_agility_buff:GetEffectName() return "particles/units/heroes/hero_dark_seer/dark_seer_surge.vpcf" end