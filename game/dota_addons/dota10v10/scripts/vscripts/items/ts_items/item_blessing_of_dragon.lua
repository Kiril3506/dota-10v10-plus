local ____lualib = require("lualib_bundle")
local Set = ____lualib.Set
local __TS__New = ____lualib.__TS__New
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____modifier_ignore_invulnerable_kill = require("modifiers.global.modifier_ignore_invulnerable_kill")
local modifier_ignore_invulnerable_kill = ____modifier_ignore_invulnerable_kill.modifier_ignore_invulnerable_kill
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseItem = ____dota_ts_adapter.BaseItem
local registerAbility = ____dota_ts_adapter.registerAbility
local EXCLUDED_UNIT_NAMES = __TS__New(Set, {"npc_dota_roshan", "npc_dota_courier", "npc_dota_flying_courier", "npc_dota_miniboss"})
____exports.ItemBlessingOfDragonDestruction = __TS__Class()
local ItemBlessingOfDragonDestruction = ____exports.ItemBlessingOfDragonDestruction
ItemBlessingOfDragonDestruction.name = "ItemBlessingOfDragonDestruction"
__TS__ClassExtends(ItemBlessingOfDragonDestruction, BaseItem)
function ItemBlessingOfDragonDestruction.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    if not caster then
        return
    end
    local targets = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        FIND_UNITS_EVERYWHERE,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD,
        FIND_ANY_ORDER,
        false
    )
    for ____, target in ipairs(targets) do
        if target:IsAlive() and not EXCLUDED_UNIT_NAMES:has(target:GetUnitName()) then
            if target:IsHero() then
                target:AddNewModifier(caster, self, modifier_ignore_invulnerable_kill.name, {})
                target:Kill(self, caster)
                target:RemoveModifierByName(modifier_ignore_invulnerable_kill.name)
            else
                target:Kill(self, caster)
            end
        end
    end
    self:SpendCharge(1)
end
ItemBlessingOfDragonDestruction = __TS__DecorateLegacy(
    {registerAbility(nil, "item_blessing_of_dragon_2")},
    ItemBlessingOfDragonDestruction
)
____exports.ItemBlessingOfDragonDestruction = ItemBlessingOfDragonDestruction
return ____exports
