local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__NumberToFixed = ____lualib.__TS__NumberToFixed
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayPushArray = ____lualib.__TS__ArrayPushArray
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__Number = ____lualib.__TS__Number
local ____exports = {}
local ____cast_2Dcondition = require("ai.action.cast-condition")
local IsAbilityBehavior = ____cast_2Dcondition.IsAbilityBehavior
local ____debug_2Dcmd = require("modules.debug.debug-cmd")
local CMD = ____debug_2Dcmd.CMD
local WATCH_INTERVAL = 0.1
local DUMMY_UNIT = "npc_dota_hero_target_dummy"
local dummies = {}
local watched = __TS__New(Map)
local watching = false
local function log(self, message)
    print((("[test] t=" .. __TS__NumberToFixed(
        GameRules:GetDOTATime(false, true),
        1
    )) .. " ") .. message)
end
local function readValues(self, unit)
    local values = __TS__New(Map)
    values:set(
        "hp",
        math.floor(unit:GetHealth())
    )
    values:set(
        "mp",
        math.floor(unit:GetMana())
    )
    values:set(
        "ms",
        math.floor(unit:GetIdealSpeed())
    )
    if unit:IsHero() then
        values:set(
            "str",
            math.floor(unit:GetStrength())
        )
        values:set(
            "agi",
            math.floor(unit:GetAgility())
        )
        values:set(
            "int",
            math.floor(unit:GetIntellect(false))
        )
        values:set(
            "amp",
            math.floor(unit:GetSpellAmplification(false) * 100)
        )
    end
    return values
end
local function readModifiers(self, unit)
    local modifiers = __TS__New(Map)
    for ____, modifier in ipairs(unit:FindAllModifiers()) do
        local name = modifier:GetName()
        modifiers:set(
            name,
            (modifiers:get(name) or 0) + 1
        )
    end
    return modifiers
end
local function unitLabel(self, unit)
    return (unit:GetUnitName() .. "#") .. tostring(unit:entindex())
end
local function pct(self, value)
    return __TS__NumberToFixed(value * 100, 1) .. "%"
end
--- 按类别分行输出单位能从引擎读到的全部数值，用于对照伤害、增益的实测结果。
local function logStat(self, unit)
    local label = unitLabel(nil, unit)
    log(
        nil,
        ((((((((("stat " .. label) .. " base lvl=") .. tostring(unit:GetLevel())) .. " hp=") .. tostring(math.floor(unit:GetHealth()))) .. "/") .. tostring(unit:GetMaxHealth())) .. ((" mp=" .. tostring(math.floor(unit:GetMana()))) .. "/") .. tostring(math.floor(unit:GetMaxMana()))) .. ((" hpRegen=" .. __TS__NumberToFixed(
            unit:GetHealthRegen(),
            1
        )) .. " mpRegen=") .. __TS__NumberToFixed(
            unit:GetManaRegen(),
            1
        )) .. ((" ms=" .. tostring(math.floor(unit:GetIdealSpeed()))) .. " baseMs=") .. tostring(unit:GetBaseMoveSpeed())
    )
    if unit:IsHero() then
        log(
            nil,
            (((((((("stat " .. label) .. " attr str=") .. tostring(math.floor(unit:GetStrength()))) .. "(") .. tostring(unit:GetBaseStrength())) .. ")") .. (((" agi=" .. tostring(math.floor(unit:GetAgility()))) .. "(") .. tostring(unit:GetBaseAgility())) .. ")") .. (((" int=" .. tostring(math.floor(unit:GetIntellect(false)))) .. "(") .. tostring(unit:GetBaseIntellect())) .. ")") .. " primary=" .. tostring(math.floor(unit:GetPrimaryStatValue()))
        )
    end
    log(
        nil,
        (((((("stat " .. label) .. " attack dmg=") .. tostring(math.floor(unit:GetAverageTrueAttackDamage(nil)))) .. ((" baseDmg=" .. tostring(unit:GetBaseDamageMin())) .. "-") .. tostring(unit:GetBaseDamageMax())) .. ((" as=" .. tostring(math.floor(unit:GetDisplayAttackSpeed()))) .. " aps=") .. __TS__NumberToFixed(
            unit:GetAttacksPerSecond(false),
            2
        )) .. " range=" .. tostring(math.floor(unit:Script_GetAttackRange()))) .. " evasion=" .. pct(
            nil,
            unit:GetEvasion()
        )
    )
    log(
        nil,
        (((("stat " .. label) .. " defense armor=") .. __TS__NumberToFixed(
            unit:GetPhysicalArmorValue(false),
            1
        )) .. " mres=" .. pct(
            nil,
            unit:Script_GetMagicalArmorValue(nil)
        )) .. " statusRes=" .. pct(
            nil,
            unit:GetStatusResistance()
        )
    )
    log(
        nil,
        ((("stat " .. label) .. " spell amp=") .. pct(
            nil,
            unit:GetSpellAmplification(false)
        )) .. ((" castRange=+" .. tostring(unit:GetCastRangeBonus())) .. " cdr=") .. __TS__NumberToFixed(
            unit:GetCooldownReduction(),
            3
        )
    )
    if unit:IsHero() then
        local items = {}
        do
            local slot = 0
            while slot < 6 do
                local item = unit:GetItemInSlot(slot)
                if item then
                    items[#items + 1] = (item:GetName() .. ":cd=") .. __TS__NumberToFixed(
                        item:GetCooldownTimeRemaining(),
                        1
                    )
                end
                slot = slot + 1
            end
        end
        log(
            nil,
            (("stat " .. label) .. " items ") .. table.concat(items, " ")
        )
    end
