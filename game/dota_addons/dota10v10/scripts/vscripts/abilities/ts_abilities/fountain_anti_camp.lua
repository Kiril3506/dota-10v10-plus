local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local WATCHER_MODIFIER_NAME = "modifier_fountain_anti_camp_watcher"
local STACK_MODIFIER_NAME = "modifier_fountain_anti_camp_stack"
local LOCK_MODIFIER_NAME = "modifier_fountain_anti_camp_lock"
local POLL_INTERVAL = 1
local DEBUFF_DURATION = 3
local LOCK_STACK_THRESHOLD = 3
local RETALIATION_PROJECTILE = "particles/base_attacks/ranged_tower_bad.vpcf"
local RETALIATION_HIT_SOUND = "Hero_OgreMagi.Fireblast.Cast"
local RETALIATION_EXPIRE_TIME = 10
____exports.AbilityFountainAntiCamp = __TS__Class()
local AbilityFountainAntiCamp = ____exports.AbilityFountainAntiCamp
AbilityFountainAntiCamp.name = "AbilityFountainAntiCamp"
__TS__ClassExtends(AbilityFountainAntiCamp, BaseAbility)
function AbilityFountainAntiCamp.prototype.GetIntrinsicModifierName(self)
    return WATCHER_MODIFIER_NAME
end
function AbilityFountainAntiCamp.prototype.OnProjectileHit(self, target, _location)
    if not IsServer() then
        return
    end
    if not target or target:IsNull() or not target:IsAlive() then
        return
    end
    local damage = target:GetMaxHealth() * self:GetSpecialValueFor("retaliation_damage_pct") * 0.01
    if damage <= 0 then
        return
    end
    target:EmitSound(RETALIATION_HIT_SOUND)
    ApplyDamage({
        victim = target,
        attacker = self:GetCaster(),
        damage = damage,
        damage_type = DAMAGE_TYPE_PURE,
        damage_flags = DOTA_DAMAGE_FLAG_BYPASSES_INVULNERABILITY + DOTA_DAMAGE_FLAG_HPLOSS + DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_REFLECTION,
        ability = self
    })
end
AbilityFountainAntiCamp = __TS__DecorateLegacy(
    {registerAbility(nil, "fountain_anti_camp")},
    AbilityFountainAntiCamp
)
____exports.AbilityFountainAntiCamp = AbilityFountainAntiCamp
____exports.modifier_fountain_anti_camp_watcher = __TS__Class()
local modifier_fountain_anti_camp_watcher = ____exports.modifier_fountain_anti_camp_watcher
modifier_fountain_anti_camp_watcher.name = "modifier_fountain_anti_camp_watcher"
__TS__ClassExtends(modifier_fountain_anti_camp_watcher, BaseModifier)
function modifier_fountain_anti_camp_watcher.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.checked = false
end
function modifier_fountain_anti_camp_watcher.prototype.IsHidden(self)
    return true
end
function modifier_fountain_anti_camp_watcher.prototype.IsPurgable(self)
    return false
end
function modifier_fountain_anti_camp_watcher.prototype.RemoveOnDeath(self)
    return false
end
function modifier_fountain_anti_camp_watcher.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    if self:GetParent():GetTeamNumber() ~= DOTA_TEAM_BADGUYS then
        return
    end
    self:StartIntervalThink(POLL_INTERVAL)
