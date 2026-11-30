LinkLuaModifier( "modifier_ability_leader_ward_plasing", "abilities/ability_leader_ward_plasing.lua", LUA_MODIFIER_MOTION_NONE )

ability_leader_ward_plasing = class({})

function ability_leader_ward_plasing:GetCooldown()
    return 3
end

function ability_leader_ward_plasing:Spawn()
    if not IsServer() then return end
    if not IsInToolsMode() then return end
    self:SetLevel(1)
end

function ability_leader_ward_plasing:OnSpellStart()
    local stock = GameRules:GetItemStockCount(self:GetCaster():GetTeamNumber(), "item_ward_observer", -1)
    if stock <= 0 then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID()), "SendCustomError", {msg = "error_no_wards"})
        return
    end
    GameRules:SetItemStockCount(0, self:GetCaster():GetTeamNumber(), "item_ward_observer", -1)
    Timers:CreateTimer(FrameTime(),function()
        GameRules:SetItemStockCount(stock -1, self:GetCaster():GetTeamNumber(), "item_ward_observer", -1)
    end)
    local item = self:GetCaster():AddItemByName("item_ward_observer_2")
    item:EndCooldown()
    self:GetCaster():CastAbilityOnPosition(self:GetCursorPosition(), item, -1)
    Timers:CreateTimer(FrameTime(),function()
        if item then
            UTIL_Remove(item)
        end
    end)
end

function ability_leader_ward_plasing:GetIntrinsicModifierName()
    return "modifier_ability_leader_ward_plasing"
end

modifier_ability_leader_ward_plasing = class({})
function modifier_ability_leader_ward_plasing:IsHidden() return true end
function modifier_ability_leader_ward_plasing:IsDebuff() return false end
function modifier_ability_leader_ward_plasing:IsPurgable() return false end
function modifier_ability_leader_ward_plasing:IsPurgeException() return false end
function modifier_ability_leader_ward_plasing:IsStunDebuff() return false end
function modifier_ability_leader_ward_plasing:RemoveOnDeath() return false end
function modifier_ability_leader_ward_plasing:DestroyOnExpire() return false end

function modifier_ability_leader_ward_plasing:DeclareFunctions()
    return {
        -- MODIFIER_PROPERTY_CAST_RANGE_BONUS,
        MODIFIER_PROPERTY_IGNORE_CAST_ANGLE
    }
end

-- function modifier_ability_leader_ward_plasing:GetModifierCastRangeBonus()
--     return 99999
-- end

function modifier_ability_leader_ward_plasing:GetModifierIgnoreCastAngle()
    return 1
end