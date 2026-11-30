LinkLuaModifier( "modifier_ability_npc_dota_building_courriers_upgrade", "abilities/ability_npc_dota_building_courriers_upgrade.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_building_courriers_upgrade = class({})

function ability_npc_dota_building_courriers_upgrade:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_building_courriers_upgrade:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_building_courriers_upgrade"
end

modifier_ability_npc_dota_building_courriers_upgrade = class({})
function modifier_ability_npc_dota_building_courriers_upgrade:IsHidden() return true end
function modifier_ability_npc_dota_building_courriers_upgrade:IsDebuff() return false end
function modifier_ability_npc_dota_building_courriers_upgrade:IsPurgable() return false end
function modifier_ability_npc_dota_building_courriers_upgrade:IsPurgeException() return false end
function modifier_ability_npc_dota_building_courriers_upgrade:IsStunDebuff() return false end
function modifier_ability_npc_dota_building_courriers_upgrade:RemoveOnDeath() return true end
function modifier_ability_npc_dota_building_courriers_upgrade:DestroyOnExpire() return true end

function modifier_ability_npc_dota_building_courriers_upgrade:OnCreated()
    if not IsServer() then return end
    CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "ShowNotification", {
        building_name = self:GetParent():GetUnitName(),
        text = "Курьеры были улучшены",
    })
    for _,unit in pairs(Entities:FindAllByClassname("npc_dota_courier")) do
        if unit:GetTeamNumber() == self:GetParent():GetTeamNumber() then
            Timers:CreateTimer(FrameTime(),function()
                if unit:IsAlive() then
                    unit:AddNewModifier(unit, nil, "modifier_turbo_courier_haste", {})
                    unit:AddNewModifier(unit, nil, "modifier_turbo_courier_invulnerable", {})
                    unit:SetDayTimeVisionRange(0)
                    unit:SetNightTimeVisionRange(0)
                    return
                end
                return FrameTime()
            end)
        end
    end
end

function modifier_ability_npc_dota_building_courriers_upgrade:OnDestroy()
    for _,unit in pairs(Entities:FindAllByClassname("npc_dota_courier")) do
        if unit:GetTeamNumber() == self:GetParent():GetTeamNumber() then
            unit:RemoveModifierByName("modifier_turbo_courier_haste")
            unit:RemoveModifierByName("modifier_turbo_courier_invulnerable")
            unit:SetDayTimeVisionRange(200)
            unit:SetNightTimeVisionRange(200)
        end
    end
end