end
local function diffUnit(self, unit, before)
    local label = unitLabel(nil, unit)
    local modifiers = readModifiers(nil, unit)
    modifiers:forEach(function(____, count, name)
        if (before.modifiers:get(name) or 0) >= count then
            return
        end
        local ____opt_0 = unit:FindModifierByName(name)
        local remaining = ____opt_0 and ____opt_0:GetRemainingTime() or -1
        log(
            nil,
            (((("watch " .. label) .. " +") .. name) .. " dur=") .. (remaining < 0 and "inf" or __TS__NumberToFixed(remaining, 2))
        )
    end)
    before.modifiers:forEach(function(____, count, name)
        if (modifiers:get(name) or 0) < count then
            log(nil, (("watch " .. label) .. " -") .. name)
        end
    end)
    local values = readValues(nil, unit)
    values:forEach(function(____, value, key)
        local old = before.values:get(key)
        if old == nil or old == value then
            return
        end
        local delta = value - old
        local regen = key == "hp" and unit:GetHealthRegen() or (key == "mp" and unit:GetManaRegen() or nil)
        if regen ~= nil and delta > 0 and delta <= regen * WATCH_INTERVAL + 1 then
            return
        end
        log(
            nil,
            (((((((((("watch " .. label) .. " ") .. key) .. " ") .. tostring(old)) .. "->") .. tostring(value)) .. " (") .. (delta > 0 and "+" or "")) .. tostring(delta)) .. ")"
        )
    end)
    return {modifiers = modifiers, values = values}
end
local function addWatch(self, unit)
    watched:set(
        unit:entindex(),
        {
            modifiers = readModifiers(nil, unit),
            values = readValues(nil, unit)
        }
    )
    local pos = unit:GetAbsOrigin()
    log(
        nil,
        (((((("watch start " .. unitLabel(nil, unit)) .. " pos=") .. tostring(math.floor(pos.x))) .. ",") .. tostring(math.floor(pos.y))) .. " armor=" .. __TS__NumberToFixed(
            unit:GetPhysicalArmorValue(false),
            1
        )) .. " mres=" .. pct(
            nil,
            unit:Script_GetMagicalArmorValue(nil)
        )
    )
end
local function startWatch(self, hero, radius)
    watched:clear()
    local units = {
        hero,
        unpack(__TS__ArrayFilter(
            dummies,
            function(____, dummy) return IsValidEntity(dummy) end
        ))
    }
    if radius > 0 then
        local enemies = FindUnitsInRadius(
            hero:GetTeamNumber(),
            hero:GetAbsOrigin(),
            nil,
            radius,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING,
            DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
            FIND_CLOSEST,
            false
        )
        __TS__ArrayPushArray(units, enemies)
    end
    __TS__ArrayForEach(units, addWatch)
    watching = true
    Timers:CreateTimer(
        WATCH_INTERVAL,
        function()
            if not watching then
                return nil
            end
            watched:forEach(function(____, before, index)
                local unit = EntIndexToHScript(index)
                if not unit or not IsValidEntity(unit) then
                    log(
                        nil,
                        ("watch #" .. tostring(index)) .. " removed"
                    )
                    watched:delete(index)
                    return
                end
                watched:set(
                    index,
                    diffUnit(nil, unit, before)
                )
            end)
            return WATCH_INTERVAL
        end
    )
