LinkLuaModifier("modifier_frisk_encourage_buff", "abilities/frisk/frisk_encourage.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_frisk_encourage_debuff", "abilities/frisk/frisk_encourage.lua", LUA_MODIFIER_MOTION_NONE)

frisk_encourage = class({})

function frisk_encourage:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local duration = self:GetSpecialValueFor("duration")

    if target:GetTeamNumber() == caster:GetTeamNumber() then
        -- ЛОГИКА ДЛЯ СОЮЗНИКА
        target:EmitSound("Hero_OgreMagi.Bloodlust.Target")
        
        -- Снимаем дебаффы (Basic Dispel)
        target:Purge(false, true, false, false, false)
        
        target:AddNewModifier(caster, self, "modifier_frisk_encourage_buff", { duration = duration })
    else
        -- ЛОГИКА ДЛЯ ВРАГА
        if target:TriggerSpellAbsorb(self) then return end
        
        target:EmitSound("Hero_KeeperOfTheLight.BlindingLight")
        
        target:AddNewModifier(caster, self, "modifier_frisk_encourage_debuff", { 
            duration = duration * (1 - target:GetStatusResistance()) 
        })
    end
end

--------------------------------------------------------------------------------
-- Бафф для союзника
--------------------------------------------------------------------------------
modifier_frisk_encourage_buff = class({})

function modifier_frisk_encourage_buff:DeclareFunctions()
    return { MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT, MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_frisk_encourage_buff:GetModifierAttackSpeedBonus_Constant()
    return self:GetAbility():GetSpecialValueFor("ally_as_bonus")
end

function modifier_frisk_encourage_buff:GetModifierMoveSpeedBonus_Percentage()
    return 15 -- Фиксированный бонус скорости бега
end

function modifier_frisk_encourage_buff:GetEffectName()
    return "particles/units/heroes/hero_ogre_magi/ogre_magi_bloodlust_buff.vpcf"
end

--------------------------------------------------------------------------------
-- Дебафф для врага
--------------------------------------------------------------------------------
modifier_frisk_encourage_debuff = class({})

function modifier_frisk_encourage_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE, MODIFIER_PROPERTY_MISS_PERCENTAGE }
end

function modifier_frisk_encourage_debuff:GetModifierBaseDamageOutgoing_Percentage()
    return self:GetAbility():GetSpecialValueFor("enemy_damage_reduce")
end

function modifier_frisk_encourage_debuff:GetModifierMiss_Percentage()
    return self:GetAbility():GetSpecialValueFor("miss_chance")
end

function modifier_frisk_encourage_debuff:GetEffectName()
    return "particles/units/heroes/hero_keeper_of_the_light/kotl_blinding_light_debuff.vpcf"
end