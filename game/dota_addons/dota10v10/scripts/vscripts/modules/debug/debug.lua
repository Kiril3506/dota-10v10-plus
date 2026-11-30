local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__StringSplit = ____lualib.__TS__StringSplit
local __TS__ArraySlice = ____lualib.__TS__ArraySlice
local __TS__Number = ____lualib.__TS__Number
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____specs = require("ai.ability.specs.index")
local registerAbilitySpecs = ____specs.registerAbilitySpecs
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____event_2Dplayer_2Ddisconnect = require("modules.event.event-player-disconnect")
local EventPlayerDisconnect = ____event_2Dplayer_2Ddisconnect.EventPlayerDisconnect
local ____game_2Dend = require("modules.event.game-end.game-end")
local GameEnd = ____game_2Dend.GameEnd
local ____modifier_2Dhelper = require("modules.helper.modifier-helper")
local ModifierHelper = ____modifier_2Dhelper.ModifierHelper
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____debug_2Dcmd = require("modules.debug.debug-cmd")
local CMD = ____debug_2Dcmd.CMD
local ____debug_2Ditem_2Dhelper = require("modules.debug.debug-item-helper")
local handleGlobalItemDebugCommand = ____debug_2Ditem_2Dhelper.handleGlobalItemDebugCommand
local ____debug_2Dtest_2Dcmd = require("modules.debug.debug-test-cmd")
local handleTestDebugCommand = ____debug_2Dtest_2Dcmd.handleTestDebugCommand
local ____perf_2Dcmd = require("modules.debug.perf-cmd")
local handlePerfDebugCommand = ____perf_2Dcmd.handlePerfDebugCommand
____exports.Debug = __TS__Class()
local Debug = ____exports.Debug
Debug.name = "Debug"
function Debug.prototype.____constructor(self)
    self.DebugEnabled = false
    self.OnlineDebugWhiteList = {136407523, 916506173, 385130282, 116431158}
    self.DebugEnabled = IsInToolsMode()
    ListenToGameEvent(
        "player_chat",
        function(____, keys) return self:OnPlayerChat(keys) end,
        self
    )
