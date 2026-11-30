local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local autoDuelModule = require("abilities.ts_abilities.legion_commander_auto_duel")
local mockCastImmediatelyOnTarget = jest:fn()
local mockFindEnemiesInRange = jest:fn()
local mockGetFullCastRange = jest:fn():mockReturnValue(900)
local mockCreateTimer = jest:fn()
local mockApplyAwakenMagicImmunity = jest:fn()
local mockEntIndexToHScript = jest:fn()
_G.Timers = {CreateTimer = mockCreateTimer}
jest:mock(
    "../../utils/dota_ts_adapter",
    function()
        local ____class_0 = __TS__Class()
        ____class_0.name = ""
        function ____class_0.prototype.____constructor(self)
        end
        return {
            BaseModifier = ____class_0,
            registerAbility = function() return function(____, ability) return ability end end,
            registerModifier = function() return function(____, modifier) return modifier end end
        }
    end
)
jest:mock(
    "./shared/auto-cast-ability",
    function()
        local ____class_1 = __TS__Class()
        ____class_1.name = ""
        function ____class_1.prototype.____constructor(self)
        end
        return {
            AutoCastAbility = ____class_1,
            castImmediatelyOnTarget = function(____, ...) return mockCastImmediatelyOnTarget(nil, ...) end,
            findEnemiesInRange = function(____, ...) return mockFindEnemiesInRange(nil, ...) end,
            getFullCastRange = function(____, ...) return mockGetFullCastRange(nil, ...) end
        }
    end
)
jest:mock(
    "./shared/awaken-magic-immunity",
    function() return {applyAwakenMagicImmunity = function(____, ...) return mockApplyAwakenMagicImmunity(nil, ...) end} end
)
local DUEL_MODIFIER = "modifier_legion_commander_duel"
local IMMUNITY_MODIFIER = "modifier_legion_commander_auto_duel_debuff_immunity"
local UNSELECTABLE_MODIFIER = "modifier_legion_commander_auto_duel_target_unselectable"
local function makeUnit(self, isIllusion, entityIndex)
    if isIllusion == nil then
        isIllusion = false
    end
    if entityIndex == nil then
        entityIndex = 22
    end
    return {
        IsIllusion = jest:fn():mockReturnValue(isIllusion),
        TriggerSpellAbsorb = jest:fn():mockReturnValue(false),
        FindModifierByName = jest:fn(),
        HasModifier = jest:fn():mockReturnValue(true),
        AddNewModifier = jest:fn(),
        RemoveModifierByName = jest:fn(),
        entindex = jest:fn():mockReturnValue(entityIndex)
    }
end
local function makeFixture(self, options)
    local casterDuelModifier = {SetDuration = jest:fn()}
    local targetDuelModifier = {SetDuration = jest:fn()}
    local ____self_5 = jest:fn()
    local ____self_5_mockReturnValue_6 = ____self_5.mockReturnValue
    local ____temp_4 = options and options.castable
    if ____temp_4 == nil then
        ____temp_4 = true
    end
    local duel = {
        IsFullyCastable = ____self_5_mockReturnValue_6(____self_5, ____temp_4),
        GetSpecialValueFor = jest:fn():mockReturnValue(options and options.duration or 5.25)
    }
    local caster = makeUnit(nil, false, 11)
    caster.FindAbilityByName = jest:fn():mockReturnValue(duel)
    caster.FindModifierByName:mockReturnValue(casterDuelModifier)
    local enemies = options and options.enemies or ({makeUnit(nil, false, 22)})
    for ____, enemy in ipairs(enemies) do
        enemy.FindModifierByName:mockReturnValue(targetDuelModifier)
    end
    mockFindEnemiesInRange:mockReturnValue(enemies)
    local ability = __TS__New(autoDuelModule.LegionCommanderAutoDuel)
    ability.GetSpecialValueFor = jest:fn():mockReturnValue(200)
    return {
        ability = ability,
        caster = caster,
        casterDuelModifier = casterDuelModifier,
        duel = duel,
        enemies = enemies,
        targetDuelModifier = targetDuelModifier
    }
