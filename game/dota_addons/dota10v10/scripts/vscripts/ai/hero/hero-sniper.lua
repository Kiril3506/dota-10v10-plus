local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerModifier = ____dota_ts_adapter.registerModifier
local ____action_2Dability = require("ai.action.action-ability")
local ActionAbility = ____action_2Dability.ActionAbility
local ____bot_2Dbase = require("ai.hero.bot-base")
local BotBaseAIModifier = ____bot_2Dbase.BotBaseAIModifier
____exports.SniperAIModifier = __TS__Class()
local SniperAIModifier = ____exports.SniperAIModifier
SniperAIModifier.name = "SniperAIModifier"
__TS__ClassExtends(SniperAIModifier, BotBaseAIModifier)
function SniperAIModifier.prototype.UseAbilityEnemy(self)
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "sniper_take_aim", {target = {range = {gte = 600, lte = 1500}}}) then
        return true
    end
    return false
end
function SniperAIModifier.prototype.UseAbilityCreep(self)
    if ActionAbility:CastAbilityOnFindEnemyCreep(self, "sniper_shrapnel", {target = {unitCondition = {noModifier = "modifier_sniper_shrapnel_slow"}}, ability = {charges = {gte = 3}}}) then
        return true
    end
    return false
end
SniperAIModifier = __TS__DecorateLegacy(
    {registerModifier(nil, "ai/hero/hero-sniper")},
    SniperAIModifier
)
____exports.SniperAIModifier = SniperAIModifier
return ____exports