end
function Debug.prototype.OnPlayerChat(self, keys)
    local steamid = PlayerResource:GetSteamAccountID(keys.playerid)
    if not __TS__ArrayIncludes(self.OnlineDebugWhiteList, steamid) then
        return
    end
    local strs = __TS__StringSplit(keys.text, " ")
    local cmd = strs[1]
    local args = __TS__ArraySlice(strs, 1)
    if cmd == "-debug" then
        self.DebugEnabled = not self.DebugEnabled
    end
    if not self.DebugEnabled then
        return
    end
    if cmd == CMD.S then
        local playerId = keys.playerid
        local stuns = PlayerResource:GetStuns(playerId)
        local healing = PlayerResource:GetHealing(playerId)
        local damageTaken = PlayerHelper:GetDamageTaken(playerId)
        self:log((((("控制：" .. tostring(stuns)) .. " 治疗：") .. tostring(healing)) .. " 承受伤害：") .. tostring(damageTaken))
    end
    if cmd == CMD.D then
        local playerId = keys.playerid
        local damage = PlayerResource:GetRawPlayerDamage(playerId)
        self:log((("Player " .. tostring(playerId)) .. " damage: ") .. tostring(damage))
    end
    if cmd == CMD.V then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        local pos = hero:GetAbsOrigin()
        local vectorString = ((((("Vector(" .. tostring(math.floor(pos.x))) .. ", ") .. tostring(math.floor(pos.y))) .. ", ") .. tostring(math.floor(pos.z))) .. ")"
        self:log("当前位置: " .. vectorString)
    end
    if cmd == CMD.M then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        local modifiers = hero:FindAllModifiers()
        for ____, modifier in ipairs(modifiers) do
            self:log(modifier:GetName())
        end
    end
    if cmd == CMD.A then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        local abilities = hero:GetAbilityCount()
        self:log("abilities: " .. tostring(abilities))
        do
            local i = 0
            while i < abilities do
                do
                    local ability = hero:GetAbilityByIndex(i)
                    if not ability then
                        goto __continue18
                    end
                    self:log(ability:GetName())
                end
                ::__continue18::
                i = i + 1
            end
        end
    end
    if cmd == CMD.REFRESH_AI then
        self:log("REFRESH_AI")
        registerAbilitySpecs(nil)
        PlayerHelper:ForEachPlayer(function(____, playerId)
            local hero = PlayerResource:GetSelectedHeroEntity(playerId)
            if not hero then
                return
            end
            self:removeModifierList(hero)
            GameRules.AI:EnableAI(hero)
        end)
    end
    if cmd == CMD.TIME then
        self:log("Time: " .. tostring(Time()))
        self:log("GameTime: " .. tostring(GameRules:GetGameTime()))
        self:log("GetDOTATime: " .. tostring(GameRules:GetDOTATime(false, true)))
    end
    if cmd == CMD.G then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        hero:ModifyGold(99999, false, DOTA_ModifyGold_Unspecified)
        hero:AddExperience(
            99999,
            DOTA_ModifyXP_Unspecified,
            false,
            true,
            0
        )
        local ____opt_0 = hero:GetItemInSlot(15)
        if ____opt_0 ~= nil then
            ____opt_0:EndCooldown()
        end
    end
    if cmd == CMD.G_ALL then
        PlayerHelper:ForEachPlayer(function(____, playerId)
            local hero = PlayerResource:GetSelectedHeroEntity(playerId)
            if not hero then
                return
            end
            hero:ModifyGold(50000, false, DOTA_ModifyGold_Unspecified)
            hero:AddExperience(
                50000,
                DOTA_ModifyXP_Unspecified,
                false,
                true,
                0
            )
        end)
    end
    if cmd == CMD.L then
        PlayerHelper:ForEachPlayer(function(____, playerId)
            local hero = PlayerResource:GetSelectedHeroEntity(playerId)
            if not hero then
                return
            end
            hero:ModifyGold(5000, false, DOTA_ModifyGold_Unspecified)
            hero:AddExperience(
                5000,
                DOTA_ModifyXP_Unspecified,
                false,
                true,
                0
            )
        end)
    end
    if cmd == CMD.L_ALL then
        do
            local i = 0
            while i < 30 do
                Timers:CreateTimer(
                    i * 3,
                    function()
                        PlayerHelper:ForEachPlayer(function(____, playerId)
                            local hero = PlayerResource:GetSelectedHeroEntity(playerId)
                            if not hero then
                                return
                            end
                            hero:HeroLevelUp(true)
                            hero:ModifyGold(5000, false, DOTA_ModifyGold_Unspecified)
                        end)
                    end
                )
                i = i + 1
            end
        end
    end
    if cmd == CMD.BOT_THINKING_ENABLE then
        local ____opt_2 = GameRules.AI.BotTeam
        if ____opt_2 ~= nil then
            ____opt_2:SetNativeThinking(true)
        end
    end
    if cmd == CMD.BOT_THINKING_DISABLE then
        local ____opt_4 = GameRules.AI.BotTeam
        if ____opt_4 ~= nil then
            ____opt_4:SetNativeThinking(false)
        end
    end
    handlePerfDebugCommand(nil, cmd, args)
    handleTestDebugCommand(
        nil,
        cmd,
        args,
        PlayerResource:GetSelectedHeroEntity(keys.playerid)
    )
    handleGlobalItemDebugCommand(nil, cmd)
    if cmd == CMD.ADD_ITEM_ALL then
        local itemName = args[1]
        PlayerHelper:ForEachPlayer(function(____, playerId)
            local hero = PlayerResource:GetSelectedHeroEntity(playerId)
            if not hero then
                return
            end
            hero:AddItemByName(itemName)
        end)
    end
    if cmd == CMD.RM_ITEM then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        local itemName = args[1]
        local item = hero:FindItemInInventory(itemName)
        UTIL_RemoveImmediate(item)
    end
    if cmd == CMD.REPLACE_NEUTRAL_ITEM then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        local item = hero:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
        if item then
            UTIL_RemoveImmediate(item)
        end
        local itemName = args[1]
        hero:AddItemByName(itemName)
    end
    if cmd == CMD.REPLACE_ENHANCE_ITEM then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        local item = hero:GetItemInSlot(DOTA_ITEM_NEUTRAL_PASSIVE_SLOT)
        if item then
            UTIL_RemoveImmediate(item)
        end
        local itemName = args[1]
        hero:AddItemByName(itemName)
    end
    if cmd == CMD.REPLACE_ITEM_ALL then
        local itemName = args[1]
        PlayerHelper:ForEachPlayer(function(____, playerId)
            local hero = PlayerResource:GetSelectedHeroEntity(playerId)
            if not hero then
                return
            end
            do
                local i = 0
                while i < 6 do
                    local item = hero:GetItemInSlot(i)
                    if item then
                        UTIL_RemoveImmediate(item)
                    end
                    hero:AddItemByName(itemName)
                    i = i + 1
                end
            end
        end)
    end
    if cmd == CMD.REPLACE_ITEM_LIST then
        local itemNameList = {
            "item_beast_shield",
            "item_beast_shield",
            "item_beast_shield",
            "item_magic_crit_blade",
            "item_magic_crit_blade",
            "item_magic_crit_blade"
        }
        PlayerHelper:ForEachPlayer(function(____, playerId)
            local hero = PlayerResource:GetSelectedHeroEntity(playerId)
            if not hero then
                return
            end
            do
                local i = 0
                while i < 6 do
                    local item = hero:GetItemInSlot(i)
                    if item then
                        UTIL_RemoveImmediate(item)
                    end
                    hero:AddItemByName(itemNameList[i + 1])
                    i = i + 1
                end
            end
        end)
    end
    if cmd == CMD.REMOVE_ITEM_ALL then
        PlayerHelper:ForEachPlayer(function(____, playerId)
            local hero = PlayerResource:GetSelectedHeroEntity(playerId)
            if not hero then
                return
            end
            do
                local i = 0
                while i < 6 do
                    local item = hero:GetItemInSlot(i)
                    if item then
                        UTIL_RemoveImmediate(item)
                    end
                    i = i + 1
                end
            end
        end)
    end
    if cmd == CMD.LOTTERY then
        GameRules.Lottery.Ability:initLotteryAll()
    end
    if cmd == CMD.END then
        GameEnd.gameEndTriggered = false
        GameEnd.settled = false
        local ____GameEnd_7 = GameEnd
        local ____GameEnd_OnGameEnd_8 = GameEnd.OnGameEnd
        local ____temp_6
        if args[1] == "3" then
            ____temp_6 = DOTA_TEAM_BADGUYS
        else
            ____temp_6 = DOTA_TEAM_GOODGUYS
        end
        ____GameEnd_OnGameEnd_8(____GameEnd_7, ____temp_6)
    end
    if cmd == CMD.DISCONNECT then
        EventPlayerDisconnect:Simulate(
            keys.playerid,
            __TS__Number(args[1] or 0)
        )
    end
    if cmd == CMD.TREASURE then
        GameRules.Treasure:debugSpawnInitial()
    end
    if cmd == CMD.PICK_ITEM then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        GameRules.Lottery.Item:onTriggered(hero)
    end
    if cmd == CMD.KILL then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        hero:Kill(nil, hero)
    end
    if cmd == CMD.KILL_ALL then
        PlayerHelper:ForEachPlayer(function(____, playerId)
            local hero = PlayerResource:GetSelectedHeroEntity(playerId)
            if not hero then
                return
            end
            hero:Kill(nil, hero)
        end)
    end
    if __TS__StringStartsWith(cmd, CMD.GET_KEY_V3) then
        local version = args[1]
        local key = GetDedicatedServerKeyV3(version)
        self:log((version .. ": ") .. key)
    end
    if __TS__StringStartsWith(cmd, CMD.MODIFIER_ADD) then
        local modifierName = args[1]
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if hero then
            hero:AddNewModifier(hero, nil, modifierName, {})
        end
    end
    if __TS__StringStartsWith(cmd, CMD.MODIFIER_REMOVE) then
        local modifierName = args[1]
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if hero then
            hero:RemoveModifierByName(modifierName)
        end
    end
    local modiferCount = 50
    if __TS__StringStartsWith(cmd, CMD.MODIFIER_ADD_All) then
        local modifierName = args[1]
        PlayerHelper:ForEachPlayer(function(____, playerId)
            local hero = PlayerResource:GetSelectedHeroEntity(playerId)
            if hero then
                do
                    local i = 0
                    while i < modiferCount do
                        hero:AddNewModifier(hero, nil, modifierName, {})
                        i = i + 1
                    end
                end
            end
        end)
    end
    if __TS__StringStartsWith(cmd, CMD.MODIFIER_ADD_DATADRIVE_All) then
        local modifierName = args[1]
        PlayerHelper:ForEachPlayer(function(____, playerId)
            local hero = PlayerResource:GetSelectedHeroEntity(playerId)
            if hero then
                do
                    local i = 0
                    while i < modiferCount do
                        ModifierHelper:applyItemDataDrivenModifier(hero, hero, modifierName)
                        i = i + 1
                    end
                end
            end
        end)
    end
    if __TS__StringStartsWith(cmd, CMD.MODIFIER_REMOVE_All) then
        local modifierName = args[1]
        PlayerHelper:ForEachPlayer(function(____, playerId)
            local hero = PlayerResource:GetSelectedHeroEntity(playerId)
            if hero then
                do
                    local i = 0
                    while i < modiferCount do
                        hero:RemoveModifierByName(modifierName)
                        i = i + 1
                    end
                end
            end
        end)
    end
    if cmd == CMD.RESET_ABILITY then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        do
            local i = 0
            while i < 16 do
                local ability = hero:GetAbilityByIndex(i)
                if ability then
                    ability:SetLevel(0)
                end
                i = i + 1
            end
        end
    end
    if cmd == CMD.REFRESH_BUYBACK then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        hero:SetBuybackCooldownTime(0)
    end
    if cmd == CMD.DAMAGE_PURE then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        local damage = __TS__Number(args[1])
        ApplyDamage({
            attacker = hero,
            victim = hero,
            damage = damage,
            damage_type = DAMAGE_TYPE_PURE,
            ability = nil,
            damage_flags = DOTA_DAMAGE_FLAG_NONE
        })
    end
    if cmd == CMD.HP_LOSS then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        hero:SetHealth(hero:GetHealth() * 0.1)
    end
    if cmd == CMD.MP_LOSS then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        hero:SetMana(hero:GetMana() * 0.1)
    end
    if cmd == CMD.STUN then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        local duration = __TS__Number(args[1] or 5)
        hero:AddNewModifier(hero, nil, "modifier_stunned", {duration = duration})
    end
    if cmd == CMD.SILENCE then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        local duration = __TS__Number(args[1] or 5)
        hero:AddNewModifier(hero, nil, "modifier_silence", {duration = duration})
    end
    if cmd == CMD.ROOT then
        local hero = PlayerResource:GetSelectedHeroEntity(keys.playerid)
        if not hero then
            return
        end
        local duration = __TS__Number(args[1] or 5)
        hero:AddNewModifier(hero, nil, "modifier_rooted", {duration = duration})
    end
end
function Debug.prototype.log(self, message)
    print("[Debug] " .. message)
    Say(
        HeroList:GetHero(0),
        message,
        false
    )
end
function Debug.prototype.removeModifierList(self, hero)
    local modifierNames = {"modifier_item_aghanims_shard", "modifier_item_wings_of_haste_consumed", "modifier_item_ultimate_scepter_2_consumed"}
    for ____, modifierName in ipairs(modifierNames) do
        if hero:HasModifier(modifierName) then
            hero:RemoveModifierByName(modifierName)
        end
    end
end
Debug = __TS__DecorateLegacy({reloadable}, Debug)
____exports.Debug = Debug
return ____exports
