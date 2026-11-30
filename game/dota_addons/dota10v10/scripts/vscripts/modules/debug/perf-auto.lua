local ____lualib = require("lualib_bundle")
local __TS__ArraySlice = ____lualib.__TS__ArraySlice
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local __TS__StringSplit = ____lualib.__TS__StringSplit
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__ArrayFlatMap = ____lualib.__TS__ArrayFlatMap
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith
local __TS__Iterator = ____lualib.__TS__Iterator
local Set = ____lualib.Set
local __TS__New = ____lualib.__TS__New
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__ArraySome = ____lualib.__TS__ArraySome
local Map = ____lualib.Map
local __TS__ArraySort = ____lualib.__TS__ArraySort
local __TS__StringReplace = ____lualib.__TS__StringReplace
local __TS__Number = ____lualib.__TS__Number
local __TS__ObjectEntries = ____lualib.__TS__ObjectEntries
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local __TS__ArrayReverse = ____lualib.__TS__ArrayReverse
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__ArrayPush = ____lualib.__TS__ArrayPush
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local forEachHero, setBotThinking, countFightingHeroes, runFlipSlices, afterRealSeconds, FIGHT_SPACING, respawnInPlace, FLIP_SLICES, FLIP_SETTLE_SECONDS, FLIP_MEASURE_SECONDS, FIGHT_SAMPLE_SECONDS, REAL_TIMER_POLL
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
local ____intelect_magic_resist = require("modifiers.global.intelect_magic_resist")
local modifier_intelect_magic_resist = ____intelect_magic_resist.modifier_intelect_magic_resist
local ____property_declare = require("modifiers.property.property_declare")
local property_aoe_bonus_constant_stacking = ____property_declare.property_aoe_bonus_constant_stacking
local property_attack_range_bonus = ____property_declare.property_attack_range_bonus
local property_cast_range_bonus_stacking = ____property_declare.property_cast_range_bonus_stacking
local property_health_regen_percentage = ____property_declare.property_health_regen_percentage
local property_ignore_movespeed_limit = ____property_declare.property_ignore_movespeed_limit
local property_incoming_damage_percentage = ____property_declare.property_incoming_damage_percentage
local property_lifesteal = ____property_declare.property_lifesteal
local property_mana_regen_total_percentage = ____property_declare.property_mana_regen_total_percentage
local property_slow_immune = ____property_declare.property_slow_immune
local property_spell_amplify_percentage = ____property_declare.property_spell_amplify_percentage
local property_spell_lifesteal = ____property_declare.property_spell_lifesteal
local property_status_resistance_stacking = ____property_declare.property_status_resistance_stacking
local ____GameConfig = require("modules.GameConfig")
local GameConfig = ____GameConfig.GameConfig
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____property_controller = require("modules.property.property_controller")
local PropertyController = ____property_controller.PropertyController
local ____bot_2Dpick = require("ai.bot-pick.bot-pick")
local BotPick = ____bot_2Dpick.BotPick
local ____perf_2Dprofiler = require("modules.debug.perf-profiler")
local PerfProfiler = ____perf_2Dprofiler.PerfProfiler
local ____perf_2Dconfig = require("modules.debug.perf-config")
local PERF_CONFIG = ____perf_2Dconfig.PERF_CONFIG
local ____perf_2Dbuilding_2Dmodifier = require("modules.debug.perf-building-modifier")
local modifier_perf_empty = ____perf_2Dbuilding_2Dmodifier.modifier_perf_empty
local modifier_perf_takedamage = ____perf_2Dbuilding_2Dmodifier.modifier_perf_takedamage
local ____perf_2Dsampler = require("modules.debug.perf-sampler")
local PerfSampler = ____perf_2Dsampler.PerfSampler
local ____event_2Dnpc_2Dspawned = require("modules.event.event-npc-spawned")
local applyMeleePressure = ____event_2Dnpc_2Dspawned.applyMeleePressure
local ____unit_2Dhelper = require("modules.helper.unit-helper")
local findAllUnits = ____unit_2Dhelper.findAllUnits
function forEachHero(self, callback)
    PlayerHelper:ForEachPlayer(function(____, playerId)
        local hero = PlayerResource:GetSelectedHeroEntity(playerId)
        if hero then
            callback(nil, hero, playerId)
        end
    end)
end
function setBotThinking(self, enabled)
    local ____opt_34 = GameRules.AI.BotTeam
    if ____opt_34 ~= nil then
        ____opt_34:SetNativeThinking(enabled)
    end
end
function countFightingHeroes(self)
    local fighting = 0
    forEachHero(
        nil,
        function(____, hero)
            if not hero:IsAlive() then
                return
            end
            if hero:IsAttacking() or hero:GetCurrentActiveAbility() or hero:IsChanneling() then
                fighting = fighting + 1
            end
        end
    )
    return fighting
end
function runFlipSlices(self, rep, index, done)
    if index >= FLIP_SLICES or GameRules:State_Get() >= DOTA_GAMERULES_STATE_POST_GAME then
        done(nil)
        return
    end
    local botOn = index % 2 == 1
    local name = (((("botflip_" .. (botOn and "on" or "off")) .. "#") .. rep) .. ".") .. tostring(index)
    setBotThinking(nil, botOn)
    PerfSampler:setPhase("settle")
    afterRealSeconds(
        nil,
        FLIP_SETTLE_SECONDS,
        function()
            PerfSampler:setPhase(name)
            local samples = 0
            local fighting = 0
            local sampleCount = FLIP_MEASURE_SECONDS / FIGHT_SAMPLE_SECONDS
            local sample
            sample = function()
                fighting = fighting + countFightingHeroes(nil)
                samples = samples + 1
                if samples < sampleCount then
                    afterRealSeconds(nil, FIGHT_SAMPLE_SECONDS, sample)
                    return
                end
                print((("[perf] slice name=" .. name) .. " fighting=") .. string.format("%.1f", fighting / samples))
                runFlipSlices(nil, rep, index + 1, done)
            end
            afterRealSeconds(nil, FIGHT_SAMPLE_SECONDS, sample)
        end
    )
end
function afterRealSeconds(self, seconds, callback)
    local deadline = Plat_FloatTime() + seconds
    Timers:CreateTimer({
        endTime = 0,
        useGameTime = false,
        callback = function()
            if Plat_FloatTime() < deadline then
                return REAL_TIMER_POLL
            end
            callback(nil)
            return nil
        end
    })
end
local SETTLE_SECONDS = 5
local FIGHT_SETTLE_SECONDS = 60
local EARLY_SECONDS = 30
local REALTIME_SECONDS = 120
local PROPERTY_MODIFIER_PREFIX = "modifier_player_property_"
local BOOST_XP = 250000
local bootConfig = PERF_CONFIG
if bootConfig and bootConfig.botOffset > 0 then
    local pool = BotPick.HeroPool
    local offset = bootConfig.botOffset % #pool
    local ____BotPick_1 = BotPick
    local ____array_0 = __TS__SparseArrayNew(unpack(__TS__ArraySlice(pool, offset)))
    __TS__SparseArrayPush(
        ____array_0,
        unpack(__TS__ArraySlice(pool, 0, offset))
    )
    ____BotPick_1.HeroPool = {__TS__SparseArraySpread(____array_0)}
    print((("[perf-auto] botOffset=" .. tostring(offset)) .. " first=") .. BotPick.HeroPool[1].name)
end
if bootConfig and bootConfig.botHeroes ~= "" then
    local wanted = __TS__ArrayMap(
        __TS__StringSplit(bootConfig.botHeroes, ","),
        function(____, name) return "npc_dota_hero_" .. name end
    )
    local rest = __TS__ArrayFilter(
        BotPick.HeroPool,
        function(____, hero) return not __TS__ArrayIncludes(wanted, hero.name) end
    )
    local wantedHeroes = __TS__ArrayMap(
        wanted,
        function(____, name) return __TS__ArrayFind(
            BotPick.HeroPool,
            function(____, hero) return hero.name == name end
        ) or ({name = name, roles = {}}) end
    )
    local ____BotPick_3 = BotPick
    local ____array_2 = __TS__SparseArrayNew(unpack(wantedHeroes))
    __TS__SparseArrayPush(
        ____array_2,
        unpack(rest)
    )
    ____BotPick_3.HeroPool = {__TS__SparseArraySpread(____array_2)}
    print("[perf-auto] botHeroes=" .. bootConfig.botHeroes)
