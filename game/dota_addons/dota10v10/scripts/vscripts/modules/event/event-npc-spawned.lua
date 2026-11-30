local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____action_2Dmove = require("ai.action.action-move")
local ActionMove = ____action_2Dmove.ActionMove
local ____player = require("api.player")
local Player = ____player.Player
local ____player_2Dproperty = require("api.player-property")
local PlayerPropertyApi = ____player_2Dproperty.PlayerPropertyApi
local ____modifier_debug_manual_control = require("modifiers.debug.modifier_debug_manual_control")
local modifier_debug_manual_control = ____modifier_debug_manual_control.modifier_debug_manual_control
local ____intelect_magic_resist = require("modifiers.global.intelect_magic_resist")
local modifier_intelect_magic_resist = ____intelect_magic_resist.modifier_intelect_magic_resist
local ____awaken_2Dhelper = require("modules.helper.awaken-helper")
local AwakenHelper = ____awaken_2Dhelper.AwakenHelper
local ____bot_2Dability = require("modules.helper.bot-ability")
local BotAbility = ____bot_2Dability.BotAbility
local ____member_2Dhelper = require("modules.helper.member-helper")
local MemberHelper = ____member_2Dhelper.MemberHelper
local ____modifier_2Dhelper = require("modules.helper.modifier-helper")
local ModifierHelper = ____modifier_2Dhelper.ModifierHelper
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local function IsHeroDemoDebugHero(self, hero)
    return hero:HasModifier(modifier_debug_manual_control.name)
end
local MELEE_PRESSURE_ABILITY = "ability_melee_pressure"
--- 近战威压：隐藏技能自带魔抗 modifier，并作为原版泰坦强化的来源提供状态抗性
function ____exports.applyMeleePressure(self, hero)
    local ability = hero:FindAbilityByName(MELEE_PRESSURE_ABILITY) or hero:AddAbility(MELEE_PRESSURE_ABILITY)
    ability:SetLevel(1)
    hero:AddNewModifier(hero, ability, "modifier_item_enhancement_titanic", {})
end
____exports.EventNpcSpawned = __TS__Class()
local EventNpcSpawned = ____exports.EventNpcSpawned
EventNpcSpawned.name = "EventNpcSpawned"
function EventNpcSpawned.prototype.____constructor(self)
    self.rootTime = 20
    self.pendingInvuln = __TS__New(Map)
    self.roshanLevelBase = 1
    self.isFirstRoshan = true
    self.heroSpawnRetryCount = 0
    self.MAX_SPAWN_RETRY = 100
    self.roshanLevelupBaseAbilities = {"tidehunter_kraken_shell", "jack_surgery", "ursa_fury_swipes"}
    self.roshanLevelupExtraAbilities = {"roshan_buff", "generic_gold_bag_fountain"}
    ListenToGameEvent(
        "npc_spawned",
        function(____, keys) return self:OnNpcSpawned(keys) end,
        self
    )
    self.rootTime = RandomInt(20, 30)
