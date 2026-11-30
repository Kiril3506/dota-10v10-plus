local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ObjectValues = ____lualib.__TS__ObjectValues
local __TS__StringSplit = ____lualib.__TS__StringSplit
local __TS__StringReplace = ____lualib.__TS__StringReplace
local __TS__Iterator = ____lualib.__TS__Iterator
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____dragon_2Dwish_2Dfilter = require("modules.filter.dragon-wish-filter")
local DragonWishFilter = ____dragon_2Dwish_2Dfilter.DragonWishFilter
local ____perf_2Dsampler = require("modules.debug.perf-sampler")
local PerfSampler = ____perf_2Dsampler.PerfSampler
local THINK_NAME = "bot_order_probe"
local SAMPLE_INTERVAL = 1
local REPORT_EVERY = 10
local IDLE_MOVE_DISTANCE = 50
local NEARBY_RADIUS = 1200
local LOW_HEALTH_PCT = 30
local ORDER_METHODS = {
    "CastAbilityNoTarget",
    "CastAbilityOnPosition",
    "CastAbilityOnTarget",
    "CastAbilityToggle",
    "CastAbilityImmediately",
    "MoveToPosition",
    "MoveToPositionAggressive",
    "MoveToTargetToAttack",
    "MoveToNPC",
    "PickupRune",
    "PickupDroppedItem",
    "Stop",
    "Hold"
}
local BUILDING_CLASSES = {"npc_dota_tower", "npc_dota_barracks", "npc_dota_fort"}
local THREAT_RADIUS = 900
local DEFENDER_RADIUS = 2500
local AI_MODIFIER_NAMES = {"BotBaseAIModifier", "tinker_ai_modifier"}
local ORDER_NAMES = __TS__New(Map, {
    {DOTA_UNIT_ORDER_MOVE_TO_POSITION, "move_pos"},
    {DOTA_UNIT_ORDER_MOVE_TO_TARGET, "move_target"},
    {DOTA_UNIT_ORDER_ATTACK_MOVE, "attack_move"},
    {DOTA_UNIT_ORDER_ATTACK_TARGET, "attack"},
    {DOTA_UNIT_ORDER_CAST_POSITION, "cast_pos"},
    {DOTA_UNIT_ORDER_CAST_TARGET, "cast_target"},
    {DOTA_UNIT_ORDER_CAST_TARGET_TREE, "cast_tree"},
    {DOTA_UNIT_ORDER_CAST_NO_TARGET, "cast_none"},
    {DOTA_UNIT_ORDER_CAST_TOGGLE, "cast_toggle"},
    {DOTA_UNIT_ORDER_HOLD_POSITION, "hold"},
    {DOTA_UNIT_ORDER_TRAIN_ABILITY, "train"},
    {DOTA_UNIT_ORDER_PICKUP_ITEM, "pickup_item"},
    {DOTA_UNIT_ORDER_PICKUP_RUNE, "pickup_rune"},
    {DOTA_UNIT_ORDER_PURCHASE_ITEM, "purchase"},
    {DOTA_UNIT_ORDER_SELL_ITEM, "sell"},
    {DOTA_UNIT_ORDER_MOVE_ITEM, "move_item"},
    {DOTA_UNIT_ORDER_CAST_TOGGLE_AUTO, "autocast"},
    {DOTA_UNIT_ORDER_STOP, "stop"},
    {DOTA_UNIT_ORDER_BUYBACK, "buyback"},
    {DOTA_UNIT_ORDER_GLYPH, "glyph"},
    {DOTA_UNIT_ORDER_MOVE_TO_DIRECTION, "move_dir"},
    {DOTA_UNIT_ORDER_PATROL, "patrol"},
    {DOTA_UNIT_ORDER_CONTINUE, "continue"}
})
local scriptOrderDepth = 0
local scriptOrders = 0
local scriptOrdersFiltered = 0
local nativeOrders = 0
local humanOrders = 0
local nativeTypeCounts = __TS__New(Map)
local aliveSeconds = 0
local idleSeconds = 0
local samples = 0
local lastPositions = __TS__New(Map)
local segmentPhase = ""
local segmentSamples = 0
local segmentStart = 0
local segment = __TS__New(Map)
local fountains = __TS__New(Map)
local function count(self, category, key, amount)
    if amount == nil then
        amount = 1
    end
    local bucket = segment:get(category)
    if not bucket then
        bucket = __TS__New(Map)
        segment:set(category, bucket)
    end
    bucket:set(
        key,
        (bucket:get(key) or 0) + amount
    )