end
function modifier_fountain_anti_camp_watcher.prototype.OnIntervalThink(self)
    if not IsServer() then
        return
    end
    if not self.checked then
        local state = GameRules:State_Get()
        if state < DOTA_GAMERULES_STATE_PRE_GAME then
            return
        end
        self.checked = true
        local humanCount = PlayerHelper:GetHumamPlayerCount()
        local canRun = IsInToolsMode() or humanCount >= 2
        print((((((("[FountainAntiCamp] check state=" .. tostring(state)) .. " toolsMode=") .. tostring(IsInToolsMode())) .. " humanCount=") .. tostring(humanCount)) .. " canRun=") .. tostring(canRun))
        if canRun then
            ListenToGameEvent(
                "entity_killed",
                function(____, keys) return self:OnEntityKilled(keys) end,
                self
            )
        else
            self:StartIntervalThink(-1)
            return
        end
    end
    local fountain = self:GetParent()
    local ability = self:GetAbility()
    if not ability then
        return
    end
    local enemies = FindUnitsInRadius(
        fountain:GetTeamNumber(),
        fountain:GetAbsOrigin(),
        nil,
        ability:GetSpecialValueFor("radius"),
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        FIND_ANY_ORDER,
        false
    )
    for ____, hero in ipairs(enemies) do
        do
            if not hero:IsRealHero() or not PlayerHelper:IsHumanPlayer(hero) then
                goto __continue21
            end
            if hero:HasModifier(LOCK_MODIFIER_NAME) then
                hero:AddNewModifier(fountain, ability, LOCK_MODIFIER_NAME, {duration = DEBUFF_DURATION})
                goto __continue21
            end
            local ____opt_0 = hero:FindModifierByName(STACK_MODIFIER_NAME)
            local stackCount = (____opt_0 and ____opt_0:GetStackCount() or 0) + 1
            if stackCount >= LOCK_STACK_THRESHOLD then
                hero:RemoveModifierByName(STACK_MODIFIER_NAME)
                hero:AddNewModifier(fountain, ability, LOCK_MODIFIER_NAME, {duration = DEBUFF_DURATION})
            else
                hero:AddNewModifier(fountain, ability, STACK_MODIFIER_NAME, {duration = DEBUFF_DURATION}):SetStackCount(stackCount)
            end
        end
        ::__continue21::
    end
end
function modifier_fountain_anti_camp_watcher.prototype.OnEntityKilled(self, keys)
    local ability = self:GetAbility()
    if not ability then
        return
    end
    local fountain = self:GetParent()
    local victim = self:GetBaseNpc(keys.entindex_killed)
    if not self:IsFountainAiHero(victim, fountain) then
        return
    end
    local radius = ability:GetSpecialValueFor("radius")
    if victim:GetAbsOrigin():__sub(fountain:GetAbsOrigin()):Length2D() > radius then
        return
    end
    local target = self:ResolveHumanOwnerHero(self:GetBaseNpc(keys.entindex_attacker))
    if not target or not target:IsAlive() then
        return
    end
    self:LaunchRetaliation(victim, target)
end
function modifier_fountain_anti_camp_watcher.prototype.IsFountainAiHero(self, unit, fountain)
    return unit ~= nil and not unit:IsNull() and unit:IsRealHero() and unit:GetTeamNumber() == fountain:GetTeamNumber() and PlayerHelper:IsBotPlayerByPlayerId(unit:GetPlayerOwnerID())
end
function modifier_fountain_anti_camp_watcher.prototype.LaunchRetaliation(self, victim, target)
    local ability = self:GetAbility()
    if not ability then
        return
    end
    local projectileSpeed = ability:GetSpecialValueFor("retaliation_projectile_speed")
    if projectileSpeed <= 0 then
        return
    end
    ProjectileManager:CreateTrackingProjectile({
        Target = target,
        Source = self:GetParent(),
        Ability = ability,
        EffectName = RETALIATION_PROJECTILE,
        iMoveSpeed = projectileSpeed,
        vSourceLoc = victim:GetAbsOrigin(),
        bDodgeable = false,
        bIgnoreObstructions = true,
        flExpireTime = GameRules:GetGameTime() + RETALIATION_EXPIRE_TIME
    })
end
function modifier_fountain_anti_camp_watcher.prototype.GetBaseNpc(self, entityIndex)
    if not entityIndex or entityIndex <= 0 then
        return nil
    end
    local entity = EntIndexToHScript(entityIndex)
    if not entity or entity:IsNull() or not entity:IsBaseNPC() then
        return nil
    end
    return entity
