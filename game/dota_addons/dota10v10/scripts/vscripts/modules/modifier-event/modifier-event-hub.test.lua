--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
engine = _G
spawnedListeners = 0
removedListeners = 0
function fakeUnit(self, index)
    return {entindex = function() return index end}
end
function damageEvent(self, attacker, unit, damage)
    if damage == nil then
        damage = 100
    end
    return {attacker = attacker, unit = unit, damage = damage}
end
beforeAll(
    _G,
    function()
        engine._G = _G
        engine.DotaTeam = {NOTEAM = 0}
        engine.Vector = function() return {} end
        engine.CreateModifierThinker = function()
            spawnedListeners = spawnedListeners + 1
            return {IsNull = function() return false end}
        end
        engine.UTIL_Remove = function()
            removedListeners = removedListeners + 1
        end
        hub = require("modules.modifier-event.modifier-event-hub").ModifierEventHub
    end
)
beforeEach(
    _G,
    function()
        spawnedListeners = 0
        removedListeners = 0
    end
)
describe(
    _G,
    "ModifierEventHub damage by victim",
    function()
        local centaur = fakeUnit(_G, 1)
        local enemy = fakeUnit(_G, 2)
        it(
            _G,
            "calls the handler once when the registered unit takes damage",
            function()
                local owner = {}
                local received = {}
                hub:RegisterDamageByVictim(
                    centaur,
                    owner,
                    function(event)
                        local ____temp_0 = #received + 1
                        received[____temp_0] = event
                        return ____temp_0
                    end
                )
                hub:DispatchDamage(damageEvent(_G, enemy, centaur))
                hub:DispatchDamage(damageEvent(_G, centaur, enemy))
                expect(_G, received):toHaveLength(1)
                hub:UnregisterDamageByVictim(centaur, owner)
            end
        )
        it(
            _G,
            "stops calling the handler after unregistering",
            function()
                local owner = {}
                local received = {}
                hub:RegisterDamageByVictim(
                    centaur,
                    owner,
                    function(event)
                        local ____temp_1 = #received + 1
                        received[____temp_1] = event
                        return ____temp_1
                    end
                )
                hub:UnregisterDamageByVictim(centaur, owner)
                hub:DispatchDamage(damageEvent(_G, enemy, centaur))
                expect(_G, received):toHaveLength(0)
            end
        )
        it(
            _G,
            "skips small damage like the attacker channel",
            function()
                local owner = {}
                local received = {}
                hub:RegisterDamageByVictim(
                    centaur,
                    owner,
                    function(event)
                        local ____temp_2 = #received + 1
                        received[____temp_2] = event
                        return ____temp_2
                    end
                )
                hub:DispatchDamage(damageEvent(_G, enemy, centaur, 19))
                expect(_G, received):toHaveLength(0)
                hub:UnregisterDamageByVictim(centaur, owner)
            end
        )
        it(
            _G,
            "shares one listener with the attacker channel until both are empty",
            function()
                local victimOwner = {}
                local attackerOwner = {}
                hub:RegisterDamageByAttacker(
                    enemy,
                    attackerOwner,
                    function() return nil end
                )
                hub:RegisterDamageByVictim(
                    centaur,
                    victimOwner,
                    function() return nil end
                )
                expect(_G, spawnedListeners):toBe(1)
                hub:UnregisterDamageByAttacker(enemy, attackerOwner)
                expect(_G, removedListeners):toBe(0)
                hub:UnregisterDamageByVictim(centaur, victimOwner)
                expect(_G, removedListeners):toBe(1)
            end
        )
    end
)
