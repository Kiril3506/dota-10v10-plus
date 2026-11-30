local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local registerAbility = ____dota_ts_adapter.registerAbility
local ____ward_2Dno_2Dcast_2Dzone = require("abilities.ts_abilities.ward_slot.ward-no-cast-zone")
local isInWardNoCastZone = ____ward_2Dno_2Dcast_2Dzone.isInWardNoCastZone
--- 参考 1x6 abilities/ui/sentry.lua
____exports.AbilityWardSentrySlot = __TS__Class()
local AbilityWardSentrySlot = ____exports.AbilityWardSentrySlot
AbilityWardSentrySlot.name = "AbilityWardSentrySlot"
__TS__ClassExtends(AbilityWardSentrySlot, BaseAbility)
function AbilityWardSentrySlot.prototype.IsRefreshable(self)
    return false
end
function AbilityWardSentrySlot.prototype.CastFilterResultLocation(self, location)
    local ____isInWardNoCastZone_result_0
    if isInWardNoCastZone(nil, location) then
        ____isInWardNoCastZone_result_0 = UF_FAIL_CUSTOM
    else
        ____isInWardNoCastZone_result_0 = UF_SUCCESS
    end
    return ____isInWardNoCastZone_result_0
end
function AbilityWardSentrySlot.prototype.GetCustomCastErrorLocation(self)
    return "#dota_hud_error_ward_no_cast_zone"
end
function AbilityWardSentrySlot.prototype.OnStolen(self)
    Timers:CreateTimer(
        0,
        function() return self:SetCurrentAbilityCharges(0) end
    )
end
function AbilityWardSentrySlot.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local lifetime = self:GetSpecialValueFor("lifetime")
    local trueSightRange = self:GetSpecialValueFor("true_sight_range")
    local ward = CreateUnitByName(
        "npc_dota_sentry_wards",
        point,
        true,
        caster,
        caster,
        caster:GetTeamNumber()
    )
    ward:SetControllableByPlayer(
        caster:GetPlayerOwnerID(),
        true
    )
    ward:SetOwner(caster)
    ward:SetSkin(1)
    ward:AddNewModifier(caster, nil, "modifier_item_buff_ward", {duration = lifetime})
    ward:AddNewModifier(caster, nil, "modifier_item_ward_true_sight", {duration = lifetime, true_sight_range = trueSightRange})
    ward:AddNewModifier(caster, self, "modifier_kill", {duration = lifetime})
    if caster and not caster:IsNull() then
        local pucci_mod = caster:FindModifierByName("modifier_pucci_restart_world")
        if pucci_mod and pucci_mod.ProgressSentryWard then
            pucci_mod:ProgressSentryWard()
        end
    end
end
AbilityWardSentrySlot = __TS__DecorateLegacy(
    {registerAbility(nil, "ability_ward_sentry_slot")},
    AbilityWardSentrySlot
)
____exports.AbilityWardSentrySlot = AbilityWardSentrySlot
return ____exports
