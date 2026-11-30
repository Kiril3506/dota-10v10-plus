local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseItem = ____dota_ts_adapter.BaseItem
local registerAbility = ____dota_ts_adapter.registerAbility
--- 被动技能书:使用后弹 4 选 1，按 premium 概率随机展示被动技能候选,每名玩家整局最多 2 次
____exports.ItemPassiveSkillTome = __TS__Class()
local ItemPassiveSkillTome = ____exports.ItemPassiveSkillTome
ItemPassiveSkillTome.name = "ItemPassiveSkillTome"
__TS__ClassExtends(ItemPassiveSkillTome, BaseItem)
function ItemPassiveSkillTome.prototype.castErrorKey(self)
    local caster = self:GetCaster()
    if caster == nil or not caster:IsHero() then
        return ""
    end
    if GameRules.Lottery.PassiveTome:isUsageLimitReached(caster:GetPlayerOwnerID()) then
        return "#dota_hud_error_passive_skill_tome_max_usage"
    end
    return ""
end
function ItemPassiveSkillTome.prototype.CastFilterResult(self)
    local ____temp_0
    if self:castErrorKey() ~= "" then
        ____temp_0 = UF_FAIL_CUSTOM
    else
        ____temp_0 = UF_SUCCESS
    end
    return ____temp_0
end
function ItemPassiveSkillTome.prototype.GetCustomCastError(self)
    return self:castErrorKey()
end
function ItemPassiveSkillTome.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    if not caster or not caster:IsHero() then
        return
    end
    GameRules.Lottery.PassiveTome:onTriggered(caster)
    UTIL_Remove(self)
end
ItemPassiveSkillTome = __TS__DecorateLegacy(
    {registerAbility(nil, "item_passive_skill_tome")},
    ItemPassiveSkillTome
)
____exports.ItemPassiveSkillTome = ItemPassiveSkillTome
return ____exports
