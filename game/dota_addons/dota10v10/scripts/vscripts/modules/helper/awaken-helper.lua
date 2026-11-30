local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
local ____player = require("api.player")
local Player = ____player.Player
local ____awaken_2Dconfig = require("modules.awaken.awaken-config")
local FREE_TRIAL_HEROES = ____awaken_2Dconfig.FREE_TRIAL_HEROES
local ____awaken_2Dreplacer = require("modules.awaken.awaken-replacer")
local applyAwakenByHero = ____awaken_2Dreplacer.applyAwakenByHero
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
____exports.AwakenHelper = __TS__Class()
local AwakenHelper = ____exports.AwakenHelper
AwakenHelper.name = "AwakenHelper"
function AwakenHelper.prototype.____constructor(self)
end
function AwakenHelper.ApplyUnlockedAwaken(self, hero, steamAccountId)
    if not PlayerHelper:IsHumanPlayer(hero) then
        return
    end
    local heroName = hero:GetUnitName()
    local unlocked = __TS__ArrayIncludes(
        Player:GetAwakenedHeroes(steamAccountId),
        heroName
    )
    if unlocked or __TS__ArrayIncludes(FREE_TRIAL_HEROES, heroName) then
        applyAwakenByHero(nil, hero)
    end
end
return ____exports
