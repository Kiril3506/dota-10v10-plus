LinkLuaModifier( "modifier_ability_npc_dota_tower_basic", "abilities/ability_npc_dota_tower_basic.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_tower_basic = class({})

function ability_npc_dota_tower_basic:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_tower_basic:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_tower_basic"
end

modifier_ability_npc_dota_tower_basic = class({})
function modifier_ability_npc_dota_tower_basic:IsHidden() return true end
function modifier_ability_npc_dota_tower_basic:IsDebuff() return false end
function modifier_ability_npc_dota_tower_basic:IsPurgable() return false end
function modifier_ability_npc_dota_tower_basic:IsPurgeException() return false end
function modifier_ability_npc_dota_tower_basic:IsStunDebuff() return false end
function modifier_ability_npc_dota_tower_basic:RemoveOnDeath() return false end
function modifier_ability_npc_dota_tower_basic:DestroyOnExpire() return false end

function modifier_ability_npc_dota_tower_basic:OnCreated()
    if not IsServer() then return end
end

function modifier_ability_npc_dota_tower_basic:OnRefresh()
    if not IsServer() then return end
    self:GetParent():SetBaseDamageMin(170 + max(0,(self:GetAbility():GetLevel() - 1) * 82))
    self:GetParent():SetBaseDamageMax(174 + max(0,(self:GetAbility():GetLevel() - 1) * 82))
    self:GetParent():SetBaseMaxHealth(2500 + max(0,(self:GetAbility():GetLevel() - 1) * 700))
    self:GetParent():SetMaxHealth(2500 + max(0,(self:GetAbility():GetLevel() - 1) * 700))
    self:GetParent():SetHealth(2500 + max(0,(self:GetAbility():GetLevel() - 1) * 700))
    self:GetParent():SetPhysicalArmorBaseValue(16 + max(0,(self:GetAbility():GetLevel() - 1) * 4))
    if self:GetAbility():GetLevel() >= 2 then
        if not self:GetParent():HasAbility("backdoor_protection") then
            local abil = self:GetParent():AddAbility("backdoor_protection")
            abil:SetLevel(1)
        end
    end
end