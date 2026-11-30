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
____exports.NecrolyteAIModifier = __TS__Class()
local NecrolyteAIModifier = ____exports.NecrolyteAIModifier
NecrolyteAIModifier.name = "NecrolyteAIModifier"
__TS__ClassExtends(NecrolyteAIModifier, BotBaseAIModifier)
function NecrolyteAIModifier.prototype.UseAbilityEnemy(self)
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "necrolyte_death_pulse", {target = {range = {lte = 500}}}) then
        return true
    end
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "necrolyte_death_seeker", {self = {unitCondition = {healthPercent = {gte = 50}}}}) then
        return true
    end
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "necrolyte_reapers_scythe", {target = {unitCondition = {healthPercent = {lte = 50}}}}) then
        return true
    end
    return false
end
function NecrolyteAIModifier.prototype.UseAbilityCreep(self)
    if ActionAbility:CastAbilityOnFindEnemyCreep(self, "necrolyte_death_pulse", {target = {range = {lte = 500}}}) then
        return true
    end
    return false
end
function NecrolyteAIModifier.prototype.UseAbilitySelf(self)
    return false
end
NecrolyteAIModifier = __TS__DecorateLegacy(
    {registerModifier(nil, "ai/hero/hero-necrolyte")},
    NecrolyteAIModifier
)
____exports.NecrolyteAIModifier = NecrolyteAIModifier
return ____exports