end
describe(
    nil,
    "LegionCommanderAutoDuel",
    function()
        beforeEach(
            nil,
            function()
                jest:clearAllMocks()
                mockGetFullCastRange:mockReturnValue(900)
            end
        )
        it(
            nil,
            "does not search or cast while native Duel is not fully castable",
            function()
                local ____makeFixture_result_11 = makeFixture(nil, {castable = false})
                local ability = ____makeFixture_result_11.ability
                local caster = ____makeFixture_result_11.caster
                ability:OnAutoCastThink(caster)
                expect(nil, mockFindEnemiesInRange)["not"]:toHaveBeenCalled()
                expect(nil, mockCastImmediatelyOnTarget)["not"]:toHaveBeenCalled()
            end
        )
        it(
            nil,
            "skips the nearest illusion and duels the next real hero",
            function()
                local illusion = makeUnit(nil, true)
                local realHero = makeUnit(nil, false)
                local ____makeFixture_result_12 = makeFixture(nil, {enemies = {illusion, realHero}})
                local ability = ____makeFixture_result_12.ability
                local caster = ____makeFixture_result_12.caster
                local duel = ____makeFixture_result_12.duel
                ability:OnAutoCastThink(caster)
                expect(nil, mockCastImmediatelyOnTarget):toHaveBeenCalledWith(caster, duel, realHero)
                expect(nil, illusion.TriggerSpellAbsorb)["not"]:toHaveBeenCalled()
            end
        )
        it(
            nil,
            "does not consume Duel or spell block when every nearby hero is an illusion",
            function()
                local firstIllusion = makeUnit(nil, true)
                local secondIllusion = makeUnit(nil, true)
                local ____makeFixture_result_13 = makeFixture(nil, {enemies = {firstIllusion, secondIllusion}})
                local ability = ____makeFixture_result_13.ability
                local caster = ____makeFixture_result_13.caster
                ability:OnAutoCastThink(caster)
                expect(nil, firstIllusion.TriggerSpellAbsorb)["not"]:toHaveBeenCalled()
                expect(nil, secondIllusion.TriggerSpellAbsorb)["not"]:toHaveBeenCalled()
                expect(nil, mockCastImmediatelyOnTarget)["not"]:toHaveBeenCalled()
            end
        )
        it(
            nil,
            "consumes every passive spell-block layer before casting Duel",
            function()
                local target = makeUnit(nil, false)
                target.TriggerSpellAbsorb:mockReturnValueOnce(true):mockReturnValueOnce(true):mockReturnValueOnce(true):mockReturnValueOnce(false)
                local ____makeFixture_result_14 = makeFixture(nil, {enemies = {target}})
                local ability = ____makeFixture_result_14.ability
                local caster = ____makeFixture_result_14.caster
                local duel = ____makeFixture_result_14.duel
                ability:OnAutoCastThink(caster)
                expect(nil, target.TriggerSpellAbsorb):toHaveBeenCalledTimes(4)
                expect(nil, target.TriggerSpellAbsorb):toHaveBeenNthCalledWith(1, duel)
                expect(nil, mockCastImmediatelyOnTarget):toHaveBeenCalledWith(caster, duel, target)
            end
        )
        it(
            nil,
            "starts a server-timed Duel controller and makes only the target unselectable",
            function()
                local ____makeFixture_result_15 = makeFixture(nil, {duration = 6})
                local ability = ____makeFixture_result_15.ability
                local caster = ____makeFixture_result_15.caster
                local casterDuelModifier = ____makeFixture_result_15.casterDuelModifier
                local duel = ____makeFixture_result_15.duel
                local enemies = ____makeFixture_result_15.enemies
                local targetDuelModifier = ____makeFixture_result_15.targetDuelModifier
                ability:OnAutoCastThink(caster)
                expect(nil, duel.GetSpecialValueFor):toHaveBeenCalledWith("duration")
                expect(nil, casterDuelModifier.SetDuration):toHaveBeenCalledWith(6, true)
                expect(nil, targetDuelModifier.SetDuration):toHaveBeenCalledWith(6, true)
                expect(nil, caster.AddNewModifier):toHaveBeenCalledWith(caster, ability, IMMUNITY_MODIFIER, {fixedDuration = 6, targetEntIndex = 22})
                expect(nil, enemies[1].AddNewModifier):toHaveBeenCalledWith(caster, ability, UNSELECTABLE_MODIFIER, {duration = 6})
            end
        )
        it(
            nil,
            "retries state synchronization on the next frame when native modifiers are delayed",
            function()
                local ____makeFixture_result_16 = makeFixture(nil, {duration = 4.5})
                local ability = ____makeFixture_result_16.ability
                local caster = ____makeFixture_result_16.caster
                local casterDuelModifier = ____makeFixture_result_16.casterDuelModifier
                local enemies = ____makeFixture_result_16.enemies
                local targetDuelModifier = ____makeFixture_result_16.targetDuelModifier
                caster.FindModifierByName:mockReturnValueOnce(nil):mockReturnValue(casterDuelModifier)
                enemies[1].FindModifierByName:mockReturnValueOnce(nil):mockReturnValue(targetDuelModifier)
                ability:OnAutoCastThink(caster)
                expect(nil, mockCreateTimer):toHaveBeenCalledTimes(1)
                expect(nil, mockCreateTimer):toHaveBeenCalledWith(
                    0,
                    expect:any(Function)
                )
                expect(nil, caster.AddNewModifier)["not"]:toHaveBeenCalled()
                expect(nil, enemies[1].AddNewModifier)["not"]:toHaveBeenCalled()
                local retry = mockCreateTimer.mock.calls[1][1]
                retry(nil)
                expect(nil, casterDuelModifier.SetDuration):toHaveBeenCalledWith(4.5, true)
                expect(nil, targetDuelModifier.SetDuration):toHaveBeenCalledWith(4.5, true)
                expect(nil, caster.AddNewModifier):toHaveBeenCalledWith(caster, ability, IMMUNITY_MODIFIER, {fixedDuration = 4.5, targetEntIndex = 22})
                expect(nil, enemies[1].AddNewModifier):toHaveBeenCalledWith(
                    caster,
                    ability,
                    UNSELECTABLE_MODIFIER,
                    {duration = expect:any(Number)}
                )
            end
        )
    end
)
describe(
    nil,
    "modifier_legion_commander_auto_duel_debuff_immunity",
    function()
        local function makeModifier(self)
            local ModifierClass = autoDuelModule.modifier_legion_commander_auto_duel_debuff_immunity
            local modifier = __TS__New(ModifierClass)
            local parent = makeUnit(nil, false, 11)
            local target = makeUnit(nil, false, 22)
            local casterDuelModifier = {SetDuration = jest:fn()}
            local targetDuelModifier = {SetDuration = jest:fn()}
            parent.FindModifierByName:mockReturnValue(casterDuelModifier)
            target.FindModifierByName:mockReturnValue(targetDuelModifier)
            modifier.GetParent = jest:fn():mockReturnValue(parent)
            modifier.GetAbility = jest:fn():mockReturnValue({})
            modifier.StartIntervalThink = jest:fn()
            modifier.Destroy = jest:fn()
            return {
                modifier = modifier,
                parent = parent,
                target = target,
                casterDuelModifier = casterDuelModifier,
                targetDuelModifier = targetDuelModifier
            }
        end
        beforeEach(
            nil,
            function()
                local gameTime = 100
                _G.__setGameTime = function(____, time)
                    gameTime = time
                end
                _G.IsServer = function() return true end
                _G.GameRules = {GetGameTime = function() return gameTime end}
                mockEntIndexToHScript:mockReset():mockImplementation(function() return makeUnit(nil, false, 22) end)
                _G.EntIndexToHScript = mockEntIndexToHScript
                mockApplyAwakenMagicImmunity:mockReset()
            end
        )
        it(
            nil,
            "resets the controller for an immediate level-25 recast",
            function()
                local ____makeModifier_result_17 = makeModifier(nil)
                local modifier = ____makeModifier_result_17.modifier
                local target = ____makeModifier_result_17.target
                local casterDuelModifier = ____makeModifier_result_17.casterDuelModifier
                local nextTarget = makeUnit(nil, false, 33)
                local nextTargetDuelModifier = {SetDuration = jest:fn()}
                nextTarget.FindModifierByName:mockReturnValue(nextTargetDuelModifier)
                mockEntIndexToHScript:mockReturnValueOnce(target):mockReturnValueOnce(nextTarget)
                modifier:OnCreated({fixedDuration = 6, targetEntIndex = 22})
                _G:__setGameTime(102)
                modifier:OnRefresh({fixedDuration = 4, targetEntIndex = 33})
                _G:__setGameTime(103)
                modifier:OnIntervalThink()
                expect(nil, target.RemoveModifierByName):toHaveBeenCalledWith(UNSELECTABLE_MODIFIER)
                expect(nil, casterDuelModifier.SetDuration):toHaveBeenLastCalledWith(3, false)
                expect(nil, nextTargetDuelModifier.SetDuration):toHaveBeenLastCalledWith(3, false)
            end
        )
        it(
            nil,
            "restores the server duration without repeatedly resetting the client taunt bar",
            function()
                local ____makeModifier_result_18 = makeModifier(nil)
                local modifier = ____makeModifier_result_18.modifier
                local target = ____makeModifier_result_18.target
                local casterDuelModifier = ____makeModifier_result_18.casterDuelModifier
                local targetDuelModifier = ____makeModifier_result_18.targetDuelModifier
                mockEntIndexToHScript:mockReturnValue(target)
                target.HasModifier:mockReturnValue(true)
                modifier:OnCreated({fixedDuration = 6, targetEntIndex = 22})
                _G:__setGameTime(101)
                modifier:OnIntervalThink()
                expect(nil, casterDuelModifier.SetDuration):toHaveBeenLastCalledWith(5, false)
                expect(nil, targetDuelModifier.SetDuration):toHaveBeenLastCalledWith(5, false)
                expect(nil, modifier.Destroy)["not"]:toHaveBeenCalled()
            end
        )
        it(
            nil,
            "keeps a safety buffer until the fixed deadline, then lets Duel end",
            function()
                local ____makeModifier_result_19 = makeModifier(nil)
                local modifier = ____makeModifier_result_19.modifier
                local target = ____makeModifier_result_19.target
                local casterDuelModifier = ____makeModifier_result_19.casterDuelModifier
                local targetDuelModifier = ____makeModifier_result_19.targetDuelModifier
                mockEntIndexToHScript:mockReturnValue(target)
                modifier:OnCreated({fixedDuration = 6, targetEntIndex = 22})
                _G:__setGameTime(105.9)
                modifier:OnIntervalThink()
                expect(nil, casterDuelModifier.SetDuration):toHaveBeenLastCalledWith(1, false)
                expect(nil, targetDuelModifier.SetDuration):toHaveBeenLastCalledWith(1, false)
                _G:__setGameTime(106)
                modifier:OnIntervalThink()
                expect(nil, casterDuelModifier.SetDuration):toHaveBeenLastCalledWith(0.01, true)
                expect(nil, targetDuelModifier.SetDuration):toHaveBeenLastCalledWith(0.01, true)
                expect(nil, modifier.Destroy):toHaveBeenCalledTimes(1)
            end
        )
        it(
            nil,
            "destroys itself if either native Duel modifier ends early",
            function()
                local ____makeModifier_result_20 = makeModifier(nil)
                local modifier = ____makeModifier_result_20.modifier
                local target = ____makeModifier_result_20.target
                mockEntIndexToHScript:mockReturnValue(target)
                modifier:OnCreated({fixedDuration = 6, targetEntIndex = 22})
                target.FindModifierByName:mockReturnValue(nil)
                modifier:OnIntervalThink()
                expect(nil, modifier.Destroy):toHaveBeenCalledTimes(1)
            end
        )
        it(
            nil,
            "removes the target unselectable state when the controller ends",
            function()
                local ____makeModifier_result_21 = makeModifier(nil)
                local modifier = ____makeModifier_result_21.modifier
                local target = ____makeModifier_result_21.target
                mockEntIndexToHScript:mockReturnValue(target)
                modifier:OnCreated({fixedDuration = 6, targetEntIndex = 22})
                modifier:OnDestroy()
                expect(nil, target.RemoveModifierByName):toHaveBeenCalledWith(UNSELECTABLE_MODIFIER)
            end
        )
    end
)
describe(
    nil,
    "modifier_legion_commander_auto_duel_target_unselectable",
    function()
        local function makeModifier(self)
            local ModifierClass = autoDuelModule.modifier_legion_commander_auto_duel_target_unselectable
            local modifier = __TS__New(ModifierClass)
            local parent = makeUnit(nil, false, 22)
            modifier.GetParent = jest:fn():mockReturnValue(parent)
            modifier.StartIntervalThink = jest:fn()
            modifier.Destroy = jest:fn()
            return {modifier = modifier, parent = parent}
        end
        beforeEach(
            nil,
            function()
                _G.IsServer = function() return true end
            end
        )
        it(
            nil,
            "ends when native Duel ends",
            function()
                local ____makeModifier_result_22 = makeModifier(nil)
                local modifier = ____makeModifier_result_22.modifier
                local parent = ____makeModifier_result_22.parent
                modifier:OnCreated()
                expect(nil, modifier.StartIntervalThink):toHaveBeenCalledWith(0.03)
                parent.HasModifier:mockReturnValueOnce(true)
                modifier:OnIntervalThink()
                expect(nil, modifier.Destroy)["not"]:toHaveBeenCalled()
                parent.HasModifier:mockReturnValueOnce(false)
                modifier:OnIntervalThink()
                expect(nil, parent.HasModifier):toHaveBeenCalledWith(DUEL_MODIFIER)
                expect(nil, modifier.Destroy):toHaveBeenCalledTimes(1)
            end
        )
    end
)
return ____exports
