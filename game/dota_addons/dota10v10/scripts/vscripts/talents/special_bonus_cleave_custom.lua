modifier_special_bonus_cleave_custom = class({
    IsHidden = function()
        return true
    end,
    IsPurgable = function()
        return false
    end,
    RemoveOnDeath = function()
        return false
    end,
    DeclareFunctions = function()
        return 
        {
            MODIFIER_EVENT_ON_ATTACK_LANDED
        }
    end,
    GetAttributes = function()
        return MODIFIER_ATTRIBUTE_PERMANENT
    end
})

function modifier_special_bonus_cleave_custom:OnCreated()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.value = self.ability:GetSpecialValueFor("value") / 100
end

function modifier_special_bonus_cleave_custom:OnAttackLanded(kv)
    if(not IsServer()) then
        return
    end
    if(kv.attacker ~= self.parent) then
        return
    end
    DoCleaveAttack(
        self.parent, 
        kv.target, 
        self.ability, 
        kv.original_damage * self.value, 
        150, 
        360, 
        700, 
        "particles/units/heroes/hero_sven/sven_spell_great_cleave.vpcf"
    )
end

modifier_special_bonus_cleave_custom_15 = class(modifier_special_bonus_cleave_custom)