local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
local ____unit_2Dhelper = require("modules.helper.unit-helper")
local IsSameTeam = ____unit_2Dhelper.IsSameTeam
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseItem = ____dota_ts_adapter.BaseItem
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____base_item_modifier = require("items.ts_items.base_item_modifier")
local BaseItemModifier = ____base_item_modifier.BaseItemModifier
function ____exports.GetAbsorbSpell(self, keys, parent, item)
    if not IsServer() then
        return false
    end
    if not item then
        return false
    end
    local caster = keys.ability:GetCaster()
    if IsSameTeam(nil, caster, parent) then
        return false
    end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_templar_assassin/templar_loadout.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    local parentPos = parent:GetAbsOrigin()
    ParticleManager:SetParticleControl(particle, 0, parentPos)
    ParticleManager:SetParticleControl(particle, 1, parentPos)
    ParticleManager:SetParticleControl(
        particle,
        2,
        Vector(10, 10, 10)
    )
    ParticleManager:ReleaseParticleIndex(particle)
    local healPercent = item:GetSpecialValueFor("heal_percent")
    local healAmount = parent:GetMaxHealth() * healPercent * 0.01
    parent:Heal(healAmount, item)
    SendOverheadEventMessage(
        nil,
        OVERHEAD_ALERT_HEAL,
        parent,
        healAmount,
        nil
    )
    return true
end
____exports.ItemSaintOrb = __TS__Class()
local ItemSaintOrb = ____exports.ItemSaintOrb
ItemSaintOrb.name = "ItemSaintOrb"
__TS__ClassExtends(ItemSaintOrb, BaseItem)
function ItemSaintOrb.prototype.GetIntrinsicModifierName(self)
    return "modifier_item_saint_orb_passive"
end
function ItemSaintOrb.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local duration = self:GetSpecialValueFor("duration")
    if not target then
        return
    end
    target:EmitSound("Item.LotusOrb.Target")
    target:AddNewModifier(caster, self, "modifier_item_saint_orb_buff", {duration = duration})
    target:AddNewModifier(caster, self, "modifier_item_lotus_orb_active", {duration = duration})
end
ItemSaintOrb = __TS__DecorateLegacy(
    {registerAbility(nil, "item_saint_orb")},
    ItemSaintOrb
)
____exports.ItemSaintOrb = ItemSaintOrb
____exports.ModifierItemSaintOrbPassive = __TS__Class()
local ModifierItemSaintOrbPassive = ____exports.ModifierItemSaintOrbPassive
ModifierItemSaintOrbPassive.name = "ModifierItemSaintOrbPassive"
__TS__ClassExtends(ModifierItemSaintOrbPassive, BaseItemModifier)
function ModifierItemSaintOrbPassive.prototype.____constructor(self, ...)
    BaseItemModifier.prototype.____constructor(self, ...)
    self.statsModifierName = "modifier_item_saint_orb_stats"
    self.blockCooldown = 0
    self.lastBlockTime = 0
end
function ModifierItemSaintOrbPassive.prototype.OnCreated(self)
    BaseItemModifier.prototype.OnCreated(self)
    if IsServer() then
        local ability = self:GetAbility()
        if not ability then
            return
        end
        self.blockCooldown = ability:GetSpecialValueFor("block_cooldown")
        self.lastBlockTime = 0
    end
end
function ModifierItemSaintOrbPassive.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_ABSORB_SPELL}
end
function ModifierItemSaintOrbPassive.prototype.CheckState(self)
    return {[MODIFIER_STATE_UNSLOWABLE] = true}
end
function ModifierItemSaintOrbPassive.prototype.GetAbsorbSpell(self, keys)
    if not IsServer() then
        return 0
    end
    local parent = self:GetParent()
    local item = self:GetAbility()
    if not item then
        return 0
    end
    local currentTime = GameRules:GetGameTime()
    if currentTime - self.lastBlockTime < self.blockCooldown then
        return 0
    end
    local absorbResult = ____exports.GetAbsorbSpell(nil, keys, parent, item)
    if absorbResult then
        self.lastBlockTime = currentTime
        parent:EmitSound("DOTA_Item.LinkensSphere.Activate")
    end
    return absorbResult and 1 or 0
