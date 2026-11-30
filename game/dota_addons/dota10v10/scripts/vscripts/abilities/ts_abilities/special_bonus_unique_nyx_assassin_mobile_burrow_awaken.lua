local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local BURROW_MODIFIER = "modifier_nyx_assassin_burrow"
local BURROW_ICON = "nyx_assassin_burrow"
____exports.SpecialBonusUniqueNyxAssassinMobileBurrowAwaken = __TS__Class()
local SpecialBonusUniqueNyxAssassinMobileBurrowAwaken = ____exports.SpecialBonusUniqueNyxAssassinMobileBurrowAwaken
SpecialBonusUniqueNyxAssassinMobileBurrowAwaken.name = "SpecialBonusUniqueNyxAssassinMobileBurrowAwaken"
__TS__ClassExtends(SpecialBonusUniqueNyxAssassinMobileBurrowAwaken, BaseAbility)
function SpecialBonusUniqueNyxAssassinMobileBurrowAwaken.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken.name
end
SpecialBonusUniqueNyxAssassinMobileBurrowAwaken = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_nyx_assassin_mobile_burrow_awaken")},
    SpecialBonusUniqueNyxAssassinMobileBurrowAwaken
)
____exports.SpecialBonusUniqueNyxAssassinMobileBurrowAwaken = SpecialBonusUniqueNyxAssassinMobileBurrowAwaken
--- 司夜刺客 钻地觉醒：只解除钻地状态的定身，让原生 modifier 继续拥有其余效果。
____exports.modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken = __TS__Class()
local modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken = ____exports.modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken
modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken.name = "modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken"
__TS__ClassExtends(modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken, BaseModifier)
function modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken.prototype.GetTexture(self)
    return BURROW_ICON
end
function modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken.prototype.GetPriority(self)
    return MODIFIER_PRIORITY_SUPER_ULTRA
end
function modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken.prototype.CheckState(self)
    if not self:GetParent():HasModifier(BURROW_MODIFIER) then
        return {}
    end
    return {[MODIFIER_STATE_ROOTED] = false}
end
modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_nyx_assassin_mobile_burrow_awaken")},
    modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken
)
____exports.modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken = modifier_special_bonus_unique_nyx_assassin_mobile_burrow_awaken
return ____exports
