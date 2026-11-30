local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__New = ____lualib.__TS__New
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local ____exports = {}
local ____bot_2Dpick = require("ai.bot-pick.bot-pick")
local BotPick = ____bot_2Dpick.BotPick
local ____item_2Dtier_2Dconfig = require("ai.build-item.item-tier-config")
local InitializeItemReplaceMap = ____item_2Dtier_2Dconfig.InitializeItemReplaceMap
local ____bot_2Dteam = require("ai.team.bot-team")
local BotTeam = ____bot_2Dteam.BotTeam
local ____ga4 = require("api.analytics.ga4.ga4")
local GA4 = ____ga4.GA4
local ____game = require("api.game")
local Game = ____game.Game
local ____GameConfig = require("modules.GameConfig")
local GameConfig = ____GameConfig.GameConfig
local ____bot_2Dorder_2Dprobe = require("modules.debug.bot-order-probe")
local BotOrderProbe = ____bot_2Dorder_2Dprobe.BotOrderProbe
local ____perf_2Dauto = require("modules.debug.perf-auto")
local PerfAuto = ____perf_2Dauto.PerfAuto
local ____launcher_2Droom = require("modules.launcher-room")
local WatchLauncherRoom = ____launcher_2Droom.WatchLauncherRoom
local ____perf_2Dconfig = require("modules.debug.perf-config")
local IS_DEBUG_RUN = ____perf_2Dconfig.IS_DEBUG_RUN
local ____modifier_2Dhelper = require("modules.helper.modifier-helper")
local ModifierHelper = ____modifier_2Dhelper.ModifierHelper
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____hero_2Dbuyback = require("modules.hero.hero-buyback")
local HeroBuyback = ____hero_2Dbuyback.HeroBuyback
local ____hero_2Dpick = require("modules.hero.hero-pick")
local HeroPick = ____hero_2Dpick.HeroPick
local ____lag_2Dtelemetry = require("modules.lag-telemetry.lag-telemetry")
local LagTelemetry = ____lag_2Dtelemetry.LagTelemetry
local ____hero_2Ditem_2Dusage = require("api.analytics.hero-item-usage")
local HeroItemUsage = ____hero_2Ditem_2Dusage.HeroItemUsage
local ____game_2Dend = require("modules.event.game-end.game-end")
local GameEnd = ____game_2Dend.GameEnd
local ____creep_2Dbuff_2Dmanager = require("modules.event.game-in-progress.creep-buff-manager")
local CreepBuffManager = ____creep_2Dbuff_2Dmanager.CreepBuffManager
local ____mid_2Donly_2Dmode = require("modules.event.pre-game.mid-only-mode")
local MidOnlyMode = ____mid_2Donly_2Dmode.MidOnlyMode
____exports.EventGameStateChange = __TS__Class()
local EventGameStateChange = ____exports.EventGameStateChange
EventGameStateChange.name = "EventGameStateChange"
function EventGameStateChange.prototype.____constructor(self)
    ListenToGameEvent(
        "game_rules_state_change",
        function() return self:OnGameStateChanged() end,
        self
    )
end
function EventGameStateChange.prototype.OnGameStateChanged(self)
    local state = GameRules:State_Get()
    if state == DOTA_GAMERULES_STATE_CUSTOM_GAME_SETUP then
        Timers:CreateTimer(
            1,
            function()
                Game:StartGame()
                self:setPlayerColor()
            end
        )
        WatchLauncherRoom(nil)
    elseif state == DOTA_GAMERULES_STATE_HERO_SELECTION then
        self:OnHeroSelection()
    elseif state == DOTA_GAMERULES_STATE_STRATEGY_TIME then
        self:OnStrategyTime()
    elseif state == DOTA_GAMERULES_STATE_PRE_GAME then
        self:OnPreGame()
    elseif state == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
        self:OnGameInProgress()
    end
end
function EventGameStateChange.prototype.OnHeroSelection(self)
    GameRules.Option:SetDefaultDifficulty()
    if GameRules.Option.forceRandomHero then
        HeroPick:PickRandomHeroes()
    end
end
function EventGameStateChange.prototype.OnStrategyTime(self)
    GameConfig:SetMaxLevelXPRequire()
    HeroPick:PickHumanHeroes()
    Timers:CreateTimer({
        endTime = 0.1,
        useGameTime = false,
        callback = function() return BotPick:PickBotHeroes() end
    })