end
--- 在指定位置刷一个中立训练假人，同时被双方视为敌人。
function ____exports.spawnTargetDummy(self, playerId, position)
    PrecacheUnitByNameAsync(
        DUMMY_UNIT,
        function()
            local dummy = CreateUnitByName(
                DUMMY_UNIT,
                position,
                true,
                nil,
                nil,
                DOTA_TEAM_NEUTRALS
            )
            dummy:SetControllableByPlayer(playerId, false)
            dummy:Hold()
            dummy:SetIdleAcquire(false)
            dummy:SetAcquisitionRange(0)
            dummies[#dummies + 1] = dummy
            log(
                nil,
                "dummy " .. unitLabel(nil, dummy)
            )
            if watching then
                addWatch(nil, dummy)
            end
        end
    )
end
local function lastDummy(self)
    do
        local i = #dummies - 1
        while i >= 0 do
            if IsValidEntity(dummies[i + 1]) and dummies[i + 1]:IsAlive() then
                return dummies[i + 1]
            end
            i = i - 1
        end
    end
    return nil
end
local function castByCommand(self, hero, args)
    local name, xArg, yArg = unpack(args)
    local ability = hero:FindItemInInventory(name) or hero:FindAbilityByName(name)
    if not ability then
        log(nil, ("cast " .. name) .. " not found")
        return
    end
    local order = {
        UnitIndex = hero:entindex(),
        AbilityIndex = ability:entindex(),
        OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
        Queue = false
    }
    if xArg == "@dummy" then
        local dummy = lastDummy(nil)
        if not dummy then
            log(nil, ("cast " .. name) .. " no dummy")
            return
        end
        if IsAbilityBehavior(nil, ability, DOTA_ABILITY_BEHAVIOR_POINT) then
            order.OrderType = DOTA_UNIT_ORDER_CAST_POSITION
            order.Position = dummy:GetAbsOrigin()
        else
            order.OrderType = DOTA_UNIT_ORDER_CAST_TARGET
            order.TargetIndex = dummy:entindex()
        end
    elseif xArg ~= nil and yArg ~= nil then
        order.OrderType = DOTA_UNIT_ORDER_CAST_POSITION
        order.Position = hero:GetAbsOrigin():__add(Vector(
            __TS__Number(xArg),
            __TS__Number(yArg),
            0
        ))
    end
    ExecuteOrderFromTable(order)
    log(nil, "cast " .. name)
end
function ____exports.handleTestDebugCommand(self, cmd, args, hero)
    if not IsInToolsMode() or not hero then
        return
    end
    if cmd == CMD.STAT then
        logStat(nil, hero)
        local playerId = hero:GetPlayerOwnerID()
        __TS__ArrayForEach(
            __TS__ArrayFilter(
                HeroList:GetAllHeroes(),
                function(____, other) return other ~= hero and other:GetPlayerOwnerID() == playerId end
            ),
            logStat
        )
        __TS__ArrayForEach(
            __TS__ArrayFilter(
                dummies,
                function(____, dummy) return IsValidEntity(dummy) end
            ),
            logStat
        )
    end
    if cmd == CMD.WATCH then
        if watching then
            watching = false
            log(nil, "watch stop")
        else
            startWatch(
                nil,
                hero,
                __TS__Number(args[1] or 0)
            )
        end
    end
    if cmd == CMD.CAST then
        castByCommand(nil, hero, args)
    end
    if cmd == CMD.RUN and args[1] ~= nil then
        local luaPackage = _G.package
        luaPackage.loaded[args[1]] = nil
        local ok, err = pcall(require, args[1])
        log(nil, ok and "run " .. args[1] or (("run " .. args[1]) .. " failed: ") .. err)
    end
    if cmd == CMD.TP then
        FindClearSpaceForUnit(
            hero,
            Vector(
                __TS__Number(args[1]),
                __TS__Number(args[2]),
                0
            ),
            true
        )
        hero:Stop()
        log(
            nil,
            "tp " .. unitLabel(nil, hero)
        )
    end
    if cmd == CMD.REFRESH then
        do
            local i = 0
            while i < hero:GetAbilityCount() do
                do
                    local ability = hero:GetAbilityByIndex(i)
                    if not ability or ability:IsHidden() then
                        goto __continue56
                    end
                    ability:SetLevel(ability:GetMaxLevel())
                    ability:EndCooldown()
                end
                ::__continue56::
                i = i + 1
            end
        end
        do
            local slot = 0
            while slot < 6 do
                local ____opt_2 = hero:GetItemInSlot(slot)
                if ____opt_2 ~= nil then
                    ____opt_2:EndCooldown()
                end
                slot = slot + 1
            end
        end
        hero:SetMana(hero:GetMaxMana())
        log(
            nil,
            "refresh " .. unitLabel(nil, hero)
        )
    end
    if cmd == CMD.GIVE then
        local item = hero:AddItemByName(args[1])
        log(nil, (("give " .. args[1]) .. " ") .. (item ~= nil and "ok" or "failed"))
    end
    if cmd == CMD.HURT then
        local dummy = lastDummy(nil)
        if not dummy then
            log(nil, "hurt no dummy")
            return
        end
        ApplyDamage({
            attacker = dummy,
            victim = hero,
            damage = __TS__Number(args[1] or 100),
            damage_type = DAMAGE_TYPE_PURE
        })
        log(
            nil,
            (("hurt " .. unitLabel(nil, hero)) .. " by ") .. unitLabel(nil, dummy)
        )
    end
    if cmd == CMD.DUMMY then
        local offset = Vector(
            __TS__Number(args[1] or 300),
            __TS__Number(args[2] or 0),
            0
        )
        ____exports.spawnTargetDummy(
            nil,
            hero:GetPlayerOwnerID(),
            hero:GetAbsOrigin():__add(offset)
        )
    end
end
return ____exports
