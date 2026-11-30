local ____lualib = require("lualib_bundle")
local __TS__StringReplace = ____lualib.__TS__StringReplace
local __TS__Class = ____lualib.__TS__Class
local Set = ____lualib.Set
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__New = ____lualib.__TS__New
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArraySplice = ____lualib.__TS__ArraySplice
local ____exports = {}
local ____perf_2Dconfig = require("modules.debug.perf-config")
local IS_DEBUG_RUN = ____perf_2Dconfig.IS_DEBUG_RUN
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____balanced_2Dpick = require("ai.bot-pick.balanced-pick")
local GetRoleCaps = ____balanced_2Dpick.GetRoleCaps
local PickBalancedHeroIndex = ____balanced_2Dpick.PickBalancedHeroIndex
local ____bot_2Dhero_2Dpool = require("ai.bot-pick.bot-hero-pool")
local BOT_HERO_POOL = ____bot_2Dhero_2Dpool.BOT_HERO_POOL
local function ShortName(self, heroName)
    return __TS__StringReplace(heroName, "npc_dota_hero_", "")
end
--- 选英雄阶段结束后按队伍空位补电脑，并按定位平衡每队阵容。
____exports.BotPick = __TS__Class()
local BotPick = ____exports.BotPick
BotPick.name = "BotPick"
function BotPick.prototype.____constructor(self)
end
function BotPick.PickBotHeroes(self)
    local bannedHeroes = GameRules:GetBannedHeroes()
    print("[BotPick] bannedHeroes=" .. table.concat(bannedHeroes, ","))
    local pickedNames = __TS__New(
        Set,
        __TS__ArrayMap(bannedHeroes, ShortName)
    )
    local teamRoles = {[DOTA_TEAM_GOODGUYS] = {}, [DOTA_TEAM_BADGUYS] = {}}
    PlayerHelper:ForEachPlayer(function(____, playerId)
        if not PlayerHelper:IsHumanPlayerByPlayerId(playerId) then
            return
        end
        local heroName = PlayerResource:GetSelectedHeroName(playerId)
        pickedNames:add(ShortName(nil, heroName))
        local entry = __TS__ArrayFind(
            ____exports.BotPick.HeroPool,
            function(____, hero) return hero.name == heroName end
        )
        local team = PlayerResource:GetTeam(playerId)
        if entry and teamRoles[team] then
            local ____teamRoles_team_0 = teamRoles[team]
            ____teamRoles_team_0[#____teamRoles_team_0 + 1] = entry.roles
        end
    end)
    local candidates = __TS__ArrayFilter(
        ____exports.BotPick.HeroPool,
        function(____, hero) return not pickedNames:has(ShortName(nil, hero.name)) end
    )
    local isSinglePlayer = PlayerHelper:GetHumamPlayerCount() == 1
    local teams = {{team = DOTA_TEAM_BADGUYS, size = GameRules.Option.direPlayerNumber}, {team = DOTA_TEAM_GOODGUYS, size = GameRules.Option.radiantPlayerNumber}}
    for ____, ____value in ipairs(teams) do
        local team = ____value.team
        local size = ____value.size
        local botNumber = size - PlayerResource:GetPlayerCountForTeam(team)
        local caps = GetRoleCaps(nil, size, isSinglePlayer)
        local picked = {}
        do
            local i = 0
            while i < botNumber do
                local hero = ____exports.BotPick:TakeHero(candidates, teamRoles[team], caps)
                local ____teamRoles_team_1 = teamRoles[team]
                ____teamRoles_team_1[#____teamRoles_team_1 + 1] = hero.roles
                picked[#picked + 1] = ShortName(nil, hero.name)
                Tutorial:AddBot(hero.name, "", "unfair", team == DOTA_TEAM_GOODGUYS)
                i = i + 1
            end
        end
        print((((((("[BotPick] team=" .. tostring(team)) .. " size=") .. tostring(size)) .. " single=") .. tostring(isSinglePlayer)) .. " heroes=") .. table.concat(picked, ","))
    end
    GameRules:GetGameModeEntity():SetBotThinkingEnabled(true)
    Tutorial:StartTutorialMode()
    PlayerHelper:ForEachPlayer(function(____, playerId)
        if PlayerHelper:IsBotPlayerByPlayerId(playerId) then
            local startGold = GameRules.Option.startingGoldBot
            PlayerResource:SetGold(playerId, startGold - 600, true)
        end
    end)
end
function BotPick.TakeHero(self, candidates, teamRoles, caps)
    if #candidates == 0 then
        print("[ERROR] bot hero candidates is empty")
        return {name = "npc_dota_hero_nevermore", roles = {}}
    end
    local index = IS_DEBUG_RUN and 0 or PickBalancedHeroIndex(
        nil,
        candidates,
        teamRoles,
        caps,
        function(____, max) return RandomInt(0, max - 1) end
    )
    return __TS__ArraySplice(candidates, index, 1)[1]
end
BotPick.HeroPool = {unpack(BOT_HERO_POOL)}
return ____exports
