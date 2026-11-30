local ____lualib = require("lualib_bundle")
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
local ____damage_2Dcalculation = require("utils.damage-calculation")
local calculateStatusResistedDuration = ____damage_2Dcalculation.calculateStatusResistedDuration
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____doom_2Dawaken_2Dlogic = require("abilities.ts_abilities.doom-awaken-logic")
local getDoomAwakenedStates = ____doom_2Dawaken_2Dlogic.getDoomAwakenedStates
local isDoomAwakenedFriendlyTarget = ____doom_2Dawaken_2Dlogic.isDoomAwakenedFriendlyTarget
local ____doom_2Ddevour_2Dawaken_2Dlogic = require("abilities.ts_abilities.doom-devour-awaken-logic")
local getDevourAbilityHighestDeclaredLevel = ____doom_2Ddevour_2Dawaken_2Dlogic.getDevourAbilityHighestDeclaredLevel
local getUniqueDevourAbilityNames = ____doom_2Ddevour_2Dawaken_2Dlogic.getUniqueDevourAbilityNames
local selectTrackedDevourAbilityEntityIndexes = ____doom_2Ddevour_2Dawaken_2Dlogic.selectTrackedDevourAbilityEntityIndexes
local DOOM_MODIFIER = "modifier_doom_bringer_doom"
local DOOM_STATES_MODIFIER = "modifier_doom_bringer_doom_awakened_states"
local CARRIER_MODIFIER = "modifier_doom_bringer_doom_awakened_carrier"
local DEVOUR_MODIFIER = "modifier_doom_bringer_doom_awakened_devour"
local DOOM_MUTE_TALENT = "special_bonus_unique_doom_10"
local DOOM_AURA_PARTICLE = "particles/units/heroes/hero_doom_bringer/doom_bringer_doom_aura.vpcf"
local AURA_INTERVAL = 0.2
local AURA_LINGER = 0.5
local DEVOUR_ABILITY = "doom_bringer_devour"
local DEVOUR_LEVEL_INTERVAL = 0.1
local function isSameTeam(self, caster, target)
    return caster:GetTeamNumber() == target:GetTeamNumber()
end
local function applyBasicDispel(self, target)
    target:Purge(
        true,
        false,
        false,
        false,
        false
    )
end
local function hasLearnedTalent(self, caster, talentName)
    if not caster or caster:IsNull() then
        return false
    end
    local talent = caster:FindAbilityByName(talentName)
    return not not talent and not talent:IsNull() and talent:GetLevel() > 0
end
local function applyOrRefreshModifier(self, caster, ability, target, modifierName, duration)
    local existing = target:FindModifierByNameAndCaster(modifierName, caster)
    if existing and not existing:IsNull() then
        existing:SetDuration(duration, true)
        existing:ForceRefresh()
        return
    end
    target:AddNewModifier(caster, ability, modifierName, {duration = duration})
end
local function applyOrRefreshDoom(self, caster, ability, target, duration)
    applyOrRefreshModifier(
        nil,
        caster,
        ability,
        target,
        DOOM_MODIFIER,
        duration
    )
    applyOrRefreshModifier(
        nil,
        caster,
        ability,
        target,
        DOOM_STATES_MODIFIER,
        duration
    )
end
local function getUnitAbilityEntries(self, unit)
    local abilities = {}
    do
        local index = 0
        while index < unit:GetAbilityCount() do
            do
                local ability = unit:GetAbilityByIndex(index)
                if not ability or ability:IsNull() then
                    goto __continue10
                end
                local name = ability:GetAbilityName()
                if not name then
                    goto __continue10
                end
                abilities[#abilities + 1] = {
                    name = name,
                    entityIndex = ability:GetEntityIndex()
                }
            end
            ::__continue10::
            index = index + 1
        end
    end
    return abilities
end
local function getUnitAbilityNames(self, unit)
    return getUniqueDevourAbilityNames(
        nil,
        __TS__ArrayMap(
            getUnitAbilityEntries(nil, unit),
            function(____, ability) return ability.name end
        )
    )
end
____exports.DoomBringerDoomAwakened = __TS__Class()
local DoomBringerDoomAwakened = ____exports.DoomBringerDoomAwakened
DoomBringerDoomAwakened.name = "DoomBringerDoomAwakened"
__TS__ClassExtends(DoomBringerDoomAwakened, BaseAbility)
function DoomBringerDoomAwakened.prototype.GetIntrinsicModifierName(self)
    return DEVOUR_MODIFIER
end
function DoomBringerDoomAwakened.prototype.CastFilterResultTarget(self, target)
    local caster = self:GetCaster()
    local sameTeam = isSameTeam(nil, caster, target)
    if isDoomAwakenedFriendlyTarget(
        nil,
        {
            hasScepter = caster:HasScepter(),
            sameTeam = sameTeam,
            isRealHero = target:IsRealHero()
        }
    ) then
        return UF_SUCCESS
    end
    if sameTeam then
        return UF_FAIL_FRIENDLY
    end
    return UnitFilter(
        target,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        caster:GetTeamNumber()
    )
