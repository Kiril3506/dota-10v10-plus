local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseItem = ____dota_ts_adapter.BaseItem
local registerAbility = ____dota_ts_adapter.registerAbility
--- 遗忘技能书:使用后从被动技能书学到的被动里选一个遗忘，选定后才消耗
____exports.ItemSkillReset = __TS__Class()
local ItemSkillReset = ____exports.ItemSkillReset
ItemSkillReset.name = "ItemSkillReset"
__TS__ClassExtends(ItemSkillReset, BaseItem)
function ItemSkillReset.prototype.CastFilterResult(self)
    local caster = self:GetCaster()
    if caster == nil or not caster:IsHero() then
        return UF_SUCCESS
    end
    local ____GameRules_Lottery_PassiveTome_hasOwnedAbility_result_0
    if GameRules.Lottery.PassiveTome:hasOwnedAbility(caster:GetPlayerOwnerID()) then
        ____GameRules_Lottery_PassiveTome_hasOwnedAbility_result_0 = UF_SUCCESS
    else
        ____GameRules_Lottery_PassiveTome_hasOwnedAbility_result_0 = UF_FAIL_CUSTOM
    end
    return ____GameRules_Lottery_PassiveTome_hasOwnedAbility_result_0
end
function ItemSkillReset.prototype.GetCustomCastError(self)
    return "#dota_hud_error_skill_forget_no_passive"
end
function ItemSkillReset.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    if not caster or not caster:IsHero() then
        return
    end
    GameRules.Lottery.PassiveTome:openForget(caster, self)
end
ItemSkillReset = __TS__DecorateLegacy(
    {registerAbility(nil, "item_skill_reset")},
    ItemSkillReset
)
____exports.ItemSkillReset = ItemSkillReset
return ____exports