end
function EventNpcSpawned.prototype.checkPendingInvuln(self)
    if GameRules:GetDOTATime(false, false) >= ____exports.EventNpcSpawned.INVULN_CUTOFF_TIME then
        self.pendingInvuln:clear()
        return nil
    end
    local activated = {}
    self.pendingInvuln:forEach(function(____, info, entindex)
        if info.creep:IsNull() or not info.creep:IsAlive() then
            activated[#activated + 1] = entindex
            return
        end
        local moved = info.creep:GetAbsOrigin():__sub(info.spawnPos):Length2D()
        if moved > ____exports.EventNpcSpawned.ACTIVATION_MOVE_THRESHOLD then
            info.creep:AddNewModifier(info.creep, nil, "modifier_fountain_glyph", {duration = info.travelTime})
            activated[#activated + 1] = entindex
        end
    end)
    for ____, entindex in ipairs(activated) do
        self.pendingInvuln:delete(entindex)
    end
    return 0.5
end
function EventNpcSpawned.prototype.OnNpcSpawned(self, keys)
    if GameRules:State_Get() < DOTA_GAMERULES_STATE_PRE_GAME then
        Timers:CreateTimer(
            0.3,
            function()
                self:OnNpcSpawned(keys)
            end
        )
        return
    end
    local npc = EntIndexToHScript(keys.entindex)
    if not npc then
        return
    end
    if npc:IsRealHero() and keys.is_respawn == 0 then
        local hero = npc
        self:OnRealHeroSpawned(hero)
    end
    if npc:IsCreep() then
        self:OnCreepSpawned(npc)
    end
    if npc:IsCourier() and keys.is_respawn == 0 then
        ModifierHelper:applyGlobalModifier(npc, "modifier_global_courier_speed")
    end
end
function EventNpcSpawned.prototype.SetHeroSpawnPoint(self, hero)
    if IsHeroDemoDebugHero(nil, hero) then
        return
    end
    if PlayerHelper:IsHumanPlayer(hero) then
        return
    end
    if self.heroSpawnRetryCount >= self.MAX_SPAWN_RETRY then
        return
    end
    self.heroSpawnRetryCount = self.heroSpawnRetryCount + 1
    local posBase = hero:GetTeam() == DOTA_TEAM_GOODGUYS and ActionMove.posRadiantBase or ActionMove.posDireBase
    local pos = posBase:__add(RandomVector(250))
    hero:SetAbsOrigin(pos)
    Timers:CreateTimer(
        0.1,
        function()
            if IsHeroDemoDebugHero(nil, hero) then
                return
            end
            local posBase = hero:GetTeam() == DOTA_TEAM_GOODGUYS and ActionMove.posRadiantBase or ActionMove.posDireBase
            local isInBase = hero:IsPositionInRange(posBase, 1500)
            if not isInBase then
                self:SetHeroSpawnPoint(hero)
                return
            end
            local units = FindUnitsInRadius(
                hero:GetTeam(),
                hero:GetAbsOrigin(),
                nil,
                32,
                DOTA_UNIT_TARGET_TEAM_BOTH,
                DOTA_UNIT_TARGET_HERO,
                DOTA_UNIT_TARGET_FLAG_NONE,
                FIND_ANY_ORDER,
                false
            )
            if #units > 1 then
                self:SetHeroSpawnPoint(hero)
                return
            end
        end
    )
end
function EventNpcSpawned.prototype.OnRealHeroSpawned(self, hero)
    self:SetHeroSpawnPoint(hero)
    if PlayerHelper:IsHumanPlayer(hero) and (hero:GetAttackCapability() == DOTA_UNIT_CAP_MELEE_ATTACK or hero:GetName() == "npc_dota_hero_troll_warlord") then
        ____exports.applyMeleePressure(nil, hero)
    end
    hero:AddNewModifier(hero, nil, modifier_intelect_magic_resist.name, {})
    if PlayerHelper:IsHumanPlayer(hero) then
        if GameRules.Option.midOnlyMode then
            while hero:GetLevel() < 3 do
                hero:HeroLevelUp(false)
            end
        end
        MemberHelper:ApplyMemberModifier(hero)
        local steamAccountId = PlayerResource:GetSteamAccountID(hero:GetPlayerID())
        AwakenHelper:ApplyUnlockedAwaken(hero, steamAccountId)
        local playerSeasonLevel = Player:GetSeasonLevel(steamAccountId)
        if playerSeasonLevel <= 5 then
            ModifierHelper:applyGlobalModifier(hero, "modifier_global_newbie")
        elseif playerSeasonLevel <= 10 then
            ModifierHelper:applyGlobalModifier(hero, "modifier_global_newbie_2")
        end
        PlayerPropertyApi:SetPlayerProperty(hero)
    end
    if PlayerHelper:IsBotPlayer(hero) then
        Timers:CreateTimer(
            1,
            function()
                if IsHeroDemoDebugHero(nil, hero) then
                    return
                end
                hero:SetBotDifficulty(4)
                GameRules.AI:EnableAI(hero)
                BotAbility:AddBotAbility(hero)
            end
        )
        hero:AddNewModifier(hero, nil, "modifier_rooted", {duration = self.rootTime})
    end
end
function EventNpcSpawned.getCreepLane(self, creep, team)
    local pos = creep:GetAbsOrigin()
    local ax = math.abs(pos.x)
    local ay = math.abs(pos.y)
    if math.abs(ax - ay) < 1500 then
        return "mid"
    end
    if team == DOTA_TEAM_GOODGUYS then
        return ax > ay and "top" or "bot"
    end
    return ax > ay and "bot" or "top"
end
function EventNpcSpawned.isTower1Alive(self, team, lane)
    local prefix = team == DOTA_TEAM_GOODGUYS and "npc_dota_goodguys_tower" or "npc_dota_badguys_tower"
    local targetName = (prefix .. "1_") .. lane
    local towers = Entities:FindAllByClassname("npc_dota_tower")
    for ____, tower in ipairs(towers) do
        if tower:GetUnitName() == targetName and not tower:IsNull() and tower:GetHealth() > 0 then
            return true
        end
    end
    return false
end
function EventNpcSpawned.prototype.OnCreepSpawned(self, creep)
    local creepName = creep:GetName()
    if creepName == "npc_dota_roshan" then
        if self.isFirstRoshan then
            creep:Kill(nil, creep)
            self.isFirstRoshan = false
            return
        end
        for ____, abilityName in ipairs(self.roshanLevelupBaseAbilities) do
            local ability = creep:FindAbilityByName(abilityName)
            if ability then
                ability:SetLevel(self.roshanLevelBase)
            end
        end
        for ____, abilityName in ipairs(self.roshanLevelupExtraAbilities) do
            local ability = creep:FindAbilityByName(abilityName)
            local level = self:getExtraRoshanLevel()
            if ability then
                ability:SetLevel(level)
            end
        end
        if self.roshanLevelBase < 5 - 1 then
            self.roshanLevelBase = self.roshanLevelBase + 1
        end
        return
    end
end
function EventNpcSpawned.prototype.applyCreepLaneInvulnerable(self, creep, creepName)
    if creepName ~= "npc_dota_creep_lane" and creepName ~= "npc_dota_creep_siege" then
        return
    end
    if GameRules:GetDOTATime(false, false) >= ____exports.EventNpcSpawned.INVULN_CUTOFF_TIME then
        return
    end
    local team = creep:GetTeam()
    local lane = ____exports.EventNpcSpawned:getCreepLane(creep, team)
    if not lane then
        return
    end
    if not ____exports.EventNpcSpawned:isTower1Alive(team, lane) then
        return
    end
    local teamStr = team == DOTA_TEAM_GOODGUYS and "goodguys" or "badguys"
    local travelTime = ____exports.EventNpcSpawned.CREEP_T1_TRAVEL_TIMES[teamStr][lane]
    self.pendingInvuln:set(
        creep:GetEntityIndex(),
        {
            creep = creep,
            travelTime = travelTime,
            spawnPos = creep:GetAbsOrigin()
        }
    )
end
function EventNpcSpawned.prototype.getExtraRoshanLevel(self)
    local extra = 0
    if Player:GetPlayerCount() >= 2 then
        extra = extra + 1
    end
    if Player:GetPlayerCount() >= 4 then
        extra = extra + 1
    end
    if Player:GetPlayerCount() >= 6 then
        extra = extra + 1
    end
    if Player:GetPlayerCount() >= 8 then
        extra = extra + 1
    end
    return self.roshanLevelBase + extra
end
EventNpcSpawned.CREEP_T1_TRAVEL_TIMES = {goodguys = {top = 17, mid = 12, bot = 22}, badguys = {top = 22, mid = 12, bot = 17}}
EventNpcSpawned.ACTIVATION_MOVE_THRESHOLD = 100
EventNpcSpawned.INVULN_CUTOFF_TIME = 20 * 60
return ____exports