end
function modifier_fountain_anti_camp_watcher.prototype.ResolveHumanOwnerHero(self, unit)
    if not unit or unit:IsNull() then
        return nil
    end
    local playerId = unit:GetPlayerOwnerID()
    if playerId < 0 or not PlayerHelper:IsHumanPlayerByPlayerId(playerId) then
        return nil
    end
    local hero = PlayerResource:GetSelectedHeroEntity(playerId)
    return hero and not hero:IsNull() and hero:IsRealHero() and hero or nil
end
modifier_fountain_anti_camp_watcher = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/fountain_anti_camp")},
    modifier_fountain_anti_camp_watcher
)
____exports.modifier_fountain_anti_camp_watcher = modifier_fountain_anti_camp_watcher
____exports.modifier_fountain_anti_camp_stack = __TS__Class()
local modifier_fountain_anti_camp_stack = ____exports.modifier_fountain_anti_camp_stack
modifier_fountain_anti_camp_stack.name = "modifier_fountain_anti_camp_stack"
__TS__ClassExtends(modifier_fountain_anti_camp_stack, BaseModifier)
function modifier_fountain_anti_camp_stack.prototype.IsHidden(self)
    return false
end
function modifier_fountain_anti_camp_stack.prototype.IsDebuff(self)
    return true
end
function modifier_fountain_anti_camp_stack.prototype.IsPurgable(self)
    return false
end
function modifier_fountain_anti_camp_stack.prototype.RemoveOnDeath(self)
    return true
end
function modifier_fountain_anti_camp_stack.prototype.GetTexture(self)
    return "action_lockenemytower"
end
modifier_fountain_anti_camp_stack = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/fountain_anti_camp")},
    modifier_fountain_anti_camp_stack
)
____exports.modifier_fountain_anti_camp_stack = modifier_fountain_anti_camp_stack
____exports.modifier_fountain_anti_camp_lock = __TS__Class()
local modifier_fountain_anti_camp_lock = ____exports.modifier_fountain_anti_camp_lock
modifier_fountain_anti_camp_lock.name = "modifier_fountain_anti_camp_lock"
__TS__ClassExtends(modifier_fountain_anti_camp_lock, BaseModifier)
function modifier_fountain_anti_camp_lock.prototype.IsHidden(self)
    return false
end
function modifier_fountain_anti_camp_lock.prototype.IsDebuff(self)
    return true
end
function modifier_fountain_anti_camp_lock.prototype.IsPurgable(self)
    return false
end
function modifier_fountain_anti_camp_lock.prototype.RemoveOnDeath(self)
    return true
end
function modifier_fountain_anti_camp_lock.prototype.GetTexture(self)
    return "action_lockenemytower"
end
function modifier_fountain_anti_camp_lock.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    parent:Purge(
        true,
        false,
        false,
        false,
        true
    )
    parent:RemoveModifierByName("modifier_black_king_bar_immune")
end
function modifier_fountain_anti_camp_lock.prototype.CheckState(self)
    return {[MODIFIER_STATE_MUTED] = true, [MODIFIER_STATE_SILENCED] = true, [MODIFIER_STATE_PASSIVES_DISABLED] = true, [MODIFIER_STATE_DISARMED] = true}
end
function modifier_fountain_anti_camp_lock.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_DISABLE_HEALING, MODIFIER_PROPERTY_DISABLE_MANA_GAIN, MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE}
end
function modifier_fountain_anti_camp_lock.prototype.GetDisableHealing(self)
    return 1
end
function modifier_fountain_anti_camp_lock.prototype.GetDisableManaGain(self)
    return 1
end
function modifier_fountain_anti_camp_lock.prototype.GetModifierMoveSpeed_Absolute(self)
    local ____opt_2 = self:GetAbility()
    return ____opt_2 and ____opt_2:GetSpecialValueFor("move_speed") or 400
end
modifier_fountain_anti_camp_lock = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/fountain_anti_camp")},
    modifier_fountain_anti_camp_lock
)
____exports.modifier_fountain_anti_camp_lock = modifier_fountain_anti_camp_lock
return ____exports