end
function EventGameStateChange.prototype.OnPreGame(self)
    print("[EventGameStateChange] OnPreGame")
    if GameRules.Option.midOnlyMode then
        MidOnlyMode:Apply()
    end
    __TS__New(CreepBuffManager)
    __TS__New(HeroBuyback)
    local towers = Entities:FindAllByClassname("npc_dota_tower")
    for ____, tower in ipairs(towers) do
        self:addModifierToTowers(tower)
    end
    local barracks = Entities:FindAllByClassname("npc_dota_barracks")
    for ____, barrack in ipairs(barracks) do
        self:addModifierToTowers(barrack)
    end
    local healer = Entities:FindAllByClassname("npc_dota_healer")
    for ____, heal in ipairs(healer) do
        self:addModifierToTowers(heal)
    end
    local bases = Entities:FindAllByClassname("npc_dota_fort")
    for ____, base in ipairs(bases) do
        self:addModifierToTowers(base)
    end
    GameEnd:WatchForts(bases)
    Timers:CreateTimer(
        1,
        function()
            local fountains = Entities:FindAllByClassname("ent_dota_fountain")
            for ____, fountain in ipairs(fountains) do
                local towerPower = GameRules.Option.towerPower
                local towerLevel = self:getTowerLevel(towerPower)
                local furySwipes = fountain:FindAbilityByName("tower_ursa_fury_swipes")
                if furySwipes ~= nil then
                    furySwipes:SetLevel(towerLevel)
                end
                local manaBreak = fountain:FindAbilityByName("tower_antimage_mana_break")
                if manaBreak ~= nil then
                    manaBreak:SetLevel(towerLevel)
                end
            end
        end
    )
    self:setPlayerColor()
end
function EventGameStateChange.prototype.OnGameInProgress(self)
    GA4:FetchCountryCode()
    LagTelemetry:Start()
    HeroItemUsage:Start()
    GameRules.AI.BotTeam = __TS__New(BotTeam)
    if IS_DEBUG_RUN then
        PerfAuto:onGameInProgress()
        BotOrderProbe:install()
    end
    InitializeItemReplaceMap(nil)
end
function EventGameStateChange.prototype.setPlayerColor(self)
    local radiantPlayerIndex = 0
    local direPlayerIndex = 0
    local radiantColors = {
        {51, 117, 255},
        {102, 255, 191},
        {191, 0, 191},
        {243, 240, 11},
        {255, 107, 0},
        {135, 206, 250},
        {255, 127, 80},
        {255, 0, 255},
        {0, 255, 0},
        {255, 215, 0}
    }
    local direColors = {
        {254, 134, 194},
        {161, 180, 71},
        {101, 217, 247},
        {0, 131, 33},
        {164, 105, 0},
        {220, 20, 60},
        {0, 128, 128},
        {0, 0, 139},
        {245, 245, 220},
        {139, 0, 0}
    }
    PlayerHelper:ForEachPlayer(function(____, playerId)
        local player = PlayerResource:GetPlayer(playerId)
        if not player then
            return
        end
        local color
        if player:GetTeamNumber() == DOTA_TEAM_GOODGUYS then
            color = radiantColors[radiantPlayerIndex + 1]
            radiantPlayerIndex = radiantPlayerIndex + 1
        else
            color = direColors[direPlayerIndex + 1]
            direPlayerIndex = direPlayerIndex + 1
        end
        if not color then
            return
        end
        PlayerResource:SetCustomPlayerColor(playerId, color[1], color[2], color[3])
    end)
end
function EventGameStateChange.prototype.addModifierToTowers(self, building)
    local towerPower = GameRules.Option.towerPower
    local towerLevel = self:getTowerLevel(towerPower)
    ModifierHelper:applyTowerModifier(building, "modifier_tower_power", towerLevel)
    local newHealth = math.floor(towerPower / 100 * building:GetMaxHealth())
    building:SetMaxHealth(newHealth)
    building:SetBaseMaxHealth(newHealth)
    building:SetHealth(newHealth)
    local buildingName = building:GetUnitName()
    if __TS__StringIncludes(buildingName, "tower3") or __TS__StringIncludes(buildingName, "tower4") then
        self:addTowerAbilities(building, towerLevel)
    end
    if __TS__StringIncludes(buildingName, "fort") then
        self:addTowerAbilities(building, towerLevel)
    end
end
function EventGameStateChange.prototype.addTowerAbilities(self, building, level)
    local abilities = {"tower_ursa_fury_swipes", "tower_shredder_reactive_armor", "tower_troll_warlord_fervor"}
    for ____, abilityName in ipairs(abilities) do
        local ability = building:AddAbility(abilityName)
        if ability ~= nil then
            ability:SetLevel(level)
        end
    end
end
function EventGameStateChange.prototype.getTowerLevel(self, percent)
    if percent <= 100 then
        return 1
    elseif percent <= 150 then
        return 2
    elseif percent <= 200 then
        return 3
    elseif percent <= 250 then
        return 4
    elseif percent <= 300 then
        return 5
    elseif percent <= 350 then
        return 6
    elseif percent <= 400 then
        return 7
    elseif percent <= 500 then
        return 8
    elseif percent <= 600 then
        return 9
    elseif percent <= 700 then
        return 10
    end
    return 10
end
return ____exports