end
local function isBot(self, playerId)
    if _G.PlayerResource == nil then
        return false
    end
    return PlayerResource:IsValidPlayerID(playerId) and PlayerResource:IsFakeClient(playerId)
end
local function firstUnit(self, args)
    local unitIndex = __TS__ObjectValues(args.units)[1]
    if unitIndex == nil then
        return nil
    end
    return EntIndexToHScript(unitIndex)
end
local function unitKind(self, unit)
    if unit:IsRealHero() then
        return "hero"
    end
    if unit:IsIllusion() then
        return "illusion_" .. unit:GetUnitName()
    end
    if unit:IsCourier() then
        return "courier"
    end
    return "summon_" .. unit:GetUnitName()
end
local function targetKind(self, target, ____self)
    if not target:IsBaseNPC() then
        return "tree"
    end
    local side = target:GetTeamNumber() == ____self:GetTeamNumber() and "ally_" or ""
    if target:IsRealHero() then
        return side .. "hero"
    end
    if target:IsBuilding() or target:IsTower() then
        return side .. "bldg"
    end
    if target:IsNeutralUnitType() or target:GetTeamNumber() == DOTA_TEAM_NEUTRALS then
        return "neutral"
    end
    if target:IsCourier() then
        return side .. "courier"
    end
    if target:IsCreep() then
        return side .. "creep"
    end
    return side .. "unit"
end
local function distanceBucket(self, distance)
    if distance < 300 then
        return "d0"
    end
    if distance < 800 then
        return "d1"
    end
    if distance < 1500 then
        return "d2"
    end
    return "d3"
end
local function describeOrder(self, args, unit)
    local orderName = ORDER_NAMES:get(args.order_type) or "o" .. tostring(args.order_type)
    local target = "none"
    local distance = ""
    local ____temp_0
    if args.entindex_target > 0 then
        ____temp_0 = EntIndexToHScript(args.entindex_target)
    else
        ____temp_0 = nil
    end
    local targetEntity = ____temp_0
    if targetEntity and targetEntity.IsBaseNPC and targetEntity:IsBaseNPC() then
        target = targetKind(nil, targetEntity, unit)
        distance = distanceBucket(
            nil,
            unit:GetRangeToUnit(targetEntity)
        )
    elseif args.position_x ~= 0 or args.position_y ~= 0 then
        target = "pos"
        local position = Vector(args.position_x, args.position_y, 0)
        distance = distanceBucket(
            nil,
            position:__sub(unit:GetAbsOrigin()):Length2D()
        )
    end
    return ((((unitKind(nil, unit) .. ".") .. orderName) .. ".") .. target) .. (distance == "" and "" or "." .. distance)
end
local function abilityName(self, args)
    if args.entindex_ability <= 0 then
        return nil
    end
    local ability = EntIndexToHScript(args.entindex_ability)
    return ability and ability:GetAbilityName()
end
local function recordFilteredOrder(self, args)
    local unit = firstUnit(nil, args)
    local owner = unit and unit:GetPlayerOwnerID() or args.issuer_player_id_const
    if scriptOrderDepth > 0 then
        scriptOrdersFiltered = scriptOrdersFiltered + 1
        if unit then
            count(
                nil,
                "sorder",
                describeOrder(nil, args, unit)
            )
        end
        return
    end
    if not isBot(nil, owner) then
        humanOrders = humanOrders + 1
        return
    end
    nativeOrders = nativeOrders + 1
    nativeTypeCounts:set(
        args.order_type,
        (nativeTypeCounts:get(args.order_type) or 0) + 1
    )
    if not unit then
        return
    end
    count(
        nil,
        "norder",
        describeOrder(nil, args, unit)
    )
    local name = abilityName(nil, args)
    if name ~= nil then
        count(nil, "ncast", name)
    end
end
local DEBUG_LIB = _G.debug
local function markScriptOrder(self, call)
    scriptOrders = scriptOrders + 1
    local caller = DEBUG_LIB and DEBUG_LIB.getinfo(3, "Sl")
    if caller and caller.short_src ~= nil then
        local ____opt_5 = table.remove(__TS__StringSplit(caller.short_src, "\\"))
        if ____opt_5 ~= nil then
            local ____opt_6 = table.remove(__TS__StringSplit(caller.short_src, "\\"))
            ____opt_5 = table.remove(____opt_6 and __TS__StringSplit(
                table.remove(__TS__StringSplit(caller.short_src, "\\")),
                "/"
            ))
        end
        local fileName = ____opt_5
        count(
            nil,
            "site",
            (tostring(fileName) .. ":") .. tostring(caller.currentline)
        )
    end
    scriptOrderDepth = scriptOrderDepth + 1
    local result = call(nil)
    scriptOrderDepth = scriptOrderDepth - 1
    return result
