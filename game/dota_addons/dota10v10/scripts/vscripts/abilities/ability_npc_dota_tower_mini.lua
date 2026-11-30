LinkLuaModifier( "modifier_ability_npc_dota_tower_mini", "abilities/ability_npc_dota_tower_mini.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_tower_mini = class({})

function ability_npc_dota_tower_mini:OnUpgrade()
    self:GetCaster():StartGesture(ACT_DOTA_IDLE)
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_tower_mini:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_tower_mini"
end

modifier_ability_npc_dota_tower_mini = class({})
function modifier_ability_npc_dota_tower_mini:IsHidden() return true end
function modifier_ability_npc_dota_tower_mini:IsDebuff() return false end
function modifier_ability_npc_dota_tower_mini:IsPurgable() return false end
function modifier_ability_npc_dota_tower_mini:IsPurgeException() return false end
function modifier_ability_npc_dota_tower_mini:IsStunDebuff() return false end
function modifier_ability_npc_dota_tower_mini:RemoveOnDeath() return false end
function modifier_ability_npc_dota_tower_mini:DestroyOnExpire() return false end

function modifier_ability_npc_dota_tower_mini:OnCreated()
    if not IsServer() then return end
end

function modifier_ability_npc_dota_tower_mini:OnRefresh()
    if not IsServer() then return end
    self:GetParent():SetBaseDamageMin(44 + max(0,(self:GetAbility():GetLevel() - 1) * 41))
    self:GetParent():SetBaseDamageMax(46 + max(0,(self:GetAbility():GetLevel() - 1) * 41))
    self:GetParent():SetBaseMaxHealth(900 + max(0,(self:GetAbility():GetLevel() - 1) * 350))
    self:GetParent():SetMaxHealth(900 + max(0,(self:GetAbility():GetLevel() - 1) * 350))
    self:GetParent():SetHealth(900 + max(0,(self:GetAbility():GetLevel() - 1) * 350))
    self:GetParent():SetPhysicalArmorBaseValue(6 + max(0,(self:GetAbility():GetLevel() - 1) * 2))
    if self:GetAbility():GetLevel() >= 2 then
        if not self:GetParent():HasAbility("backdoor_protection") then
            local abil = self:GetParent():AddAbility("backdoor_protection")
            abil:SetLevel(1)
        end
    end
end