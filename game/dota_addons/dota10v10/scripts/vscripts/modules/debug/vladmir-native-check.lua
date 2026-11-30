local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local ____exports = {}
local ____vladmir_2Daura_2Dprobe = require("modules.debug.vladmir-aura-probe")
local modifier_vladmir_aura_probe = ____vladmir_2Daura_2Dprobe.modifier_vladmir_aura_probe
local TAG = "[vlad-check]"
local AURA = "modifier_item_vladmir_aura"
local READ_DELAY = 0.1
local AURA_SETTLE = 1.5
local function out(self, line)
    print((TAG .. " ") .. line)
end
local baseline = __TS__New(Map)
--- 普攻一次，回报 回血/伤害，回血扣掉同一组合不挂吸血时的基线
local function measure(self, entry, done)
    local key, attacker, target = unpack(entry)
    target:SetHealth(target:GetMaxHealth())
    attacker:SetHealth(attacker:GetMaxHealth() / 2)
    local targetBefore = target:GetHealth()
    local before = attacker:GetHealth()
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
    Timers:CreateTimer(
        READ_DELAY,
        function()
            local damage = targetBefore - target:GetHealth()
            local heal = attacker:GetHealth() - before
            local base = baseline:get(key)
            if base == nil then
                baseline:set(key, heal)
            end
            local net = heal - (base or heal)
            local pct = damage > 0 and net / damage * 100 or 0
            done(
                nil,
                ((((((key .. "=") .. tostring(math.floor(net))) .. "/") .. tostring(math.floor(damage))) .. "(") .. string.format("%.1f", pct)) .. "%)"
            )
            return nil
        end
    )
