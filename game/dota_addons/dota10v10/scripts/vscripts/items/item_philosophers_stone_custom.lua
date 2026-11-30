LinkLuaModifier("modifier_item_philosophers_stone_custom", "items/item_philosophers_stone_custom", LUA_MODIFIER_MOTION_NONE)

item_philosophers_stone_custom = class({})

function item_philosophers_stone_custom:GetIntrinsicModifierName()
    return "modifier_item_philosophers_stone_custom"
end

modifier_item_philosophers_stone_custom = class({})
function modifier_item_philosophers_stone_custom:IsPurgable() return false end
function modifier_item_philosophers_stone_custom:IsHidden() return true end
function modifier_item_philosophers_stone_custom:IsPurgeException() return false end
function modifier_item_philosophers_stone_custom:RemoveOnDeath() return false end
function modifier_item_philosophers_stone_custom:OnCreated()
    self.bonus_mana = self:GetAbility():GetSpecialValueFor("bonus_mana")
    self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
    self.bonus_gpm = self:GetAbility():GetSpecialValueFor("bonus_gpm") / 60
    if not IsServer() then return end
    self:StartIntervalThink(1)
end
function modifier_item_philosophers_stone_custom:OnIntervalThink()
    if not IsServer() then return end
    self:GetParent():ModifyGold(math.ceil(self.bonus_gpm), false, DOTA_ModifyXP_Outpost)
end

function modifier_item_philosophers_stone_custom:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_MANA_BONUS,
    }
end

function modifier_item_philosophers_stone_custom:GetModifierPreAttack_BonusDamage()
    return self.bonus_damage
end

function modifier_item_philosophers_stone_custom:GetModifierManaBonus()
    return self.bonus_mana
end