end
if bootConfig and (bootConfig.radiantPlayers > 0 or bootConfig.radiantMultiplier > 0 or (bootConfig.direMultiplier or 0) > 0 or (bootConfig.towerPower or 0) > 0) then
    local config = bootConfig
    local originalPickBotHeroes = BotPick.PickBotHeroes
    BotPick.PickBotHeroes = function(self)
        if config.radiantPlayers > 0 then
            GameRules.Option.radiantPlayerNumber = config.radiantPlayers
        end
        if config.radiantMultiplier > 0 then
            GameRules.Option.radiantGoldXpMultiplier = config.radiantMultiplier
        end
        if (config.direMultiplier or 0) > 0 then
            GameRules.Option.direGoldXpMultiplier = config.direMultiplier
        end
        if (config.towerPower or 0) > 0 then
            GameRules.Option.towerPower = config.towerPower
        end
        print(((("[perf-auto] radiantPlayers=" .. tostring(GameRules.Option.radiantPlayerNumber)) .. " radiantMultiplier=") .. tostring(GameRules.Option.radiantGoldXpMultiplier)) .. ((" direMultiplier=" .. tostring(GameRules.Option.direGoldXpMultiplier)) .. " towerPower=") .. tostring(GameRules.Option.towerPower))
        originalPickBotHeroes(self)
    end
end
if bootConfig and bootConfig.maxLevel > 0 then
    local maxLevel = bootConfig.maxLevel
    local originalSetXP = GameConfig.SetMaxLevelXPRequire
    GameConfig.SetMaxLevelXPRequire = function(self)
        GameRules.Option.maxLevel = maxLevel
        originalSetXP(self)
    end
end
local function boostHeroes(self, team, withGold)
    if withGold == nil then
        withGold = true
    end
    afterRealSeconds(
        nil,
        2,
        function() return forEachHero(
            nil,
            function(____, hero)
                if team ~= nil and hero:GetTeamNumber() ~= team then
                    return
                end
                if withGold then
                    hero:ModifyGold(99999, false, DOTA_ModifyGold_Unspecified)
                end
                hero:AddExperience(
                    BOOST_XP,
                    DOTA_ModifyXP_Unspecified,
                    false,
                    false,
                    0
                )
            end
        ) end
    )
end
local function lockForts(self)
    for ____, fort in ipairs(Entities:FindAllByClassname("npc_dota_fort")) do
        fort:AddNewModifier(fort, nil, "modifier_invulnerable", {})
    end
end
local BUILDING_CLASSES = {"npc_dota_tower", "npc_dota_barracks", "npc_dota_healer", "npc_dota_fort"}
local function findBuildings(self)
    return __TS__ArrayFilter(
        __TS__ArrayFlatMap(
            BUILDING_CLASSES,
            function(____, className) return Entities:FindAllByClassname(className) end
        ),
        function(____, building) return building:IsAlive() end
    )
