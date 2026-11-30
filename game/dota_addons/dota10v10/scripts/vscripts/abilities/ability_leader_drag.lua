LinkLuaModifier( "modifier_ability_leader_drag", "abilities/ability_leader_drag.lua", LUA_MODIFIER_MOTION_NONE )

ability_leader_drag = class({})

function ability_leader_drag:Spawn()
    if not IsServer() then return end
    if not IsInToolsMode() then return end
    self:SetLevel(1)
end

function ability_leader_drag:OnSpellStart()
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_ability_leader_drag", {duration = self:GetSpecialValueFor("duration")})
end

modifier_ability_leader_drag = class({})
function modifier_ability_leader_drag:IsHidden() return true end
function modifier_ability_leader_drag:IsDebuff() return false end
function modifier_ability_leader_drag:IsPurgable() return false end
function modifier_ability_leader_drag:IsPurgeException() return false end
function modifier_ability_leader_drag:IsStunDebuff() return false end
function modifier_ability_leader_drag:RemoveOnDeath() return false end
function modifier_ability_leader_drag:DestroyOnExpire() return true end

function modifier_ability_leader_drag:OnCreated()
    if not IsServer() then return end
    CustomGameEventManager:Send_ServerToPlayer(self:GetCaster():GetPlayerOwner(), "update_progress_bar", {value = 1, remaining_time = self:GetRemainingTime()})
    self:StartIntervalThink(FrameTime())
end

function modifier_ability_leader_drag:OnIntervalThink()
    local remaining = self:GetRemainingTime()
    local total = self:GetDuration()
    CustomGameEventManager:Send_ServerToPlayer(self:GetCaster():GetPlayerOwner(), "update_progress_bar", {
        value = remaining / total,
        remaining_time = remaining
    })
end

function modifier_ability_leader_drag:OnDestroy()
    if not IsServer() then return end
    CustomGameEventManager:Send_ServerToPlayer(self:GetCaster():GetPlayerOwner(), "update_progress_bar", {value = 0})
end

modifier_ability_leader_drag_cooldown = class({})
function modifier_ability_leader_drag_cooldown:IsHidden() return true end
function modifier_ability_leader_drag_cooldown:IsDebuff() return false end
function modifier_ability_leader_drag_cooldown:IsPurgable() return false end
function modifier_ability_leader_drag_cooldown:IsPurgeException() return false end
function modifier_ability_leader_drag_cooldown:IsStunDebuff() return false end
function modifier_ability_leader_drag_cooldown:RemoveOnDeath() return true end
function modifier_ability_leader_drag_cooldown:DestroyOnExpire() return true end