end
function DoomBringerDoomAwakened.prototype.GetAOERadius(self)
    local caster = self:GetCaster()
    if not caster:HasScepter() then
        return 0
    end
    return self:GetSpecialValueFor("scepter_aura_radius")
end
function DoomBringerDoomAwakened.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if not target or target:IsNull() then
        return
    end
    local targetIsFriendly = isSameTeam(nil, caster, target)
    if not targetIsFriendly and target:TriggerSpellAbsorb(self) then
        return
    end
    local baseDuration = self:GetSpecialValueFor("duration")
    local effectDuration = targetIsFriendly and baseDuration or calculateStatusResistedDuration(nil, baseDuration, target)
    if not targetIsFriendly then
        applyBasicDispel(nil, target)
        applyOrRefreshDoom(
            nil,
            caster,
            self,
            target,
            effectDuration
        )
    end
    if not caster:HasScepter() then
        return
    end
    local radius = self:GetSpecialValueFor("scepter_aura_radius")
    target:AddNewModifier(caster, self, CARRIER_MODIFIER, {duration = effectDuration, radius = radius})
end
DoomBringerDoomAwakened = __TS__DecorateLegacy(
    {registerAbility(nil, "doom_bringer_doom_awakened")},
    DoomBringerDoomAwakened
)
____exports.DoomBringerDoomAwakened = DoomBringerDoomAwakened
____exports.modifier_doom_bringer_doom_awakened_states = __TS__Class()
local modifier_doom_bringer_doom_awakened_states = ____exports.modifier_doom_bringer_doom_awakened_states
modifier_doom_bringer_doom_awakened_states.name = "modifier_doom_bringer_doom_awakened_states"
__TS__ClassExtends(modifier_doom_bringer_doom_awakened_states, BaseModifier)
function modifier_doom_bringer_doom_awakened_states.prototype.IsHidden(self)
    return true
end
function modifier_doom_bringer_doom_awakened_states.prototype.IsPurgable(self)
    return false
end
function modifier_doom_bringer_doom_awakened_states.prototype.IsDebuff(self)
    return true
end
function modifier_doom_bringer_doom_awakened_states.prototype.CheckState(self)
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    local states = getDoomAwakenedStates(
        nil,
        {
            hasMuteTalent = hasLearnedTalent(nil, caster, DOOM_MUTE_TALENT),
            doesBreak = not not ability and not ability:IsNull() and ability:GetSpecialValueFor("does_break") > 0
        }
    )
    return {[MODIFIER_STATE_MUTED] = states.muted, [MODIFIER_STATE_PASSIVES_DISABLED] = states.passivesDisabled}
end
modifier_doom_bringer_doom_awakened_states = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/doom_bringer_doom_awakened")},
    modifier_doom_bringer_doom_awakened_states
)
____exports.modifier_doom_bringer_doom_awakened_states = modifier_doom_bringer_doom_awakened_states
____exports.modifier_doom_bringer_doom_awakened_carrier = __TS__Class()
local modifier_doom_bringer_doom_awakened_carrier = ____exports.modifier_doom_bringer_doom_awakened_carrier
modifier_doom_bringer_doom_awakened_carrier.name = "modifier_doom_bringer_doom_awakened_carrier"
__TS__ClassExtends(modifier_doom_bringer_doom_awakened_carrier, BaseModifier)
function modifier_doom_bringer_doom_awakened_carrier.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.radius = 0
end
function modifier_doom_bringer_doom_awakened_carrier.prototype.IsHidden(self)
    local caster = self:GetCaster()
    return not caster or caster:IsNull() or not isSameTeam(
        nil,
        caster,
        self:GetParent()
    )
end
function modifier_doom_bringer_doom_awakened_carrier.prototype.IsPurgable(self)
    return false
end
function modifier_doom_bringer_doom_awakened_carrier.prototype.IsDebuff(self)
    return false
end
function modifier_doom_bringer_doom_awakened_carrier.prototype.GetTexture(self)
    return "doom_bringer_doom"
end
function modifier_doom_bringer_doom_awakened_carrier.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_TOOLTIP}
end
function modifier_doom_bringer_doom_awakened_carrier.prototype.OnTooltip(self)
    return self.radius
end
function modifier_doom_bringer_doom_awakened_carrier.prototype.OnCreated(self, params)
    self:refreshRadius(params)
    if not IsServer() then
        return
    end
    self:refreshAuraParticle()
    self:applyAuraDoom()
    self:StartIntervalThink(AURA_INTERVAL)
end
function modifier_doom_bringer_doom_awakened_carrier.prototype.OnRefresh(self, params)
    self:refreshRadius(params)
    if not IsServer() then
        return
    end
    self:refreshAuraParticle()
    self:applyAuraDoom()
    self:StartIntervalThink(AURA_INTERVAL)
end
function modifier_doom_bringer_doom_awakened_carrier.prototype.OnIntervalThink(self)
    self:applyAuraDoom()
end
function modifier_doom_bringer_doom_awakened_carrier.prototype.refreshRadius(self, params)
    self.radius = math.max(0, params.radius or 0)
