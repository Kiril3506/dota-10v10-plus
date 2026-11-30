LinkLuaModifier( "modifier_ability_lotus_pool_custom_old", "abilities/ability_lotus_pool_custom_old.lua", LUA_MODIFIER_MOTION_NONE )

ability_lotus_pool_custom_old = class({})

function ability_lotus_pool_custom_old:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_lotus_pool_custom_old:GetIntrinsicModifierName()
	return "modifier_ability_lotus_pool_custom_old"
end

modifier_ability_lotus_pool_custom_old = class({})
function modifier_ability_lotus_pool_custom_old:IsHidden() return true end
function modifier_ability_lotus_pool_custom_old:IsDebuff() return false end
function modifier_ability_lotus_pool_custom_old:IsPurgable() return false end
function modifier_ability_lotus_pool_custom_old:IsPurgeException() return false end
function modifier_ability_lotus_pool_custom_old:IsStunDebuff() return false end
function modifier_ability_lotus_pool_custom_old:RemoveOnDeath() return false end
function modifier_ability_lotus_pool_custom_old:DestroyOnExpire() return false end

function modifier_ability_lotus_pool_custom_old:OnCreated()
    if not IsServer() then return end
    self:GetParent():StartGesture(ACT_DOTA_IDLE)
    self.spawn_time = {120, 60, 40}
    if IsInToolsMode() then
        self.spawn_time = {5, 5, 5}
    end
    self.lotus_count = 0
    self:StartIntervalThink(self.spawn_time[self:GetAbility():GetLevel()])
end

function modifier_ability_lotus_pool_custom_old:OnRefresh()
    if not IsServer() then return end
    self:StartIntervalThink(self.spawn_time[self:GetAbility():GetLevel()])
end

function modifier_ability_lotus_pool_custom_old:OnIntervalThink()
    self.lotus_count = min(6, self.lotus_count + 1)
    
    for i=1,6 do
        if i <= self.lotus_count then
            self:GetParent():SetBodygroupByName("mango"..i, 1)
        else
            self:GetParent():SetBodygroupByName("mango"..i, 0)
        end
    end
    if self.lotus_count >= 6 then
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "ShowNotification", {
            building_name = self:GetParent():GetUnitName(),
            text = "Создано максимальное количество лотосов",
        })
        self:StartIntervalThink(-1)
    end
end