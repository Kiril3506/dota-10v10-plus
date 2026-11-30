local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local ____exports = {}
local ____mode_2Dbase = require("ai.mode.mode-base")
local ModeBase = ____mode_2Dbase.ModeBase
local ____mode_2Denum = require("ai.mode.mode-enum")
local ModeEnum = ____mode_2Denum.ModeEnum
____exports.ModePush = __TS__Class()
local ModePush = ____exports.ModePush
ModePush.name = "ModePush"
__TS__ClassExtends(ModePush, ModeBase)
function ModePush.prototype.____constructor(self, ...)
    ModeBase.prototype.____constructor(self, ...)
    self.mode = ModeEnum.PUSH
end
function ModePush.prototype.GetDesire(self, heroAI)
    local currentTime = heroAI.gameTime
    local desire = 0
    desire = math.floor(currentTime / 60) * 0.03
    local heroLevel = heroAI:GetHero():GetLevel()
    if heroLevel >= heroAI.PushLevel then
        desire = desire + 0.5
        desire = desire + 0.01 * (heroLevel - heroAI.PushLevel)
    end
    local ____opt_0 = GameRules.AI.BotTeam
    if ____opt_0 and ____opt_0:isAfterPhaseStart() then
        desire = desire + 0.2
        desire = math.max(desire, 0.72)
    end
    if GameRules.Option.midOnlyMode then
        desire = desire + 0.08
        desire = math.max(desire, 0.8)
    end
    desire = math.min(desire, GameRules.Option.midOnlyMode and 0.86 or 0.75)
    return desire
end
return ____exports