end
function modifier_doom_bringer_doom_awakened_carrier.prototype.refreshAuraParticle(self)
    local parent = self:GetParent()
    if parent:IsNull() or self.radius <= 0 then
        return
    end
    if self.auraParticle == nil then
        self.auraParticle = ParticleManager:CreateParticle(DOOM_AURA_PARTICLE, PATTACH_ABSORIGIN_FOLLOW, parent)
        self:AddParticle(
            self.auraParticle,
            false,
            false,
            -1,
            false,
            false
        )
    end
    ParticleManager:SetParticleControl(
        self.auraParticle,
        1,
        Vector(self.radius, self.radius, self.radius)
    )
end
function modifier_doom_bringer_doom_awakened_carrier.prototype.applyAuraDoom(self)
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    local parent = self:GetParent()
    if not caster or caster:IsNull() or not ability or ability:IsNull() or parent:IsNull() or self.radius <= 0 then
        return
    end
    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        parent:GetAbsOrigin(),
        nil,
        self.radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        FIND_ANY_ORDER,
        false
    )
    for ____, enemy in ipairs(enemies) do
        applyOrRefreshDoom(
            nil,
            caster,
            ability,
            enemy,
            AURA_LINGER
        )
    end
end
modifier_doom_bringer_doom_awakened_carrier = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/doom_bringer_doom_awakened")},
    modifier_doom_bringer_doom_awakened_carrier
)
____exports.modifier_doom_bringer_doom_awakened_carrier = modifier_doom_bringer_doom_awakened_carrier
____exports.modifier_doom_bringer_doom_awakened_devour = __TS__Class()
local modifier_doom_bringer_doom_awakened_devour = ____exports.modifier_doom_bringer_doom_awakened_devour
modifier_doom_bringer_doom_awakened_devour.name = "modifier_doom_bringer_doom_awakened_devour"
__TS__ClassExtends(modifier_doom_bringer_doom_awakened_devour, BaseModifier)
function modifier_doom_bringer_doom_awakened_devour.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.trackedAbilityNames = {}
end
function modifier_doom_bringer_doom_awakened_devour.prototype.IsHidden(self)
    return true
end
function modifier_doom_bringer_doom_awakened_devour.prototype.IsPurgable(self)
    return false
end
function modifier_doom_bringer_doom_awakened_devour.prototype.RemoveOnDeath(self)
    return false
end
function modifier_doom_bringer_doom_awakened_devour.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ABILITY_START, MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end
function modifier_doom_bringer_doom_awakened_devour.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    self:StartIntervalThink(DEVOUR_LEVEL_INTERVAL)
end
function modifier_doom_bringer_doom_awakened_devour.prototype.OnAbilityStart(self, event)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    if event.unit ~= parent then
        return
    end
    local ability = event.ability
    if ability:GetAbilityName() ~= DEVOUR_ABILITY then
        return
    end
    local target = ability:GetCursorTarget()
    if not target or target:IsNull() then
        self.pendingDevour = nil
        return
    end
    self.pendingDevour = {
        ability = ability,
        targetAbilityNames = getUnitAbilityNames(nil, target)
    }
end
function modifier_doom_bringer_doom_awakened_devour.prototype.OnAbilityFullyCast(self, event)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    if event.unit ~= parent then
        return
    end
    local pending = self.pendingDevour
    if not pending or event.ability ~= pending.ability then
        return
    end
    self.pendingDevour = nil
    self.trackedAbilityNames = pending.targetAbilityNames
    self:maximizeTrackedAbilities()
end
function modifier_doom_bringer_doom_awakened_devour.prototype.OnIntervalThink(self)
    self:maximizeTrackedAbilities()
end
function modifier_doom_bringer_doom_awakened_devour.prototype.maximizeTrackedAbilities(self)
    if not IsServer() or #self.trackedAbilityNames == 0 then
        return
    end
    local parent = self:GetParent()
    if parent:IsNull() then
        return
    end
    local selectedIndexes = selectTrackedDevourAbilityEntityIndexes(
        nil,
        self.trackedAbilityNames,
        getUnitAbilityEntries(nil, parent)
    )
    do
        local index = 0
        while index < parent:GetAbilityCount() do
            do
                local grantedAbility = parent:GetAbilityByIndex(index)
                if not grantedAbility or grantedAbility:IsNull() then
                    goto __continue68
                end
                if not __TS__ArrayIncludes(
                    selectedIndexes,
                    grantedAbility:GetEntityIndex()
                ) then
                    goto __continue68
                end
                local maxLevel = math.max(
                    grantedAbility:GetMaxLevel(),
                    getDevourAbilityHighestDeclaredLevel(
                        nil,
                        GetAbilityKeyValuesByName(grantedAbility:GetAbilityName())
                    )
                )
                if grantedAbility:GetLevel() ~= maxLevel then
                    grantedAbility:SetLevel(maxLevel)
                end
            end
            ::__continue68::
            index = index + 1
        end
    end
end
modifier_doom_bringer_doom_awakened_devour = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/doom_bringer_doom_awakened")},
    modifier_doom_bringer_doom_awakened_devour
)
____exports.modifier_doom_bringer_doom_awakened_devour = modifier_doom_bringer_doom_awakened_devour
return ____exports