end
local function fountainOf(self, team)
    if fountains.size == 0 then
        for ____, fountain in ipairs(Entities:FindAllByClassname("ent_dota_fountain")) do
            fountains:set(
                fountain:GetTeamNumber(),
                fountain:GetAbsOrigin()
            )
        end
    end
    return fountains:get(team)
end
local function regionOf(self, team, pos)
    local own = fountainOf(nil, team)
    local ____fountainOf_10 = fountainOf
    local ____temp_9
    if team == DOTA_TEAM_GOODGUYS then
        ____temp_9 = DOTA_TEAM_BADGUYS
    else
        ____temp_9 = DOTA_TEAM_GOODGUYS
    end
    local enemy = ____fountainOf_10(nil, ____temp_9)
    if not own or not enemy then
        return "unknown"
    end
    local toOwn = pos:__sub(own):Length2D()
    local ratio = toOwn / (toOwn + pos:__sub(enemy):Length2D())
    return "r" .. tostring(math.min(
        9,
        math.floor(ratio * 10)
    ))
end
local function teamName(self, team)
    return team == DOTA_TEAM_GOODGUYS and "radiant" or "dire"
end
local function countHeroes(self, team, pos, radius, teamFilter)
    local units = FindUnitsInRadius(
        team,
        pos,
        nil,
        radius,
        teamFilter,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD,
        FIND_ANY_ORDER,
        false
    )
    local heroes = 0
    for ____, unit in ipairs(units) do
        if unit:IsRealHero() and unit:IsAlive() then
            heroes = heroes + 1
        end
    end
    return heroes
end
local function sampleDefense(self)
    for ____, className in ipairs(BUILDING_CLASSES) do
        for ____, building in ipairs(Entities:FindAllByClassname(className)) do
            do
                if not building:IsAlive() then
                    goto __continue49
                end
                local team = building:GetTeamNumber()
                local pos = building:GetAbsOrigin()
                local attackers = countHeroes(
                    nil,
                    team,
                    pos,
                    THREAT_RADIUS,
                    DOTA_UNIT_TARGET_TEAM_ENEMY
                )
                if attackers == 0 then
                    goto __continue49
                end
                local defenders = countHeroes(
                    nil,
                    team,
                    pos,
                    DEFENDER_RADIUS,
                    DOTA_UNIT_TARGET_TEAM_FRIENDLY
                )
                local defenderBucket = defenders == 0 and "def0" or (defenders <= 2 and "def1-2" or "def3+")
                local kind = __TS__StringReplace(className, "npc_dota_", "")
                count(
                    nil,
                    "defend",
                    (((((kind .. ".") .. regionOf(nil, team, pos)) .. ".") .. defenderBucket) .. ".") .. teamName(nil, team)
                )
                count(nil, "defend_ratio", kind .. ".attackers", attackers)
                count(nil, "defend_ratio", kind .. ".defenders", defenders)
            end
            ::__continue49::
        end
    end
end
local function situationOf(self, hero, pos)
    local units = FindUnitsInRadius(
        hero:GetTeamNumber(),
        pos,
        nil,
        NEARBY_RADIUS,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING,
        DOTA_UNIT_TARGET_FLAG_NO_INVIS,
        FIND_ANY_ORDER,
        false
    )
    local building = false
    local creep = false
    local neutral = false
    for ____, unit in ipairs(units) do
        if unit:IsRealHero() then
            return "fight"
        end
        if unit:IsBuilding() or unit:IsTower() then
            building = true
        elseif unit:GetTeamNumber() == DOTA_TEAM_NEUTRALS then
            neutral = true
        elseif unit:IsCreep() then
            creep = true
        end
    end
    if building then
        return "tower"
    end
    if creep then
        return "wave"
    end
    if neutral then
        return "jungle"
    end
    return "free"
