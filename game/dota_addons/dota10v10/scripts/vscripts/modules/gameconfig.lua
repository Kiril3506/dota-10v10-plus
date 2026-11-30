local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____perf_2Dconfig = require("modules.debug.perf-config")
local IS_DEBUG_RUN = ____perf_2Dconfig.IS_DEBUG_RUN
local ____launcher_2Droom = require("modules.launcher-room")
local IsLauncherRoom = ____launcher_2Droom.IsLauncherRoom
____exports.GameConfig = __TS__Class()
local GameConfig = ____exports.GameConfig
GameConfig.name = "GameConfig"
function GameConfig.prototype.____constructor(self)
    SendToServerConsole("dota_max_physical_items_purchase_limit 9999")
    SendToServerConsole("dota_pause_cooldown_time 0")
    Convars:SetBool("dota_bot_mode", true)
    Convars:SetBool("dota_bot_disable", false)
    GameRules:SetCustomGameTeamMaxPlayers(DOTA_TEAM_GOODGUYS, 10)
    GameRules:SetCustomGameTeamMaxPlayers(DOTA_TEAM_BADGUYS, 10)
    GameRules:LockCustomGameSetupTeamAssignment(false)
    GameRules:EnableCustomGameSetupAutoLaunch(not IsLauncherRoom(nil))
    GameRules:SetCustomGameSetupAutoLaunchDelay(45)
    GameRules:SetCustomGameSetupRemainingTime(3)
    GameRules:SetHeroSelectPenaltyTime(10)
    GameRules:SetStrategyTime(10)
    GameRules:SetShowcaseTime(0)
    GameRules:SetPreGameTime(____exports.GameConfig.PRE_GAME_TIME)
    GameRules:SetSameHeroSelectionEnabled(true)
    GameRules:SetGoldTickTime(1)
    GameRules:SetGoldPerTick(3)
    GameRules:SetUseUniversalShopMode(true)
    GameRules:SetCustomGameEndDelay(30)
    GameRules:SetFilterMoreGold(true)
    GameRules:SetTimeOfDay(0.25)
    local game = GameRules:GetGameModeEntity()
    game:SetUseDefaultDOTARuneSpawnLogic(true)
    game:SetFreeCourierModeEnabled(true)
    game:SetSelectionGoldPenaltyEnabled(true)
    game:SetLoseGoldOnDeath(false)
    game:SetCustomBuybackCostEnabled(true)
    game:SetCustomGlyphCooldown(180)
    game:SetCustomAttributeDerivedStatValue(DOTA_ATTRIBUTE_AGILITY_ARMOR, 0.125)
    game:SetCustomAttributeDerivedStatValue(DOTA_ATTRIBUTE_STRENGTH_HP, 25)
    game:SetCustomAttributeDerivedStatValue(DOTA_ATTRIBUTE_ALL_DAMAGE, 0.5)
    GameRules:SetCustomGameBansPerTeam(3)
    GameRules:SetHideBlacklistedHeroes(true)
    game:SetDraftingBanningTimeOverride(15)
    game:SetDraftingHeroPickSelectTimeOverride(45)
    game:SetTowerBackdoorProtectionEnabled(true)
    game:SetMaximumAttackSpeed(700)
    game:SetMinimumAttackSpeed(20)
    self:EnterSetupWithoutLobby()
    if IS_DEBUG_RUN then
        print("[GameConfig] 开发者模式快速开始游戏")
        GameRules:SetCustomGameSetupAutoLaunchDelay(3)
        game:SetDraftingBanningTimeOverride(3)
        game:SetDraftingHeroPickSelectTimeOverride(5)
        GameRules:SetHeroSelectPenaltyTime(1)
        GameRules:SetStrategyTime(3)
        GameRules:SetPreGameTime(5)
        self:PickDebugLaunchHero()
    end
end
function GameConfig.prototype.PickDebugLaunchHero(self)
    if not IsInToolsMode() then
        return
    end
    local requireFn = _G.require
    local ok, config = pcall(requireFn, "debug_launch_config")
    if not ok then
        return
    end
    local hero = config.hero
    if hero == nil then
        return
    end
    ListenToGameEvent(
        "game_rules_state_change",
        function()
            if GameRules:State_Get() ~= DOTA_GAMERULES_STATE_HERO_SELECTION then
                return
            end
            do
                local playerId = 0
                while playerId < DOTA_MAX_TEAM_PLAYERS do
                    do
                        if not PlayerResource:IsValidPlayerID(playerId) or PlayerResource:IsFakeClient(playerId) then
                            goto __continue10
                        end
                        local ____opt_0 = PlayerResource:GetPlayer(playerId)
                        if ____opt_0 ~= nil then
                            ____opt_0:SetSelectedHero(hero)
                        end
                        print((("[GameConfig] 调试指定玩家英雄 " .. tostring(playerId)) .. " ") .. hero)
                    end
                    ::__continue10::
                    playerId = playerId + 1
                end
            end
        end,
        nil
    )
end
function GameConfig.prototype.EnterSetupWithoutLobby(self)
    print((("[GameConfig] dedicated=" .. tostring(IsDedicatedServer())) .. " invalidServerKey=") .. tostring(ApiClient:IsLocalhost()))
    if not IsDedicatedServer() then
        return
    end
    ListenToGameEvent(
        "player_connect_full",
        function() return Timers:CreateTimer(
            1,
            function()
                if GameRules:State_Get() ~= DOTA_GAMERULES_STATE_INIT then
                    return
                end
                print("[GameConfig] no lobby, entering custom game setup")
                GameRules:ResetToCustomGameSetup()
            end
        ) end,
        nil
    )
end
function GameConfig.SetMaxLevelXPRequire(self)
    local xpRequireMap = {
        [1] = 0,
        [2] = 230,
        [3] = 600,
        [4] = 1100,
        [5] = 1750,
        [6] = 2550,
        [7] = 3500,
        [8] = 4600,
        [9] = 5800,
        [10] = 7100,
        [11] = 8500,
        [12] = 10000,
        [13] = 11600,
        [14] = 13300,
        [15] = 15100,
        [16] = 17000,
        [17] = 19000,
        [18] = 21100,
        [19] = 23300,
        [20] = 25600,
        [21] = 28100,
        [22] = 30850,
        [23] = 33850,
        [24] = 37100,
        [25] = 40600,
        [26] = 44600,
        [27] = 49100,
        [28] = 54100,
        [29] = 59600,
        [30] = 65600
    }
    local maxLevel = GameRules.Option.maxLevel
    do
        local i = 31
        while i <= maxLevel do
            xpRequireMap[i] = xpRequireMap[i - 1] + i * 200
            i = i + 1
        end
    end
    GameRules:SetUseCustomHeroXPValues(true)
    local game = GameRules:GetGameModeEntity()
    game:SetCustomXPRequiredToReachNextLevel(xpRequireMap)
    game:SetUseCustomHeroLevels(true)
    game:SetCustomHeroMaxLevel(maxLevel)
end
GameConfig.GAME_VERSION = "v5.71"
GameConfig.MEMBER_BUYBACK_CD = 120
GameConfig.PRE_GAME_TIME = 60
GameConfig.LOW_LEVEL_BASE_XP = 60
GameConfig.LOW_LEVEL_XP_FACTOR = 0.072
GameConfig.LEVEL_THRESHOLD = 30
GameConfig.HIGH_LEVEL_BASE_XP = 3000
GameConfig.HIGH_LEVEL_XP_FACTOR = 0.03
return ____exports
