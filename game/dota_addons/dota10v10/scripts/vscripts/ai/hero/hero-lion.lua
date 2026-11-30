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
____exports.LionAIModifier = __TS__Class()
local LionAIModifier = ____exports.LionAIModifier
LionAIModifier.name = "LionAIModifier"
__TS__ClassExtends(LionAIModifier, BotBaseAIModifier)
function LionAIModifier.prototype.UseAbilityEnemy(self)
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "lion_voodoo") then
        return true
    end
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "lion_impale") then
        return true
    end
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "lion_mana_drain") then
        return true
    end
    return false
end
function LionAIModifier.prototype.UseAbilityCreep(self)
    if ActionAbility:CastAbilityOnFindEnemyCreep(self, "lion_impale", {ability = {level = {gte = 4}}}) then
        return true
    end
    return false
end
LionAIModifier = __TS__DecorateLegacy(
    {registerModifier(nil, "ai/hero/hero-lion")},
    LionAIModifier
)
____exports.LionAIModifier = LionAIModifier
return ____exports