end
ModifierItemSaintOrbPassive = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_saint_orb", "modifier_item_saint_orb_passive")},
    ModifierItemSaintOrbPassive
)
____exports.ModifierItemSaintOrbPassive = ModifierItemSaintOrbPassive
____exports.ModifierItemSaintOrbBuff = __TS__Class()
local ModifierItemSaintOrbBuff = ____exports.ModifierItemSaintOrbBuff
ModifierItemSaintOrbBuff.name = "ModifierItemSaintOrbBuff"
__TS__ClassExtends(ModifierItemSaintOrbBuff, BaseModifier)
function ModifierItemSaintOrbBuff.prototype.IsDebuff(self)
    return false
end
function ModifierItemSaintOrbBuff.prototype.IsHidden(self)
    return false
end
function ModifierItemSaintOrbBuff.prototype.IsPurgable(self)
    return false
end
function ModifierItemSaintOrbBuff.prototype.IsPurgeException(self)
    return false
end
function ModifierItemSaintOrbBuff.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_ABSORB_SPELL}
end
function ModifierItemSaintOrbBuff.prototype.GetTexture(self)
    return "item_saint_orb"
end
function ModifierItemSaintOrbBuff.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    parent:Purge(
        false,
        true,
        false,
        false,
        false
    )
    local position = parent:GetAbsOrigin()
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_templar_assassin/templar_assassin_refraction.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControl(particle, 0, position)
    ParticleManager:SetParticleControlEnt(
        particle,
        1,
        parent,
        PATTACH_ABSORIGIN_FOLLOW,
        "attach_hitloc",
        parent:GetAbsOrigin(),
        true
    )
    ParticleManager:SetParticleControl(particle, 5, position)
    self:AddParticle(
        particle,
        false,
        false,
        20,
        false,
        false
    )
end
function ModifierItemSaintOrbBuff.prototype.GetAbsorbSpell(self, keys)
    local parent = self:GetParent()
    local item = self:GetAbility()
    local absorbResult = ____exports.GetAbsorbSpell(nil, keys, parent, item)
    if absorbResult then
        self:Destroy()
    end
    return absorbResult and 1 or 0
end
ModifierItemSaintOrbBuff = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_saint_orb", "modifier_item_saint_orb_buff")},
    ModifierItemSaintOrbBuff
)
____exports.ModifierItemSaintOrbBuff = ModifierItemSaintOrbBuff
local reflectExceptions = {
    "rubick_spell_steal",
    "shadow_shaman_shackles",
    "legion_commander_duel",
    "phantom_assassin_phantom_strike",
    "riki_blink_strike",
    "morphling_replicate"
}
function ____exports.ReflectSpellToCaster(self, keys, parent)
    if not IsServer() then
        return false
    end
    local ability = keys.ability
    local caster = ability:GetCaster()
    if IsSameTeam(nil, caster, parent) then
        return false
    end
    if not ability or __TS__ArrayIncludes(
        reflectExceptions,
        ability:GetAbilityName()
    ) then
        return false
    end
    if not parent:IsAlive() then
        return false
    end
    if parent.reflected_spell then
        parent:RemoveAbilityByHandle(parent.reflected_spell)
    end
    local sourceAbility = ability
    local reflectedAbility = parent:AddAbility(sourceAbility:GetAbilityName())
    reflectedAbility:SetLevel(sourceAbility:GetLevel())
    reflectedAbility:SetStolen(true)
    reflectedAbility:SetHidden(true)
    parent:SetCursorCastTarget(sourceAbility:GetCaster())
    local castResult = reflectedAbility:CastAbility()
    if castResult then
        parent:GiveMana(sourceAbility:GetManaCost(-1))
    end
    parent.reflected_spell = reflectedAbility
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_antimage/antimage_spellshield_reflect.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(
        particle,
        1,
        parent,
        PATTACH_POINT_FOLLOW,
        "attach_hitloc",
        parent:GetAbsOrigin(),
        true
    )
    ParticleManager:ReleaseParticleIndex(particle)
    parent:EmitSound("Item.LotusOrb.Activate")
    return castResult
end
return ____exports
