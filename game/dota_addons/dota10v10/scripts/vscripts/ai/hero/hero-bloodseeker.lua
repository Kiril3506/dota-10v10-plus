local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerModifier = ____dota_ts_adapter.registerModifier
local ____bot_2Dbase = require("ai.hero.bot-base")
local BotBaseAIModifier = ____bot_2Dbase.BotBaseAIModifier
____exports.BloodseekerAIModifier = __TS__Class()
local BloodseekerAIModifier = ____exports.BloodseekerAIModifier
BloodseekerAIModifier.name = "BloodseekerAIModifier"
__TS__ClassExtends(BloodseekerAIModifier, BotBaseAIModifier)
BloodseekerAIModifier = __TS__DecorateLegacy(
    {registerModifier(nil, "ai/hero/hero-bloodseeker")},
    BloodseekerAIModifier
)
____exports.BloodseekerAIModifier = BloodseekerAIModifier
return ____exports
