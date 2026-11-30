frisk_pacifist_trigger = class({})
LinkLuaModifier("modifier_pacifist_check", "abilities/frisk/frisk_pacifist_trigger.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pacifist", "abilities/modifier_pacifist.lua", LUA_MODIFIER_MOTION_NONE)

function frisk_pacifist_trigger:GetIntrinsicModifierName()
    return "modifier_pacifist_check"
end

modifier_pacifist_check = class({})
function modifier_pacifist_check:IsHidden() return true end

function modifier_pacifist_check:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.5)
end

function modifier_pacifist_check:OnIntervalThink()
    local parent = self:GetParent()
    
    -- Если уже Чара — ничего не делаем
    if parent:HasModifier("modifier_genocide") then return end
    
    -- Если купил Аганим и еще не Пацифист
    if parent:HasScepter() and not parent:HasModifier("modifier_pacifist") then
        parent:AddNewModifier(parent, self:GetAbility(), "modifier_pacifist", {})
    end
end