end
local function actionOf(self, hero, moved)
    if hero:IsChanneling() or hero:GetCurrentActiveAbility() ~= nil then
        return "cast"
    end
    if hero:IsAttacking() then
        local target = hero:GetAttackTarget()
        return target and "atk_" .. targetKind(nil, target, hero) or "atk"
    end
    if moved >= IDLE_MOVE_DISTANCE then
        return "move"
    end
    return "idle"
end
local function aiModeOf(self, hero)
    for ____, name in ipairs(AI_MODIFIER_NAMES) do
        local modifier = hero:FindModifierByName(name)
        if modifier then
            return modifier.mode or "none"
        end
    end
    return "none"
end
local function sampleBots(self)
    do
        local id = 0
        while id < DOTA_MAX_TEAM_PLAYERS do
            do
                local playerId = id
                if not isBot(nil, playerId) then
                    goto __continue73
                end
                local hero = PlayerResource:GetSelectedHeroEntity(playerId)
                if not hero or not hero:IsAlive() then
                    lastPositions:delete(playerId)
                    if hero then
                        count(nil, "meta", "dead_s")
                    end
                    goto __continue73
                end
                local pos = hero:GetAbsOrigin()
                local last = lastPositions:get(playerId)
                lastPositions:set(playerId, pos)
                if not last then
                    goto __continue73
                end
                local moved = pos:__sub(last):Length2D()
                local action = actionOf(nil, hero, moved)
                aliveSeconds = aliveSeconds + 1
                if action == "idle" then
                    idleSeconds = idleSeconds + 1
                end
                local region = regionOf(
                    nil,
                    hero:GetTeamNumber(),
                    pos
                )
                local situation = situationOf(nil, hero, pos)
                count(nil, "meta", "alive_s")
                count(nil, "act", (((region .. ".") .. situation) .. ".") .. action)
                count(
                    nil,
                    "team",
                    (((teamName(
                        nil,
                        hero:GetTeamNumber()
                    ) .. ".") .. region) .. ".") .. action
                )
                count(
                    nil,
                    "mode",
                    (aiModeOf(nil, hero) .. ".") .. action
                )
                if hero:GetHealthPercent() < LOW_HEALTH_PCT then
                    local own = fountainOf(
                        nil,
                        hero:GetTeamNumber()
                    )
                    local retreating = own ~= nil and pos:__sub(own):Length2D() < last:__sub(own):Length2D() - 50
                    count(nil, "lowhp", (situation .. ".") .. (retreating and "retreat" or action))
                end
                if hero:GetManaPercent() < LOW_HEALTH_PCT then
                    count(nil, "meta", "lowmana_s")
                end
            end
            ::__continue73::
            id = id + 1
        end
    end
end
local function botHeroOf(self, entityIndex)
    local unit = EntIndexToHScript(entityIndex)
    if not unit or not unit.IsBaseNPC or not unit:IsBaseNPC() or not unit:IsRealHero() then
        return nil
    end
    return isBot(
        nil,
        unit:GetPlayerOwnerID()
    ) and unit or nil
end
local function listenEvents(self)
    ListenToGameEvent(
        "dota_player_used_ability",
        function(event)
            if isBot(nil, event.PlayerID) then
                count(nil, "used", event.abilityname)
            end
        end,
        nil
    )
    ListenToGameEvent(
        "dota_item_purchased",
        function(event)
            if isBot(nil, event.PlayerID) then
                count(nil, "buy", event.itemname)
            end
        end,
        nil
    )
    ListenToGameEvent(
        "dota_rune_activated_server",
        function(event)
            if isBot(nil, event.PlayerID) then
                count(
                    nil,
                    "event",
                    "rune_" .. tostring(event.rune)
                )
            end
        end,
        nil
    )
    ListenToGameEvent(
        "dota_buyback",
        function(event)
            if isBot(nil, event.player_id) then
                count(nil, "event", "buyback")
            end
        end,
        nil
    )
    ListenToGameEvent(
        "entity_killed",
        function(event)
            if botHeroOf(nil, event.entindex_killed) then
                count(nil, "event", "death")
            end
            local attacker = EntIndexToHScript(event.entindex_attacker)
            if not attacker or not attacker.IsBaseNPC or not attacker:IsBaseNPC() then
                return
            end
            if not isBot(
                nil,
                attacker:GetPlayerOwnerID()
            ) then
                return
            end
            local killed = EntIndexToHScript(event.entindex_killed)
            if not killed or not killed.IsBaseNPC or not killed:IsBaseNPC() then
                return
            end
            local kind = killed:GetUnitName() == "npc_dota_roshan" and "roshan" or targetKind(nil, killed, attacker)
            count(nil, "event", "kill_" .. kind)
        end,
        nil
    )