end
local function measureMany(self, cases, done)
    local cells = {}
    local next
    next = function(____, i)
        local entry = cases[i + 1]
        if not entry then
            done(nil, cells)
            return
        end
        measure(
            nil,
            entry,
            function(____, cell)
                cells[#cells + 1] = cell
                next(nil, i + 1)
            end
        )
    end
    next(nil, 0)
end
local function auraHolders(self, units)
    return table.concat(
        __TS__ArrayMap(
            units,
            function(____, ____bindingPattern0)
                local unit
                local name
                name = ____bindingPattern0[1]
                unit = ____bindingPattern0[2]
                return (name .. ":") .. tostring(#unit:FindAllModifiersByName(AURA))
            end
        ),
        ","
    )
end
local function spawn(self, name, team, pos)
    local unit = CreateUnitByName(
        name,
        pos,
        true,
        nil,
        nil,
        team
    )
    unit:SetBaseMaxHealth(1000000)
    unit:SetMaxHealth(1000000)
    unit:SetHealth(1000000)
    return unit
end
local player = PlayerResource:GetSelectedHeroEntity(0)
local ____player_0
if player then
    ____player_0 = __TS__ArrayFind(
        HeroList:GetAllHeroes(),
        function(____, hero) return hero:GetTeam() ~= player:GetTeam() and hero:IsRealHero() end
    )
else
    ____player_0 = nil
end
local enemy = ____player_0
if not player or not enemy then
    out(nil, "FAIL player or enemy hero missing")
else
    local team = player:GetTeamNumber()
    local enemyTeam = player:GetOpposingTeamNumber()
    local allyName = team == DOTA_TEAM_GOODGUYS and "npc_dota_creep_goodguys_melee" or "npc_dota_creep_badguys_melee"
    local enemyName = team == DOTA_TEAM_GOODGUYS and "npc_dota_creep_badguys_melee" or "npc_dota_creep_goodguys_melee"
    FindClearSpaceForUnit(
        player,
        Vector(0, -150, 0),
        true
    )
    FindClearSpaceForUnit(
        enemy,
        Vector(150, 0, 0),
        true
    )
    local allyCreep = spawn(
        nil,
        allyName,
        team,
        Vector(-100, -250, 0)
    )
    local farCreep = spawn(
        nil,
        allyName,
        team,
        Vector(-2500, -2500, 0)
    )
    local enemyCreep = spawn(
        nil,
        enemyName,
        enemyTeam,
        Vector(-150, 0, 0)
    )
    local farEnemyCreep = spawn(
        nil,
        enemyName,
        enemyTeam,
        Vector(-2600, -2500, 0)
    )
    for ____, target in ipairs({enemy, enemyCreep, farEnemyCreep}) do
        target:AddNewModifier(target, nil, "modifier_stunned", {duration = 300})
    end
    for ____, unit in ipairs({allyCreep, farCreep}) do
        unit:AddNewModifier(unit, nil, "modifier_rooted", {duration = 300})
        unit:SetBaseDamageMin(300)
        unit:SetBaseDamageMax(300)
    end
    player:RemoveModifierByName("property_lifesteal")
    player:RemoveModifierByName("property_spell_lifesteal")
    local damageMin = player:GetBaseDamageMin()
    local damageMax = player:GetBaseDamageMax()
    local hit = math.floor(enemy:GetMaxHealth() * 0.25)
    player:SetBaseDamageMin(hit)
    player:SetBaseDamageMax(hit)
    local leveled = player:AddAbility("lifesteal_probe_leveled")
    leveled:SetLevel(1)
    local probe = player:AddAbility("lifesteal_probe")
    probe:SetLevel(1)
    local units = {{"hero", player}, {"allyCreep", allyCreep}, {"farCreep", farCreep}}
    local attackCases = {{"heroAtkHero", player, enemy}, {"heroAtkCreep", player, enemyCreep}, {"allyCreepAtk", allyCreep, enemyCreep}, {"farCreepAtk", farCreep, farEnemyCreep}}
    local function single(____, source, name, params)
        return function()
            local modifier = player:AddNewModifier(player, source, name, params)
            return function() return modifier and modifier:Destroy() end
        end
    end
    local steps = {
        {
            name = "none",
            setup = function() return function() return nil end end,
            settle = 0
        },
        {
            name = "param:mask_of_death{lifesteal_percent=30}",
            setup = single(nil, nil, "modifier_item_mask_of_death", {lifesteal_percent = 30}),
            settle = 0
        },
        {
            name = "leveled:L1(10%)",
            setup = function()
                leveled:SetLevel(1)
                return single(nil, leveled, "modifier_item_mask_of_death", {})(nil)
            end,
            settle = 0
        },
        {
            name = "leveled:L2(40%)",
            setup = function()
                leveled:SetLevel(2)
                return single(nil, leveled, "modifier_item_mask_of_death", {})(nil)
            end,
            settle = 0
        },
        {
            name = "leveled:L1-then-L2-no-readd",
            setup = function()
                leveled:SetLevel(1)
                local undo = single(nil, leveled, "modifier_item_mask_of_death", {})(nil)
                leveled:SetLevel(2)
                return undo
            end,
            settle = 0
        },
        {
            name = "native-emitter:modifier_item_vladmir(probe25)",
            setup = single(nil, probe, "modifier_item_vladmir", {}),
            settle = AURA_SETTLE
        },
        {
            name = "own-aura(probe25)",
            setup = single(nil, probe, modifier_vladmir_aura_probe.name, {}),
            settle = AURA_SETTLE
        },
        {
            name = "own-aura(leveled L2 40)",
            setup = function()
                leveled:SetLevel(2)
                return single(nil, leveled, modifier_vladmir_aura_probe.name, {})(nil)
            end,
            settle = AURA_SETTLE
        },
        {
            name = "direct-aura-buff on hero+allyCreep(probe25)",
            setup = function()
                local a = player:AddNewModifier(player, probe, AURA, {})
                local b = allyCreep:AddNewModifier(player, probe, AURA, {})
                return function()
                    if a ~= nil then
                        a:Destroy()
                    end
                    if b ~= nil then
                        b:Destroy()
                    end
                end
            end,
            settle = 0
        }
    }
    local next
    next = function(____, i)
        local step = steps[i + 1]
        if not step then
            player:RemoveAbilityByHandle(leveled)
            player:RemoveAbilityByHandle(probe)
            for ____, unit in ipairs({allyCreep, farCreep, enemyCreep, farEnemyCreep}) do
                UTIL_Remove(unit)
            end
            enemy:RemoveModifierByName("modifier_stunned")
            player:SetBaseDamageMin(damageMin)
            player:SetBaseDamageMax(damageMax)
            player:SetHealth(player:GetMaxHealth())
            out(nil, "done")
            return
        end
        local undo = step:setup()
        Timers:CreateTimer(
            step.settle,
            function()
                local holders = auraHolders(nil, units)
                measureMany(
                    nil,
                    attackCases,
                    function(____, cells)
                        undo(nil)
                        Timers:CreateTimer(
                            AURA_SETTLE,
                            function()
                                out(
                                    nil,
                                    ((((((("step=" .. step.name) .. " ") .. table.concat(cells, " ")) .. " aura=[") .. holders) .. "] afterRemove=[") .. auraHolders(nil, units)) .. "]"
                                )
                                next(nil, i + 1)
                                return nil
                            end
                        )
                    end
                )
                return nil
            end
        )
    end
    out(
        nil,
        (((("hit=" .. tostring(hit)) .. " hero=") .. player:GetUnitName()) .. " team=") .. tostring(team)
    )
    next(nil, 0)
end
return ____exports