end
local BUILDING_MODIFIERS = {empty = modifier_perf_empty.name, takedamage = modifier_perf_takedamage.name}
local function addBuildingModifiers(self, modifierName)
    local buildings = findBuildings(nil)
    for ____, building in ipairs(buildings) do
        building:AddNewModifier(building, nil, modifierName, {})
    end
    print((("[perf] building modifiers name=" .. modifierName) .. " buildings=") .. tostring(#buildings))
end
local function removeBuildingModifiers(self, modifierName)
    for ____, building in ipairs(findBuildings(nil)) do
        building:RemoveAllModifiersOfName(modifierName)
    end
end
local botPassives = {}
local function stripBotPassives(self)
    local removed = 0
    for ____, ____value in ipairs(botPassives) do
        local hero = ____value[1]
        local name = ____value[2]
        do
            local ability = hero:FindAbilityByName(name)
            if not ability then
                goto __continue37
            end
            for ____, modifier in ipairs(hero:FindAllModifiers()) do
                if modifier:GetAbility() == ability then
                    modifier:Destroy()
                end
            end
            hero:RemoveAbilityByHandle(ability)
            removed = removed + 1
        end
        ::__continue37::
    end
    print("[perf-auto] bot passives removed=" .. tostring(removed))
end
local function removeBotPassives(self)
    botPassives = {}
    forEachHero(
        nil,
        function(____, hero, playerId)
            local record = CustomNetTables:GetTableValue(
                "bot_passive_abilities",
                tostring(playerId)
            )
            if not record then
                return
            end
            for ____, name in ipairs({record.passiveAbilityName1, record.passiveAbilityName2}) do
                local ability = hero:FindAbilityByName(name)
                if ability then
                    botPassives[#botPassives + 1] = {
                        hero,
                        name,
                        ability:GetLevel()
                    }
                end
            end
        end
    )
    stripBotPassives(nil)
end
local function restoreBotPassives(self)
    local added = 0
    for ____, ____value in ipairs(botPassives) do
        local hero = ____value[1]
        local name = ____value[2]
        local level = ____value[3]
        do
            if not IsValidEntity(hero) or hero:HasAbility(name) then
                goto __continue50
            end
            hero:AddAbility(name):SetLevel(level)
            added = added + 1
        end
        ::__continue50::
    end
    print("[perf] bot passives added=" .. tostring(added))
end
local EBB_AND_FLOW_ABILITY = "morphling_ebb_and_flow2"
local ebbAndFlowHeroes = {}
local CENTAUR_PERF = {
    awakenAbility = "special_bonus_unique_centaur_upgrade",
    awakenModifier = "modifier_special_bonus_unique_centaur_upgrade",
    shieldModifier = "modifier_special_bonus_unique_centaur_upgrade_shield",
    castAbility = "centaur_double_edge",
    castLevel = 5,
    castInterval = 3.5,
    addAwaken = function(self)
        local added = 0
        forEachHero(
            nil,
            function(____, hero)
                if hero:HasAbility(self.awakenAbility) then
                    return
                end
                local ability = hero:AddAbility(self.awakenAbility)
                if not ability then
                    return
                end
                ability:SetLevel(1)
                if not hero:HasModifier(self.awakenModifier) then
                    hero:AddNewModifier(hero, ability, self.awakenModifier, {})
                end
                added = added + 1
            end
        )
        print("[perf] awaken_centaur added=" .. tostring(added))
    end,
    removeAwaken = function(self)
        local removed = 0
        forEachHero(
            nil,
            function(____, hero)
                hero:RemoveModifierByName(self.shieldModifier)
                hero:RemoveModifierByName(self.awakenModifier)
                if not hero:HasAbility(self.awakenAbility) then
                    return
                end
                hero:RemoveAbility(self.awakenAbility)
                removed = removed + 1
            end
        )
        print("[perf] awaken_centaur removed=" .. tostring(removed))
    end,
    giveCastAbility = function(self)
        forEachHero(
            nil,
            function(____, hero)
                local ability = hero:FindAbilityByName(self.castAbility) or hero:AddAbility(self.castAbility)
                if ability ~= nil then
                    ability:SetLevel(self.castLevel)
                end
            end
        )
    end,
    cast = function(self, caster, target)
        local ability = caster:FindAbilityByName(self.castAbility)
        if not ability then
            return
        end
        ability:SetCursorCastTarget(target)
        ability:OnSpellStart()
    end
}
local function addEbbAndFlow(self)
    ebbAndFlowHeroes = {}
    local added = 0
    forEachHero(
        nil,
        function(____, hero)
            if hero:HasAbility(EBB_AND_FLOW_ABILITY) then
                return
            end
            local ability = hero:AddAbility(EBB_AND_FLOW_ABILITY)
            if not ability then
                return
            end
            ability:SetLevel(1)
            ebbAndFlowHeroes[#ebbAndFlowHeroes + 1] = hero
            added = added + 1
        end
    )
    print("[perf] ebb_and_flow added=" .. tostring(added))
end
local function removeEbbAndFlow(self)
    local removed = 0
    for ____, hero in ipairs(ebbAndFlowHeroes) do
        do
            if not IsValidEntity(hero) then
                goto __continue70
            end
            local ability = hero:FindAbilityByName(EBB_AND_FLOW_ABILITY)
            if not ability then
                goto __continue70
            end
            for ____, modifier in ipairs(hero:FindAllModifiers()) do
                if modifier:GetAbility() == ability then
                    modifier:Destroy()
                end
            end
            hero:RemoveAbilityByHandle(ability)
            removed = removed + 1
        end
        ::__continue70::
    end
    ebbAndFlowHeroes = {}
    print("[perf] ebb_and_flow removed=" .. tostring(removed))
end
local EMPTY_SLOT = "empty"
local function grantTestItems(self, list)
    local items = __TS__StringSplit(list, ",")
    local next = 0
    afterRealSeconds(
        nil,
        3,
        function() return forEachHero(
            nil,
            function(____, hero)
                do
                    local slot = DOTA_ITEM_SLOT_1
                    while slot <= DOTA_ITEM_SLOT_9 do
                        local item = hero:GetItemInSlot(slot)
                        if item then
                            UTIL_Remove(item)
                        end
                        slot = slot + 1
                    end
                end
                do
                    local i = 0
                    while i < 6 do
                        local name = items[next % #items + 1]
                        if name ~= EMPTY_SLOT then
                            hero:AddItemByName(name)
                        end
                        next = next + 1
                        i = i + 1
                    end
                end
            end
        ) end
    )
    print("[perf-auto] testItems=" .. list)
end
local function freezeGold(self)
    Timers:CreateTimer({
        endTime = 1,
        useGameTime = false,
        callback = function()
            PlayerHelper:ForEachPlayer(function(____, playerId)
                PlayerResource:SetGold(playerId, 0, true)
                PlayerResource:SetGold(playerId, 0, false)
            end)
            return 1
        end
    })
end
function ____exports.clearUnits(self, keepNeutrals)
    if keepNeutrals == nil then
        keepNeutrals = false
    end
    local removed = 0
    for ____, unit in ipairs(findAllUnits(nil, DOTA_UNIT_TARGET_BASIC)) do
        do
            if unit:IsHero() or unit:IsBuilding() or unit:IsCourier() then
                goto __continue88
            end
            if keepNeutrals and unit:IsNeutralUnitType() then
                goto __continue88
            end
            if not unit:IsCreep() and not unit:IsNeutralUnitType() and not unit:IsSummoned() then
                goto __continue88
            end
            UTIL_Remove(unit)
            removed = removed + 1
        end
        ::__continue88::
    end
    print("[perf] clearunits removed=" .. tostring(removed))
end
function ____exports.spawnUnits(self, count)
    local half = math.floor(count / 2)
    local sides = {
        {
            DOTA_TEAM_GOODGUYS,
            "npc_dota_creep_goodguys_melee",
            Vector(-600, -600, 0)
        },
        {
            DOTA_TEAM_BADGUYS,
            "npc_dota_creep_badguys_melee",
            Vector(600, 600, 0)
        }
    }
    for ____, ____value in ipairs(sides) do
        local team = ____value[1]
        local unitName = ____value[2]
        local center = ____value[3]
        do
            local i = 0
            while i < half do
                CreateUnitByName(
                    unitName,
                    center,
                    true,
                    nil,
                    nil,
                    team
                )
                i = i + 1
            end
        end
    end
    print("[perf] spawnunits count=" .. tostring(half * 2))
end
local function removePropertyModifiers(self)
    forEachHero(
        nil,
        function(____, hero)
            for ____, modifier in ipairs(hero:FindAllModifiers()) do
                if __TS__StringStartsWith(
                    modifier:GetName(),
                    PROPERTY_MODIFIER_PREFIX
                ) then
                    modifier:Destroy()
                end
            end
        end
    )
end
local stashedInventories = {}
local function stashItems(self, itemName)
    stashedInventories = {}
    local removed = 0
    forEachHero(
        nil,
        function(____, hero, playerId)
            local items = {}
            do
                local slot = DOTA_ITEM_SLOT_1
                while slot <= DOTA_ITEM_NEUTRAL_PASSIVE_SLOT do
                    do
                        local item = hero:GetItemInSlot(slot)
                        if not item or itemName and item:GetName() ~= itemName then
                            goto __continue104
                        end
                        items[#items + 1] = {
                            slot,
                            item:GetName()
                        }
                        UTIL_RemoveImmediate(item)
                        removed = removed + 1
                    end
                    ::__continue104::
                    slot = slot + 1
                end
            end
            stashedInventories[#stashedInventories + 1] = {
                hero = hero,
                playerId = playerId,
                items = items,
                gold = PlayerResource:GetGold(playerId)
            }
            PlayerResource:SetGold(playerId, 0, true)
            PlayerResource:SetGold(playerId, 0, false)
        end
    )
    print((("[perf] stash item=" .. (itemName or "all")) .. " removed=") .. tostring(removed))
end
local SUSPECT_ITEMS = {"item_sacred_six_vein", "item_swift_glove", "item_time_gem"}
local function restoreItems(self)
    for ____, ____value in ipairs(stashedInventories) do
        local hero = ____value.hero
        local playerId = ____value.playerId
        local items = ____value.items
        local gold = ____value.gold
        do
            if not IsValidEntity(hero) then
                goto __continue107
            end
            for ____, ____value in ipairs(items) do
                local slot = ____value[1]
                local name = ____value[2]
                local item = hero:AddItemByName(name)
                if item and item:GetItemSlot() ~= slot then
                    hero:SwapItems(
                        item:GetItemSlot(),
                        slot
                    )
                end
            end
            PlayerResource:SetGold(playerId, gold, false)
        end
        ::__continue107::
    end
    stashedInventories = {}
end
local function removeMagicResist(self)
    for ____, unit in ipairs(findAllUnits(nil, DOTA_UNIT_TARGET_HERO)) do
        unit:RemoveModifierByName(modifier_intelect_magic_resist.name)
    end
end
local function restoreMagicResist(self)
    forEachHero(
        nil,
        function(____, hero)
            if not hero:HasModifier(modifier_intelect_magic_resist.name) then
                hero:AddNewModifier(hero, nil, modifier_intelect_magic_resist.name, {})
            end
        end
    )
end
local FORT_LOCK_ABILITY = "fort_min_health"
local FORT_LOCK_MODIFIER = "modifier_fort_min_health"
local FORT_UNIT_NAMES = {"npc_dota_goodguys_fort", "npc_dota_badguys_fort"}
local function findForts(self)
    return __TS__ArrayFilter(
        Entities:FindAllByClassname("npc_dota_fort"),
        function(____, fort) return __TS__ArrayIncludes(
            FORT_UNIT_NAMES,
            fort:GetUnitName()
        ) end
    )
end
local function removeFortLock(self)
    local removed = 0
    for ____, fort in ipairs(findForts(nil)) do
        do
            local ability = fort:FindAbilityByName(FORT_LOCK_ABILITY)
            if not ability then
                goto __continue122
            end
            fort:RemoveModifierByName(FORT_LOCK_MODIFIER)
            fort:RemoveAbilityByHandle(ability)
            removed = removed + 1
        end
        ::__continue122::
    end
    print("[perf] nofortlock removed=" .. tostring(removed))
end
local function restoreFortLock(self)
    local restored = 0
    for ____, fort in ipairs(findForts(nil)) do
        do
            local ability = fort:FindAbilityByName(FORT_LOCK_ABILITY) or fort:AddAbility(FORT_LOCK_ABILITY)
            if not ability then
                goto __continue126
            end
            ability:SetLevel(1)
            restored = restored + 1
        end
        ::__continue126::
    end
    print("[perf] nofortlock restored=" .. tostring(restored))
end
local MELEE_PRESSURE_ABILITY = "ability_melee_pressure"
local meleeBuffHeroes = {}
local function addMeleeBuff(self)
    meleeBuffHeroes = {}
    forEachHero(
        nil,
        function(____, hero)
            if hero:HasAbility(MELEE_PRESSURE_ABILITY) then
                return
            end
            applyMeleePressure(nil, hero)
            meleeBuffHeroes[#meleeBuffHeroes + 1] = hero
        end
    )
    print("[perf] meleebuff added=" .. tostring(#meleeBuffHeroes))
end
local function removeMeleeBuff(self)
    for ____, hero in ipairs(meleeBuffHeroes) do
        do
            if not IsValidEntity(hero) then
                goto __continue133
            end
            hero:RemoveModifierByName("modifier_item_enhancement_titanic")
            hero:RemoveAbility(MELEE_PRESSURE_ABILITY)
        end
        ::__continue133::
    end
    meleeBuffHeroes = {}
end
local STUN_PULSE = {
    interval = 1,
    duration = 0.1,
    modifier = "modifier_stunned",
    timer = nil,
    heroes = {},
    count = 0,
    pulse = function(self)
        self.count = self.count + 1
        for ____, hero in __TS__Iterator(self.heroes) do
            do
                if hero:IsNull() or not hero:IsAlive() then
                    goto __continue137
                end
                hero:AddNewModifier(hero, nil, self.modifier, {duration = self.duration})
            end
            ::__continue137::
        end
        return self.interval
    end,
    start = function(self)
        self.count = 0
        local heroes = {}
        forEachHero(
            nil,
            function(____, hero)
                local ____temp_6 = #heroes + 1
                heroes[____temp_6] = hero
                return ____temp_6
            end
        )
        self.heroes = heroes
        self.timer = Timers:CreateTimer({
            endTime = self.interval,
            useGameTime = false,
            callback = function() return self:pulse() end
        })
        print("[perf] stunpulse started heroes=" .. tostring(#heroes))
    end,
    stop = function(self)
        if self.timer ~= nil then
            Timers:RemoveTimer(self.timer)
        end
        self.timer = nil
        for ____, hero in __TS__Iterator(self.heroes) do
            if not hero:IsNull() then
                hero:RemoveModifierByName(self.modifier)
            end
        end
        self.heroes = {}
        print("[perf] stunpulse stopped pulses=" .. tostring(self.count))
    end
}
local function clearWards(self, hero)
    do
        local slot = DOTA_ITEM_SLOT_1
        while slot <= DOTA_ITEM_SLOT_9 do
            local item = hero:GetItemInSlot(slot)
            if (item and item:GetName()) == "item_ward_observer" then
                UTIL_Remove(item)
            end
            slot = slot + 1
        end
    end
end
local function parkSpot(self, hero, index)
    local team = hero:GetTeamNumber()
    local gap = PERF_CONFIG and PERF_CONFIG.benchGap or 0
    if gap <= 0 then
        return HeroUtil:GetTeamFountainPosition(team)
    end
    local half = gap / 2 / math.sqrt(2)
    local center = team == DOTA_TEAM_GOODGUYS and Vector(-half, -half, 0) or Vector(half, half, 0)
    local slot = (index[team] or 0) - 4.5
    index[team] = (index[team] or 0) + 1
    return center:__add(Vector(slot * FIGHT_SPACING, -slot * FIGHT_SPACING, 0))
end
local function parkHeroes(self)
    local index = {}
    respawnInPlace = false
    PerfSampler.aiThinkDisabled = true
    SendToServerConsole("dota_creeps_no_spawning 1")
    ____exports.clearUnits(nil, true)
    forEachHero(
        nil,
        function(____, hero)
            if not hero:IsAlive() then
                hero:RespawnHero(false, false)
            end
            clearWards(nil, hero)
            local spot = parkSpot(nil, hero, index)
            if spot then
                FindClearSpaceForUnit(hero, spot, true)
            end
            hero:Stop()
        end
    )
    print("[perf-auto] idle parked gap=" .. tostring(PERF_CONFIG and PERF_CONFIG.benchGap or 0))
end
local BENCH_DAMAGE = 100
local DOT_HITS = 5
local BENCH_SCENES = {
    dmgbench = "damage",
    atkbench = "attack",
    spellbench = "spell",
    dotbench = "dot",
    dotbigbench = "dotbig",
    castbench = "cast"
}
local benchActive = false
local benchTicking = false
local function benchTarget(self, heroes, index)
    local team = heroes[index + 1]:GetTeamNumber()
    return __TS__ArrayFind(
        heroes,
        function(____, hero, offset) return offset > index and hero:GetTeamNumber() ~= team end
    ) or __TS__ArrayFind(
        heroes,
        function(____, hero) return hero:GetTeamNumber() ~= team end
    )
end
local function forEachSideHero(self, callback)
    local side = PERF_CONFIG and PERF_CONFIG.benchSide or ""
    local heroes = {}
    forEachHero(
        nil,
        function(____, hero)
            local ____temp_15 = #heroes + 1
            heroes[____temp_15] = hero
            return ____temp_15
        end
    )
    local victims = __TS__New(
        Set,
        __TS__ArrayMap(
            heroes,
            function(____, _, index) return benchTarget(nil, heroes, index) end
        )
    )
    for ____, hero in ipairs(heroes) do
        do
            if side == "victim" and not victims:has(hero) then
                goto __continue163
            end
            if side == "attacker" and victims:has(hero) then
                goto __continue163
            end
            callback(nil, hero)
        end
        ::__continue163::
    end
end
local benchMode = "damage"
local function startDamageBench(self, mode)
    benchActive = true
    benchMode = mode
    if mode == "cast" then
        CENTAUR_PERF:giveCastAbility()
    end
    if benchTicking then
        return
    end
    benchTicking = true
    local magical = false
    local lastCast = -CENTAUR_PERF.castInterval
    Timers:CreateTimer(
        0,
        function()
            if not benchActive then
                benchTicking = false
                return nil
            end
            magical = benchMode == "spell" or not magical
            local heroes = {}
            forEachHero(
                nil,
                function(____, hero)
                    local ____temp_16 = #heroes + 1
                    heroes[____temp_16] = hero
                    return ____temp_16
                end
            )
            local limit = PERF_CONFIG and PERF_CONFIG.benchAttackers or 0
            local attackers = limit > 0 and limit or #heroes
            local now = GameRules:GetGameTime()
            local castNow = benchMode == "cast" and now - lastCast >= CENTAUR_PERF.castInterval
            if castNow then
                lastCast = now
            end
            __TS__ArrayForEach(
                heroes,
                function(____, attacker, index)
                    if index >= attackers then
                        return
                    end
                    local target = benchTarget(nil, heroes, index)
                    if not target or not attacker:IsAlive() or not target:IsAlive() then
                        return
                    end
                    target:SetHealth(target:GetMaxHealth())
                    if benchMode == "attack" or benchMode == "cast" then
                        attacker:PerformAttack(
                            target,
                            true,
                            true,
                            true,
                            true,
                            false,
                            false,
                            true
                        )
                        if castNow then
                            CENTAUR_PERF:cast(attacker, target)
                        end
                        return
                    end
                    if benchMode == "dot" or benchMode == "dotbig" then
                        local damage = benchMode == "dot" and 15 or 50
                        do
                            local hit = 0
                            while hit < DOT_HITS do
                                ApplyDamage({
                                    victim = target,
                                    attacker = attacker,
                                    damage = damage,
                                    damage_type = DAMAGE_TYPE_MAGICAL,
                                    ability = attacker:GetAbilityByIndex(0)
                                })
                                hit = hit + 1
                            end
                        end
                        return
                    end
                    local ____ApplyDamage_22 = ApplyDamage
                    local ____attacker_21 = attacker
                    local ____magical_19
                    if magical then
                        ____magical_19 = DAMAGE_TYPE_MAGICAL
                    else
                        ____magical_19 = DAMAGE_TYPE_PHYSICAL
                    end
                    local ____magical_20
                    if magical then
                        ____magical_20 = attacker:GetAbilityByIndex(0)
                    else
                        ____magical_20 = nil
                    end
                    ____ApplyDamage_22({
                        victim = target,
                        attacker = ____attacker_21,
                        damage = BENCH_DAMAGE,
                        damage_type = ____magical_19,
                        ability = ____magical_20
                    })
                end
            )
            return FrameTime()
        end
    )
    print((("[perf-auto] damage bench started mode=" .. mode) .. " realAttack=") .. tostring(mode == "attack"))
end
local FIGHT_LINE = {
    [DOTA_TEAM_GOODGUYS] = Vector(-600, -600, 0),
    [DOTA_TEAM_BADGUYS] = Vector(600, 600, 0)
}
FIGHT_SPACING = 120
local function stageFight(self)
    ____exports.clearUnits(nil, true)
    local index = {}
    forEachHero(
        nil,
        function(____, hero)
            local team = hero:GetTeamNumber()
            local line = FIGHT_LINE[team]
            if not line then
                return
            end
            if not hero:IsAlive() then
                hero:RespawnHero(false, false)
            end
            clearWards(nil, hero)
            hero:SetHealth(hero:GetMaxHealth())
            hero:SetMana(hero:GetMaxMana())
            do
                local i = 0
                while i < hero:GetAbilityCount() do
                    local ____opt_23 = hero:GetAbilityByIndex(i)
                    if ____opt_23 ~= nil then
                        ____opt_23:EndCooldown()
                    end
                    i = i + 1
                end
            end
            do
                local itemSlot = DOTA_ITEM_SLOT_1
                while itemSlot <= DOTA_ITEM_SLOT_6 do
                    local ____opt_25 = hero:GetItemInSlot(itemSlot)
                    if ____opt_25 ~= nil then
                        ____opt_25:EndCooldown()
                    end
                    itemSlot = itemSlot + 1
                end
            end
            local slot = (index[team] or 0) - 4.5
            index[team] = (index[team] or 0) + 1
            FindClearSpaceForUnit(
                hero,
                line:__add(Vector(slot * FIGHT_SPACING, -slot * FIGHT_SPACING, 0)),
                true
            )
            hero:Stop()
        end
    )
    print("[perf-auto] fight staged")
end
local CREEP_BENCH = {
    COUNT = 24,
    HEALTH = 1000000,
    CENTER = Vector(-400, -400, 0),
    SPACING = 64,
    ROW_GAP = 60,
    HERO_BACK = 160
}
local CREEP_BENCH_AURAS = {"modifier_item_vladmir_2_general_aura", "modifier_item_vladmir_aura", "modifier_item_vladmir_2_enemy_aura"}
local creepBenchActive = false
local creepBenchTicking = false
local function printCreepAuraCoverage(self)
    local creeps = __TS__ArrayFilter(
        findAllUnits(nil, 18),
        function(____, unit) return unit:IsCreep() and not unit:IsNeutralUnitType() end
    )
    local counts = __TS__ArrayMap(
        CREEP_BENCH_AURAS,
        function(____, name) return (name .. "=") .. tostring(#__TS__ArrayFilter(
            creeps,
            function(____, creep) return creep:HasModifier(name) end
        )) end
    )
    print((("[perf-auto] creep bench aura creeps=" .. tostring(#creeps)) .. " ") .. table.concat(counts, " "))
end
local function startCreepBench(self)
    creepBenchActive = true
    local along = Vector(1, -1, 0):Normalized()
    local towardDire = Vector(1, 1, 0):Normalized()
    forEachHero(
        nil,
        function(____, hero)
            if hero:GetTeamNumber() ~= DOTA_TEAM_GOODGUYS then
                return
            end
            if hero:GetPlayerOwnerID() == 0 then
                return
            end
            FindClearSpaceForUnit(
                hero,
                CREEP_BENCH.CENTER:__sub(towardDire:__mul(CREEP_BENCH.HERO_BACK)),
                true
            )
            hero:Stop()
        end
    )
    local sides = {{DOTA_TEAM_GOODGUYS, "npc_dota_creep_goodguys_melee", -CREEP_BENCH.ROW_GAP}, {DOTA_TEAM_BADGUYS, "npc_dota_creep_badguys_melee", CREEP_BENCH.ROW_GAP}}
    for ____, ____value in ipairs(sides) do
        local team = ____value[1]
        local unitName = ____value[2]
        local offset = ____value[3]
        do
            local i = 0
            while i < CREEP_BENCH.COUNT do
                local slot = (i - (CREEP_BENCH.COUNT - 1) / 2) * CREEP_BENCH.SPACING
                local position = CREEP_BENCH.CENTER:__add(towardDire:__mul(offset)):__add(along:__mul(slot))
                local creep = CreateUnitByName(
                    unitName,
                    position,
                    true,
                    nil,
                    nil,
                    team
                )
                creep:SetBaseMaxHealth(CREEP_BENCH.HEALTH)
                creep:SetMaxHealth(CREEP_BENCH.HEALTH)
                creep:SetHealth(CREEP_BENCH.HEALTH)
                i = i + 1
            end
        end
    end
    print("[perf-auto] creep bench started count=" .. tostring(CREEP_BENCH.COUNT * 2))
    Timers:CreateTimer(
        3,
        function()
            if creepBenchActive then
                printCreepAuraCoverage(nil)
            end
        end
    )
    if creepBenchTicking then
        return
    end
    creepBenchTicking = true
    Timers:CreateTimer(
        0.5,
        function()
            if not creepBenchActive then
                creepBenchTicking = false
                return nil
            end
            for ____, unit in ipairs(findAllUnits(nil, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC)) do
                do
                    if unit:IsBuilding() or not unit:IsAlive() then
                        goto __continue203
                    end
                    unit:SetHealth(unit:GetMaxHealth())
                end
                ::__continue203::
            end
            return 0.5
        end
    )
end
respawnInPlace = false
local RESPAWN_DELAY = 0.1
local function respawnOnDeath(self, keys)
    if not respawnInPlace then
        return
    end
    local killed = EntIndexToHScript(keys.entindex_killed)
    if not killed or not killed:IsBaseNPC() or not killed:IsRealHero() or killed:IsReincarnating() then
        return
    end
    local hero = killed
    local position = hero:GetAbsOrigin()
    Timers:CreateTimer(
        RESPAWN_DELAY,
        function()
            if not IsValidEntity(hero) or hero:IsAlive() then
                return
            end
            hero:RespawnHero(false, false)
            FindClearSpaceForUnit(hero, position, true)
        end
    )
end
local function releaseHeroes(self)
    respawnInPlace = true
    PerfSampler.aiThinkDisabled = false
    SendToServerConsole("dota_creeps_no_spawning 0")
    print("[perf-auto] fight released")
end
local PROPERTY_LEVELS = 8
local VALUE_PROPERTIES = {
    {property_cast_range_bonus_stacking.name, 25},
    {property_spell_amplify_percentage.name, 5},
    {property_status_resistance_stacking.name, 4},
    {property_incoming_damage_percentage.name, -4},
    {property_attack_range_bonus.name, 25},
    {property_health_regen_percentage.name, 0.3},
    {property_mana_regen_total_percentage.name, 0.3},
    {property_ignore_movespeed_limit.name, 0.125},
    {property_slow_immune.name, 0.125},
    {property_aoe_bonus_constant_stacking.name, 15}
}
local DAMAGE_EVENT_PROPERTIES = {{property_lifesteal.name, 10}, {property_spell_lifesteal.name, 8}}
local addedProperties = {}
local function addProperties(self, properties)
    addedProperties = {}
    forEachHero(
        nil,
        function(____, hero)
            for ____, ____value in ipairs(properties) do
                local name = ____value[1]
                local perLevel = ____value[2]
                local modifier = hero:AddNewModifier(hero, nil, name, {value = perLevel * PROPERTY_LEVELS})
                if modifier ~= nil then
                    addedProperties[#addedProperties + 1] = modifier
                end
            end
        end
    )
    print("[perf] properties added=" .. tostring(#addedProperties))
end
local function removeProperties(self)
    for ____, modifier in ipairs(addedProperties) do
        if not modifier:IsNull() then
            modifier:Destroy()
        end
    end
    addedProperties = {}
end
local KV_PROPERTIES = __TS__ArrayMap(
    {
        "cooldown_percentage",
        "movespeed_bonus_constant",
        "bonus_vision",
        "evasion_constant",
        "magical_resistance_bonus",
        "physical_armor_bonus",
        "preattack_bonus_damage",
        "attackspeed_bonus_constant",
        "stats_strength_bonus",
        "stats_agility_bonus",
        "stats_intellect_bonus"
    },
    function(____, name) return (("modifier_player_property_" .. name) .. "_level_") .. tostring(PROPERTY_LEVELS) end
)
local PLAYER_PROPERTIES = {
    "cast_range_bonus_stacking",
    "spell_amplify_percentage",
    "status_resistance_stacking",
    "incoming_damage_percentage",
    "attack_range_bonus",
    "health_regen_percentage",
    "mana_regen_total_percentage",
    "ignore_movespeed_limit",
    "slow_immune",
    "aoe_bonus_constant_stacking",
    "cooldown_percentage",
    "movespeed_bonus_constant",
    "bonus_vision",
    "evasion_constant",
    "magical_resistance_bonus",
    "physical_armor_bonus",
    "preattack_bonus_damage",
    "attackspeed_bonus_constant",
    "stats_strength_bonus",
    "stats_agility_bonus",
    "stats_intellect_bonus"
}
local function playerPropertyModifierNames(self, name)
    local names = {"property_" .. name}
    do
        local level = 1
        while level <= PROPERTY_LEVELS do
            names[#names + 1] = (("modifier_player_property_" .. name) .. "_level_") .. tostring(level)
            level = level + 1
        end
    end
    return names
end
local function addPlayerProperties(self)
    local added = 0
    forEachHero(
        nil,
        function(____, hero)
            for ____, name in ipairs(PLAYER_PROPERTIES) do
                PropertyController:LevelupHeroProperty(hero, {name = "property_" .. name, level = PROPERTY_LEVELS})
                if __TS__ArraySome(
                    playerPropertyModifierNames(nil, name),
                    function(____, modifier) return hero:HasModifier(modifier) end
                ) then
                    added = added + 1
                end
            end
        end
    )
    print("[perf] player properties added=" .. tostring(added))
end
local function removePlayerProperties(self)
    forEachHero(
        nil,
        function(____, hero)
            for ____, name in ipairs(PLAYER_PROPERTIES) do
                for ____, modifier in ipairs(playerPropertyModifierNames(nil, name)) do
                    hero:RemoveModifierByName(modifier)
                end
            end
        end
    )
end
local kvPropertyItem
local function addKvProperties(self)
    if kvPropertyItem == nil then
        kvPropertyItem = CreateItem("item_player_modifiers", nil, nil)
    end
    local added = 0
    forEachHero(
        nil,
        function(____, hero)
            for ____, name in ipairs(KV_PROPERTIES) do
                kvPropertyItem:ApplyDataDrivenModifier(hero, hero, name, {duration = -1})
                if hero:HasModifier(name) then
                    added = added + 1
                end
            end
        end
    )
    print("[perf] kv properties added=" .. tostring(added))
end
local function removeKvProperties(self)
    forEachHero(
        nil,
        function(____, hero)
            for ____, name in ipairs(KV_PROPERTIES) do
                hero:RemoveModifierByName(name)
            end
        end
    )
end
local BOT_POWER_ABILITY = "bot_power_n6"
local BOT_POWER_MODIFIER = "modifier_bot_power"
local function removeBotPower(self)
    local removed = 0
    forEachHero(
        nil,
        function(____, hero)
            if not hero:HasModifier(BOT_POWER_MODIFIER) then
                return
            end
            hero:RemoveModifierByName(BOT_POWER_MODIFIER)
            removed = removed + 1
        end
    )
    print("[perf] bot power removed=" .. tostring(removed))
end
local function restoreBotPower(self)
    forEachHero(
        nil,
        function(____, hero)
            local ability = hero:FindAbilityByName(BOT_POWER_ABILITY)
            if ability and ability:GetLevel() > 0 and not hero:HasModifier(BOT_POWER_MODIFIER) then
                ability:ApplyDataDrivenModifier(hero, hero, BOT_POWER_MODIFIER, {})
            end
        end
    )
end
local SWAP_SLOT = DOTA_ITEM_SLOT_6
local swappedOut = {}
local SAME_ITEM = "same"
local function swapItem(self, itemName)
    swappedOut = {}
    local added = 0
    forEachSideHero(
        nil,
        function(____, hero)
            local old = hero:GetItemInSlot(SWAP_SLOT)
            local oldName = old and old:GetName()
            if old then
                UTIL_RemoveImmediate(old)
            end
            local ____temp_29
            if itemName == SAME_ITEM then
                ____temp_29 = oldName
            else
                ____temp_29 = itemName
            end
            local name = ____temp_29
            local ____temp_30
            if name == nil or name == EMPTY_SLOT then
                ____temp_30 = nil
            else
                ____temp_30 = hero:AddItemByName(name)
            end
            local item = ____temp_30
            swappedOut[#swappedOut + 1] = {hero, oldName, item}
            if not item then
                return
            end
            added = added + 1
            if item:GetItemSlot() ~= SWAP_SLOT then
                hero:SwapItems(
                    item:GetItemSlot(),
                    SWAP_SLOT
                )
            end
        end
    )
    print((((("[perf] swap item=" .. itemName) .. " heroes=") .. tostring(#swappedOut)) .. " added=") .. tostring(added))
end
local function printModifierCounts(self)
    for ____, name in ipairs(__TS__StringSplit(PERF_CONFIG and PERF_CONFIG.countModifiers or "", ",")) do
        do
            if name == "" then
                goto __continue257
            end
            local units = 0
            local instances = 0
            for ____, unit in ipairs(findAllUnits(nil, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC)) do
                local count = #unit:FindAllModifiersByName(name)
                if count > 0 then
                    units = units + 1
                end
                instances = instances + count
            end
            print((((("[perf] count modifier=" .. name) .. " units=") .. tostring(units)) .. " instances=") .. tostring(instances))
        end
        ::__continue257::
    end
end
local CENSUS_TOP = 30
local function topCounts(self, counts)
    local entries = {}
    counts:forEach(function(____, count, name)
        local ____temp_33 = #entries + 1
        entries[____temp_33] = {name, count}
        return ____temp_33
    end)
    __TS__ArraySort(
        entries,
        function(____, a, b) return b[2] - a[2] end
    )
    return table.concat(
        __TS__ArrayMap(
            __TS__ArraySlice(entries, 0, CENSUS_TOP),
            function(____, ____bindingPattern0)
                local count
                local name
                name = ____bindingPattern0[1]
                count = ____bindingPattern0[2]
                return (name .. ":") .. tostring(count)
            end
        ),
        ","
    )
end
local function addCount(self, counts, name)
    counts:set(
        name,
        (counts:get(name) or 0) + 1
    )
end
local function printCensus(self, tag)
    local total = 0
    local onHeroes = 0
    local byName = __TS__New(Map)
    local units = findAllUnits(nil, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC)
    for ____, unit in ipairs(units) do
        for ____, modifier in ipairs(unit:FindAllModifiers()) do
            total = total + 1
            if unit:IsRealHero() then
                onHeroes = onHeroes + 1
            end
            addCount(
                nil,
                byName,
                modifier:GetName()
            )
        end
    end
    local entities = 0
    local byClass = __TS__New(Map)
    do
        local entity = Entities:First()
        while entity do
            entities = entities + 1
            local className = entity:GetClassname()
            local isCustomItem = className == "item_lua" or className == "item_datadriven"
            addCount(
                nil,
                byClass,
                isCustomItem and entity:GetAbilityName() or className
            )
            entity = Entities:Next(entity)
        end
    end
    print((((((((("[perf] census tag=" .. tag) .. " units=") .. tostring(#units)) .. " total=") .. tostring(total)) .. " heroes=") .. tostring(onHeroes)) .. " top=") .. topCounts(nil, byName))
    print((((("[perf] census tag=" .. tag) .. " entities=") .. tostring(entities)) .. " top=") .. topCounts(nil, byClass))
end
local function restoreSwappedItem(self)
    printModifierCounts(nil)
    for ____, ____value in ipairs(swappedOut) do
        local hero = ____value[1]
        local name = ____value[2]
        local swapped = ____value[3]
        do
            if not IsValidEntity(hero) then
                goto __continue276
            end
            if swapped and IsValidEntity(swapped) then
                UTIL_RemoveImmediate(swapped)
            end
            if name == nil then
                goto __continue276
            end
            local item = hero:AddItemByName(name)
            if item and item:GetItemSlot() ~= SWAP_SLOT then
                hero:SwapItems(
                    item:GetItemSlot(),
                    SWAP_SLOT
                )
            end
        end
        ::__continue276::
    end
    swappedOut = {}
end
local NATIVE_MODIFIER = "native"
local function countHeroModifiers(self, modifierName)
    local count = 0
    forEachHero(
        nil,
        function(____, hero)
            count = count + #hero:FindAllModifiersByName(modifierName)
            return count
        end
    )
    return count
end
local function addItemModifier(self, itemName, modifierName, scriptFile)
    local sources = {}
    local isNative = scriptFile == NATIVE_MODIFIER
    local hasScript = scriptFile ~= nil and scriptFile ~= "" and not isNative
    if hasScript then
        LinkLuaModifier(modifierName, scriptFile, LUA_MODIFIER_MOTION_NONE)
    end
    forEachSideHero(
        nil,
        function(____, hero)
            local item = CreateItem(
                itemName,
                hero:GetPlayerOwner(),
                hero
            )
            if not item then
                return
            end
            sources[#sources + 1] = item
            if item:GetClassname() == "item_datadriven" and not hasScript and not isNative then
                item:ApplyDataDrivenModifier(hero, hero, modifierName, {duration = -1})
            else
                hero:AddNewModifier(hero, item, modifierName, {})
            end
        end
    )
    print((("[perf] item modifier=" .. modifierName) .. " added=") .. tostring(countHeroModifiers(nil, modifierName)))
    return sources
end
local function removeItemModifier(self, modifierName, sources)
    printModifierCounts(nil)
    print((("[perf] item modifier=" .. modifierName) .. " alive=") .. tostring(countHeroModifiers(nil, modifierName)))
    forEachHero(
        nil,
        function(____, hero)
            for ____, modifier in ipairs(hero:FindAllModifiersByName(modifierName)) do
                modifier:Destroy()
            end
        end
    )
    for ____, item in ipairs(sources) do
        if IsValidEntity(item) then
            UTIL_Remove(item)
        end
    end
end
local MOON_SHARD_MODIFIER = "modifier_item_moon_shard_datadriven_consumed"
local moonShards = {}
local function addMoonShards(self, count)
    moonShards = {}
    forEachHero(
        nil,
        function(____, hero)
            local item = CreateItem(
                "item_moon_shard_datadriven",
                hero:GetPlayerOwner(),
                hero
            )
            if not item then
                return
            end
            moonShards[#moonShards + 1] = item
            do
                local i = 0
                while i < count do
                    AddStacks(
                        item,
                        hero,
                        hero,
                        MOON_SHARD_MODIFIER,
                        1,
                        true
                    )
                    i = i + 1
                end
            end
        end
    )
    local stacks = 0
    local attackSpeed = 0
    forEachHero(
        nil,
        function(____, hero)
            stacks = stacks + hero:GetModifierStackCount(MOON_SHARD_MODIFIER, hero)
            attackSpeed = math.max(
                attackSpeed,
                hero:GetDisplayAttackSpeed()
            )
        end
    )
    print((((((("[perf] moonshard x" .. tostring(count)) .. " instances=") .. tostring(countHeroModifiers(nil, MOON_SHARD_MODIFIER))) .. " stacks=") .. tostring(stacks)) .. " max_attack_speed=") .. tostring(attackSpeed))
end
local function removeMoonShards(self)
    forEachHero(
        nil,
        function(____, hero)
            for ____, modifier in ipairs(hero:FindAllModifiersByName(MOON_SHARD_MODIFIER)) do
                modifier:Destroy()
            end
        end
    )
    for ____, item in ipairs(moonShards) do
        if IsValidEntity(item) then
            UTIL_Remove(item)
        end
    end
    moonShards = {}
end
local nativeBeforeCondition = true
local function disableBotThinking(self)
    local ____opt_36 = GameRules.AI.BotTeam
    local ____temp_38 = ____opt_36 and ____opt_36:IsNativeActive()
    if ____temp_38 == nil then
        ____temp_38 = true
    end
    nativeBeforeCondition = ____temp_38
    setBotThinking(nil, false)
end
local function restoreBotThinking(self)
    setBotThinking(nil, nativeBeforeCondition)
end
local ____array_45 = __TS__SparseArrayNew(
    {name = "profile", profile = true},
    {name = "botoff", setup = disableBotThinking, teardown = restoreBotThinking},
    {
        name = "aioff",
        setup = function()
            PerfSampler.aiThinkDisabled = true
            return true
        end,
        teardown = function()
            PerfSampler.aiThinkDisabled = false
            return false
        end
    },
    {
        name = "alloff",
        setup = function()
            disableBotThinking(nil)
            PerfSampler.aiThinkDisabled = true
        end,
        teardown = function()
            restoreBotThinking(nil)
            PerfSampler.aiThinkDisabled = false
        end
    },
    {
        name = "botflip",
        flip = true,
        teardown = function() return setBotThinking(nil, true) end
    },
    {
        name = "spawn200",
        setup = function() return ____exports.spawnUnits(nil, 200) end
    },
    {
        name = "noitems",
        setup = function() return stashItems(nil) end,
        teardown = restoreItems
    },
    unpack(__TS__ArrayMap(
        SUSPECT_ITEMS,
        function(____, itemName) return {
            name = "no_" .. itemName,
            setup = function() return stashItems(nil, itemName) end,
            teardown = restoreItems
        } end
    ))
)
__TS__SparseArrayPush(
    ____array_45,
    {name = "nomagicres", setup = removeMagicResist, teardown = restoreMagicResist},
    {name = "nofortlock", setup = removeFortLock, teardown = restoreFortLock},
    {
        name = "prop_lua",
        setup = function() return addProperties(nil, VALUE_PROPERTIES) end,
        teardown = removeProperties
    },
    unpack(__TS__ArrayMap(
        VALUE_PROPERTIES,
        function(____, property) return {
            name = "lua_" .. __TS__StringReplace(property[1], "property_", ""),
            setup = function() return addProperties(nil, {property}) end,
            teardown = removeProperties
        } end
    ))
)
__TS__SparseArrayPush(
    ____array_45,
    {name = "prop_kv", setup = addKvProperties, teardown = removeKvProperties},
    {name = "prop_player", setup = addPlayerProperties, teardown = removePlayerProperties},
    {name = "nobotpower", setup = removeBotPower, teardown = restoreBotPower},
    {name = "botpassives", setup = restoreBotPassives, teardown = stripBotPassives},
    {name = "ebb_and_flow", setup = addEbbAndFlow, teardown = removeEbbAndFlow},
    {
        name = "prop_takedamage",
        setup = function() return addProperties(nil, DAMAGE_EVENT_PROPERTIES) end,
        teardown = removeProperties
    },
    unpack(__TS__ArrayMap(
        {SAME_ITEM, EMPTY_SLOT},
        function(____, mode) return {
            name = "swap_" .. mode,
            setup = function() return swapItem(nil, mode) end,
            teardown = restoreSwappedItem
        } end
    ))
)
__TS__SparseArrayPush(
    ____array_45,
    unpack(__TS__ArrayMap(
        __TS__ArrayFilter(
            __TS__StringSplit(PERF_CONFIG and PERF_CONFIG.itemModifiers or "", ","),
            function(____, entry) return entry ~= "" end
        ),
        function(____, entry)
            local itemName, modifierName, scriptFile = unpack(__TS__StringSplit(entry, ":"))
            local sources = {}
            return {
                name = "mod_" .. modifierName,
                setup = function()
                    sources = addItemModifier(nil, itemName, modifierName, scriptFile)
                    return sources
                end,
                teardown = function() return removeItemModifier(nil, modifierName, sources) end
            }
        end
    ))
)
__TS__SparseArrayPush(
    ____array_45,
    unpack(__TS__ArrayMap(
        __TS__ArrayFilter(
            __TS__StringSplit(PERF_CONFIG and PERF_CONFIG.swapItems or "", ","),
            function(____, itemName) return itemName ~= "" end
        ),
        function(____, itemName) return {
            name = "swap_" .. itemName,
            setup = function() return swapItem(nil, itemName) end,
            teardown = restoreSwappedItem
        } end
    ))
)
__TS__SparseArrayPush(
    ____array_45,
    {
        name = "awaken_centaur",
        setup = function() return CENTAUR_PERF:addAwaken() end,
        teardown = function() return CENTAUR_PERF:removeAwaken() end
    },
    {name = "meleebuff", setup = addMeleeBuff, teardown = removeMeleeBuff},
    {
        name = "stunpulse",
        setup = function() return STUN_PULSE:start() end,
        teardown = function() return STUN_PULSE:stop() end
    },
    unpack(__TS__ArrayMap(
        __TS__StringSplit(PERF_CONFIG and PERF_CONFIG.moonStacks or "1,10,30", ","),
        function(____, count) return {
            name = "moonshard_x" .. count,
            setup = function() return addMoonShards(
                nil,
                __TS__Number(count)
            ) end,
            teardown = removeMoonShards
        } end
    ))
)
__TS__SparseArrayPush(
    ____array_45,
    {
        name = "paused",
        setup = function() return PauseGame(true) end,
        teardown = function() return PauseGame(false) end
    },
    unpack(__TS__ArrayMap(
        __TS__ObjectEntries(BUILDING_MODIFIERS),
        function(____, ____bindingPattern0)
            local modifierName
            local suffix
            suffix = ____bindingPattern0[1]
            modifierName = ____bindingPattern0[2]
            return {
                name = "bld_" .. suffix,
                setup = function() return addBuildingModifiers(nil, modifierName) end,
                teardown = function() return removeBuildingModifiers(nil, modifierName) end
            }
        end
    ))
)
local CONDITIONS = {__TS__SparseArraySpread(____array_45)}
local function findCondition(self, name)
    if not __TS__StringIncludes(name, "+") then
        return __TS__ArrayFind(
            CONDITIONS,
            function(____, c) return c.name == name end
        )
    end
    local parts = __TS__ArrayMap(
        __TS__StringSplit(name, "+"),
        function(____, part) return __TS__ArrayFind(
            CONDITIONS,
            function(____, c) return c.name == part end
        ) end
    )
    if __TS__ArraySome(
        parts,
        function(____, part) return part == nil end
    ) then
        return nil
    end
    local found = parts
    return {
        name = name,
        setup = function() return __TS__ArrayForEach(
            found,
            function(____, part)
                local ____this_47
                ____this_47 = part
                local ____opt_46 = ____this_47.setup
                return ____opt_46 and ____opt_46(____this_47)
            end
        ) end,
        teardown = function() return __TS__ArrayForEach(
            __TS__ArrayReverse({unpack(found)}),
            function(____, part)
                local ____this_49
                ____this_49 = part
                local ____opt_48 = ____this_49.teardown
                return ____opt_48 and ____opt_48(____this_49)
            end
        ) end
    }
end
local function shuffled(self, items)
    local result = {unpack(items)}
    do
        local i = #result - 1
        while i > 0 do
            local j = RandomInt(0, i)
            local ____temp_50 = {result[j + 1], result[i + 1]}
            result[i + 1] = ____temp_50[1]
            result[j + 1] = ____temp_50[2]
            i = i - 1
        end
    end
    return result
end
local function buildSteps(self, conditions, reps, repStart, includeTail, scene)
    local steps = {}
    local prefix = scene and scene.name .. "-" or ""
    local extra = scene and ({scene = scene.name}) or ({})
    local baselineIndex = 0
    local function nextBaseline(____, rep)
        local ____rep_51 = rep
        baselineIndex = baselineIndex + 1
        return (((prefix .. "baseline#") .. tostring(____rep_51)) .. ".") .. tostring(baselineIndex)
    end
    do
        local rep = repStart
        while rep < repStart + reps do
            local before = nextBaseline(nil, rep)
            steps[#steps + 1] = __TS__ObjectAssign({name = before, ref = before}, extra)
            for ____, condition in ipairs(shuffled(nil, conditions)) do
                local after = nextBaseline(nil, rep)
                steps[#steps + 1] = __TS__ObjectAssign(
                    {},
                    condition,
                    extra,
                    {
                        name = ((prefix .. condition.name) .. "#") .. tostring(rep),
                        ref = (before .. ",") .. after
                    }
                )
                steps[#steps + 1] = __TS__ObjectAssign({name = after, ref = after}, extra)
                before = after
            end
            rep = rep + 1
        end
    end
    if not includeTail then
        return steps
    end
    __TS__ArrayPush(steps, {name = "final", ref = "final"}, {name = "noproperty", ref = "final", setup = removePropertyModifiers}, {name = "clearunits", ref = "noproperty", setup = ____exports.clearUnits})
    return steps
end
--- 性能自动测试：按控制变量逐段切换条件并采样，全程输出到控制台，供汇总脚本生成对照表。
____exports.PerfAuto = __TS__Class()
local PerfAuto = ____exports.PerfAuto
PerfAuto.name = "PerfAuto"
function PerfAuto.prototype.____constructor(self)
end
function PerfAuto.onGameInProgress(self)
    local config = self.config
    if not config then
        return
    end
    if config.radiantMultiplier > 0 then
        GameRules.Option.radiantGoldXpMultiplier = config.radiantMultiplier
    end
    if (config.direMultiplier or 0) > 0 then
        GameRules.Option.direGoldXpMultiplier = config.direMultiplier
    end
    if config.radiantPlayers == 0 or config.radiantPlayers >= 10 then
        forEachHero(
            nil,
            function(____, hero, playerId)
                if PlayerHelper:IsHumanPlayerByPlayerId(playerId) then
                    GameRules.AI:EnableAI(hero)
                end
            end
        )
    end
    local hasTestItems = config.testItems ~= nil and config.testItems ~= ""
    if config.boost then
        boostHeroes(nil, nil, not hasTestItems)
        lockForts(nil)
    elseif config.radiantBoost == true then
        boostHeroes(nil, DOTA_TEAM_GOODGUYS, not hasTestItems)
    end
    if hasTestItems then
        grantTestItems(nil, config.testItems)
        freezeGold(nil)
    end
    if config.scenes ~= nil and config.scenes ~= "" then
        setBotThinking(nil, false)
        PerfSampler.aiThinkDisabled = true
        afterRealSeconds(nil, 3, removeBotPassives)
        ListenToGameEvent(
            "entity_killed",
            function(keys) return respawnOnDeath(nil, keys) end,
            nil
        )
    end
    ListenToGameEvent(
        "game_rules_state_change",
        function()
            if GameRules:State_Get() == DOTA_GAMERULES_STATE_POST_GAME then
                self:finish(true, config.quitOnDone)
            end
        end,
        nil
    )
    PerfSampler:start()
    PauseGame(true)
    afterRealSeconds(
        nil,
        1,
        function() return PauseGame(false) end
    )
    PerfSampler:setPhase("early")
    Timers:CreateTimer(
        EARLY_SECONDS,
        function()
            if config.mode == "soak" then
                self:soak(config)
                return
            end
            PerfSampler:setPhase("warmup")
            SendToServerConsole("host_timescale " .. tostring(config.timescale))
            Timers:CreateTimer(
                5,
                function()
                    if GameRules:GetDOTATime(false, false) < config.warmupMinutes * 60 then
                        return 5
                    end
                    self:run(config)
                    return nil
                end
            )
        end
    )
end
function PerfAuto.soak(self, config)
    PerfSampler:setPhase("soak")
    SendToServerConsole("host_timescale " .. tostring(config.soakTimescale))
    Timers:CreateTimer(
        5,
        function()
            local gameOver = GameRules:State_Get() >= DOTA_GAMERULES_STATE_POST_GAME
            if not gameOver and GameRules:GetDOTATime(false, false) < config.soakMinutes * 60 then
                return 5
            end
            if gameOver then
                self:finish(gameOver, config.quitOnDone)
                return nil
            end
            PerfSampler:setPhase("realtime")
            SendToServerConsole("host_timescale 1")
            Timers:CreateTimer(
                REALTIME_SECONDS,
                function() return self:finish(false, config.quitOnDone) end
            )
            return nil
        end
    )
end
function PerfAuto.printHeroSummary(self)
    for ____, hero in ipairs(HeroList:GetAllHeroes()) do
        do
            if not hero:IsRealHero() then
                goto __continue390
            end
            local playerId = hero:GetPlayerOwnerID()
            print((((("[perf-heroes] team=" .. tostring(hero:GetTeamNumber())) .. " ") .. __TS__StringReplace(
                hero:GetUnitName(),
                "npc_dota_hero_",
                ""
            )) .. ((" level=" .. tostring(hero:GetLevel())) .. " networth=") .. tostring(PlayerResource:GetNetWorth(playerId))) .. ((" kills=" .. tostring(PlayerResource:GetKills(playerId))) .. " deaths=") .. tostring(PlayerResource:GetDeaths(playerId)))
        end
        ::__continue390::
    end
    for ____, team in ipairs({DOTA_TEAM_GOODGUYS, DOTA_TEAM_BADGUYS}) do
        local towers = #__TS__ArrayFilter(
            Entities:FindAllByClassname("npc_dota_tower"),
            function(____, tower) return tower:GetTeamNumber() == team and tower:IsAlive() end
        )
        print((("[perf-heroes] team=" .. tostring(team)) .. " towers_alive=") .. tostring(towers))
    end
end
function PerfAuto.finish(self, gameOver, quitOnDone)
    if self.finished then
        return
    end
    self.finished = true
    self.running = false
    SendToServerConsole("host_timescale 1")
    self:printHeroSummary()
    PerfSampler:setPhase("done")
    print(gameOver and "[perf-auto] aborted reason=game_over" or "[perf-auto] done")
    if quitOnDone then
        SendToServerConsole("quit")
    end
end
function PerfAuto.run(self, config)
    if self.running then
        return
    end
    self.running = true
    PerfSampler:start()
    SendToServerConsole("vprof_on")
    local wanted = config.conditions and config.conditions ~= "all" and __TS__StringSplit(config.conditions, ",") or nil
    local conditions = wanted and __TS__ArrayFilter(
        __TS__ArrayMap(wanted, findCondition),
        function(____, c) return c ~= nil end
    ) or CONDITIONS
    local scenes = config.scenes ~= nil and config.scenes ~= "" and __TS__StringSplit(config.scenes, ",") or nil
    local steps = scenes and __TS__ArrayFlatMap(
        scenes,
        function(____, name) return buildSteps(
            nil,
            conditions,
            config.reps,
            config.repStart,
            false,
            {name = name}
        ) end
    ) or buildSteps(
        nil,
        conditions,
        config.reps,
        config.repStart,
        config.includeTail
    )
    print((((((("[perf-auto] begin phaseSeconds=" .. tostring(config.phaseSeconds)) .. " reps=") .. tostring(config.reps)) .. " measureTimescale=") .. tostring(config.measureTimescale)) .. " steps=") .. tostring(#steps))
    self:runStep(steps, 0, config)
end
function PerfAuto.runStep(self, steps, index, config)
    local step = steps[index + 1]
    local gameOver = GameRules:State_Get() >= DOTA_GAMERULES_STATE_POST_GAME
    if not step or gameOver then
        self:finish(gameOver, config.quitOnDone)
        return
    end
    local timescale = step.timescale or config.measureTimescale
    SendToServerConsole("host_timescale " .. tostring(timescale))
    local ____temp_52
    if step.scene == nil then
        ____temp_52 = nil
    else
        ____temp_52 = BENCH_SCENES[step.scene]
    end
    local benchScene = ____temp_52
    local bench = benchScene ~= nil
    local creepBench = step.scene == "creepbench"
    if step.scene == "idle" or bench or creepBench then
        parkHeroes(nil)
    end
    if benchScene ~= nil then
        startDamageBench(nil, benchScene)
    else
        benchActive = false
    end
    if creepBench then
        startCreepBench(nil)
    else
        creepBenchActive = false
    end
    local ____temp_55 = step.scene == "fight"
    if ____temp_55 then
        local ____opt_53 = steps[index]
        ____temp_55 = (____opt_53 and ____opt_53.scene) ~= "fight"
    end
    local enteringFight = ____temp_55
    if enteringFight then
        releaseHeroes(nil)
    end
    if step.scene == "fight" then
        stageFight(nil)
    end
    local ____opt_56 = step.setup
    if ____opt_56 ~= nil then
        ____opt_56(step)
    end
    PerfSampler:setPhase("settle")
    afterRealSeconds(
        nil,
        enteringFight and FIGHT_SETTLE_SECONDS or SETTLE_SECONDS,
        function()
            print((((("[perf-auto] step name=" .. step.name) .. " ref=") .. step.ref) .. " timescale=") .. tostring(timescale))
            local function next()
                if (PERF_CONFIG and PERF_CONFIG.census) == true then
                    printCensus(nil, step.name)
                end
                local ____opt_60 = step.teardown
                if ____opt_60 ~= nil then
                    ____opt_60(step)
                end
                self:runStep(steps, index + 1, config)
            end
            if step.flip then
                runFlipSlices(
                    nil,
                    __TS__StringSplit(step.name, "#")[2],
                    0,
                    next
                )
                return
            end
            PerfSampler:setPhase(step.name)
            SendToServerConsole("vprof_reset")
            if step.profile then
                PerfProfiler:start()
            end
            afterRealSeconds(
                nil,
                config.phaseSeconds,
                function()
                    if step.profile then
                        PerfProfiler:stop(step.name)
                    end
                    print("[perf-vprof-mark] phase=" .. step.name)
                    SendToServerConsole("vprof_generate_report")
                    next(nil)
                end
            )
        end
    )
end
PerfAuto.config = PERF_CONFIG
PerfAuto.running = false
PerfAuto.finished = false
FLIP_SLICES = 20
FLIP_SETTLE_SECONDS = 1
FLIP_MEASURE_SECONDS = 5
FIGHT_SAMPLE_SECONDS = 0.5
REAL_TIMER_POLL = 0.1
return ____exports