end
local function flushSegment(self)
    if segmentPhase ~= "" and segmentSamples > 0 then
        print((((("[bot-probe-seg] phase=" .. segmentPhase) .. " cat=meta seconds=") .. tostring(math.floor(GameRules:GetGameTime() - segmentStart))) .. " samples=") .. tostring(segmentSamples))
        for ____, ____value in __TS__Iterator(segment) do
            local category = ____value[1]
            local bucket = ____value[2]
            local parts = {}
            for ____, ____value in __TS__Iterator(bucket) do
                local key = ____value[1]
                local value = ____value[2]
                parts[#parts + 1] = (key .. "=") .. tostring(value)
            end
            print((((("[bot-probe-seg] phase=" .. segmentPhase) .. " cat=") .. category) .. " ") .. table.concat(parts, " "))
        end
    end
    segment:clear()
    segmentSamples = 0
    segmentStart = GameRules:GetGameTime()
    segmentPhase = PerfSampler.phase
end
local function formatTypeCounts(self)
    local parts = {}
    for ____, ____value in __TS__Iterator(nativeTypeCounts) do
        local orderType = ____value[1]
        local orderCount = ____value[2]
        parts[#parts + 1] = (tostring(orderType) .. ":") .. tostring(orderCount)
    end
    return table.concat(parts, ",")
end
local function report(self)
    local idlePct = aliveSeconds > 0 and math.floor(idleSeconds / aliveSeconds * 100) or 0
    print((((((((((((((("[bot-probe] phase=" .. PerfSampler.phase) .. " script=") .. tostring(scriptOrders)) .. " script_filtered=") .. tostring(scriptOrdersFiltered)) .. " native=") .. tostring(nativeOrders)) .. " human=") .. tostring(humanOrders)) .. " idle=") .. tostring(idlePct)) .. "% alive_s=") .. tostring(aliveSeconds)) .. " types=") .. formatTypeCounts(nil))
    scriptOrders = 0
    scriptOrdersFiltered = 0
    nativeOrders = 0
    humanOrders = 0
    nativeTypeCounts:clear()
    aliveSeconds = 0
    idleSeconds = 0
end
--- 工具模式观察工具：区分脚本与原生 bot 的指令，按秒采样 bot 的动作与局面，并按性能测试的 phase 分段汇总输出。
-- 通过替换全局函数与类方法在运行时挂载，不改动被观测的业务代码。
____exports.BotOrderProbe = __TS__Class()
local BotOrderProbe = ____exports.BotOrderProbe
BotOrderProbe.name = "BotOrderProbe"
function BotOrderProbe.prototype.____constructor(self)
end
function BotOrderProbe.install(self)
    if self.installed then
        return
    end
    self.installed = true
    local originalExecute = ExecuteOrderFromTable
    _G.ExecuteOrderFromTable = function(order)
        markScriptOrder(
            nil,
            function() return originalExecute(order) end
        )
    end
    local npcClass = CDOTA_BaseNPC
    for ____, method in ipairs(ORDER_METHODS) do
        do
            local originalMethod = npcClass[method]
            if originalMethod == nil then
                goto __continue112
            end
            npcClass[method] = function(self, ...)
                local args = {...}
                return markScriptOrder(
                    nil,
                    function() return originalMethod(
                        self,
                        unpack(args)
                    ) end
                )
            end
        end
        ::__continue112::
    end
    local proto = DragonWishFilter.prototype
    local originalFilter = proto.filterOrder
    proto.filterOrder = function(self, args)
        recordFilteredOrder(nil, args)
        return originalFilter(self, args)
    end
    listenEvents(nil)
    segmentPhase = PerfSampler.phase
    segmentStart = GameRules:GetGameTime()
    GameRules:GetGameModeEntity():SetContextThink(
        THINK_NAME,
        function()
            if PerfSampler.phase ~= segmentPhase then
                flushSegment(nil)
            end
            sampleBots(nil)
            sampleDefense(nil)
            segmentSamples = segmentSamples + 1
            samples = samples + 1
            if samples % REPORT_EVERY == 0 then
                report(nil)
            end
            return SAMPLE_INTERVAL
        end,
        SAMPLE_INTERVAL
    )
end
BotOrderProbe.installed = false
return ____exports
