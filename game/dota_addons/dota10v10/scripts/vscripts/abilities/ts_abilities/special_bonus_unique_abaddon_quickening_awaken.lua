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
local QUICKENING_ICON = "abaddon_borrowed_time"
____exports.SpecialBonusUniqueAbaddonQuickeningAwaken = __TS__Class()
local SpecialBonusUniqueAbaddonQuickeningAwaken = ____exports.SpecialBonusUniqueAbaddonQuickeningAwaken
SpecialBonusUniqueAbaddonQuickeningAwaken.name = "SpecialBonusUniqueAbaddonQuickeningAwaken"
__TS__ClassExtends(SpecialBonusUniqueAbaddonQuickeningAwaken, BaseAbility)
function SpecialBonusUniqueAbaddonQuickeningAwaken.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_special_bonus_unique_abaddon_quickening_awaken.name
end
SpecialBonusUniqueAbaddonQuickeningAwaken = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_abaddon_quickening_awaken")},
    SpecialBonusUniqueAbaddonQuickeningAwaken
)
____exports.SpecialBonusUniqueAbaddonQuickeningAwaken = SpecialBonusUniqueAbaddonQuickeningAwaken
--- 亚巴顿 畅快淋漓觉醒：借用引擎原生 modifier_abaddon_the_quickening 承担死亡触发冷却缩减，自身 modifier 只负责技能栏可见性。
____exports.modifier_special_bonus_unique_abaddon_quickening_awaken = __TS__Class()
local modifier_special_bonus_unique_abaddon_quickening_awaken = ____exports.modifier_special_bonus_unique_abaddon_quickening_awaken
modifier_special_bonus_unique_abaddon_quickening_awaken.name = "modifier_special_bonus_unique_abaddon_quickening_awaken"
__TS__ClassExtends(modifier_special_bonus_unique_abaddon_quickening_awaken, BaseModifier)
function modifier_special_bonus_unique_abaddon_quickening_awaken.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_abaddon_quickening_awaken.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_abaddon_quickening_awaken.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_abaddon_quickening_awaken.prototype.GetTexture(self)
    return QUICKENING_ICON
end
function modifier_special_bonus_unique_abaddon_quickening_awaken.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then
        return
    end
    parent:AddNewModifier(parent, ability, "modifier_abaddon_the_quickening", {})
end
modifier_special_bonus_unique_abaddon_quickening_awaken = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_abaddon_quickening_awaken")},
    modifier_special_bonus_unique_abaddon_quickening_awaken
)
____exports.modifier_special_bonus_unique_abaddon_quickening_awaken = modifier_special_bonus_unique_abaddon_quickening_awaken
return ____exports
