local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____modifier_2Devent_2Dhub = require("modules.modifier-event.modifier-event-hub")
local ModifierEventHub = ____modifier_2Devent_2Dhub.ModifierEventHub
local ____damage_2Dcalculation = require("utils.damage-calculation")
local calculateStatusResistedDuration = ____damage_2Dcalculation.calculateStatusResistedDuration
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseItem = ____dota_ts_adapter.BaseItem
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____base_item_modifier = require("items.ts_items.base_item_modifier")
local BaseItemModifier = ____base_item_modifier.BaseItemModifier
local ____scepter_2Dregistry = require("items.ts_items.scepter-registry")
local AddScepterPassive = ____scepter_2Dregistry.AddScepterPassive
local RemoveScepterPassive = ____scepter_2Dregistry.RemoveScepterPassive
--- 法杖系列（魔云法杖、仙云法杖、魔龙狂舞）：被动按智力给技能增强，同一英雄带多件只取系数最高的一件；主动效果都是 KV modifier。
local ScepterItem = __TS__Class()
ScepterItem.name = "ScepterItem"
__TS__ClassExtends(ScepterItem, BaseItem)
function ScepterItem.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    caster:EmitSound(self.castSound)
    ApplyItemDataDrivenModifier(
        nil,
        caster,
        caster,
        self.activeModifierName,
        {duration = self:GetSpecialValueFor("active_duration")}
    )
end
local ScepterPassiveModifier = __TS__Class()
ScepterPassiveModifier.name = "ScepterPassiveModifier"
__TS__ClassExtends(ScepterPassiveModifier, BaseItemModifier)
function ScepterPassiveModifier.prototype.____constructor(self, ...)
    BaseItemModifier.prototype.____constructor(self, ...)
    self.vanillaModifierNames = {"modifier_item_kaya"}
    self.ampPerInt = 0
    self.effective = false
end
function ScepterPassiveModifier.prototype.SetEffective(self, effective)
    self.effective = effective
end
function ScepterPassiveModifier.prototype.OnCreated(self)
    local ____opt_0 = self:GetAbility()
    self.ampPerInt = ____opt_0 and ____opt_0:GetSpecialValueFor("spell_amp_per_int") or 0
    BaseItemModifier.prototype.OnCreated(self)
    AddScepterPassive(
        nil,
        self:GetParent():entindex(),
        self
    )
end
function ScepterPassiveModifier.prototype.OnDestroy(self)
    BaseItemModifier.prototype.OnDestroy(self)
    RemoveScepterPassive(
        nil,
        self:GetParent():entindex(),
        self
    )
end
function ScepterPassiveModifier.prototype.GetAttributes(self)
    return bit.bor(
        bit.bor(MODIFIER_ATTRIBUTE_PERMANENT, MODIFIER_ATTRIBUTE_MULTIPLE),
        MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE
    )
end
function ScepterPassiveModifier.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE}
end
function ScepterPassiveModifier.prototype.GetModifierSpellAmplify_Percentage(self)
    local parent = self:GetParent()
    if not self.effective or not parent:IsHero() then
        return 0
    end
    return parent:GetIntellect(false) * self.ampPerInt
end
____exports.ItemMagicScepter = __TS__Class()
local ItemMagicScepter = ____exports.ItemMagicScepter
ItemMagicScepter.name = "ItemMagicScepter"
__TS__ClassExtends(ItemMagicScepter, ScepterItem)
function ItemMagicScepter.prototype.____constructor(self, ...)
    ScepterItem.prototype.____constructor(self, ...)
    self.activeModifierName = "modifier_item_magic_scepter_active"
    self.castSound = "arcane_scepter"
end
function ItemMagicScepter.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_item_magic_scepter.name
end
ItemMagicScepter = __TS__DecorateLegacy(
    {registerAbility(nil, "item_magic_scepter")},
    ItemMagicScepter
)
____exports.ItemMagicScepter = ItemMagicScepter
____exports.modifier_item_magic_scepter = __TS__Class()
local modifier_item_magic_scepter = ____exports.modifier_item_magic_scepter
modifier_item_magic_scepter.name = "modifier_item_magic_scepter"
__TS__ClassExtends(modifier_item_magic_scepter, ScepterPassiveModifier)
function modifier_item_magic_scepter.prototype.____constructor(self, ...)
    ScepterPassiveModifier.prototype.____constructor(self, ...)
    self.statsModifierName = "modifier_item_magic_scepter_stats"
end
modifier_item_magic_scepter = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_magic_scepter")},
    modifier_item_magic_scepter
)
____exports.modifier_item_magic_scepter = modifier_item_magic_scepter
____exports.ItemHallowedScepter = __TS__Class()
local ItemHallowedScepter = ____exports.ItemHallowedScepter
ItemHallowedScepter.name = "ItemHallowedScepter"
__TS__ClassExtends(ItemHallowedScepter, ScepterItem)
function ItemHallowedScepter.prototype.____constructor(self, ...)
    ScepterItem.prototype.____constructor(self, ...)
    self.activeModifierName = "modifier_item_hallowed_scepter_active"
    self.castSound = "arcane_scepter"
end
function ItemHallowedScepter.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_item_hallowed_scepter.name
end
ItemHallowedScepter = __TS__DecorateLegacy(
    {registerAbility(nil, "item_hallowed_scepter")},
    ItemHallowedScepter
)
____exports.ItemHallowedScepter = ItemHallowedScepter
____exports.modifier_item_hallowed_scepter = __TS__Class()
local modifier_item_hallowed_scepter = ____exports.modifier_item_hallowed_scepter
modifier_item_hallowed_scepter.name = "modifier_item_hallowed_scepter"
__TS__ClassExtends(modifier_item_hallowed_scepter, ScepterPassiveModifier)
function modifier_item_hallowed_scepter.prototype.____constructor(self, ...)
    ScepterPassiveModifier.prototype.____constructor(self, ...)
    self.statsModifierName = "modifier_item_hallowed_scepter_stats"
end
modifier_item_hallowed_scepter = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_magic_scepter")},
    modifier_item_hallowed_scepter
)
____exports.modifier_item_hallowed_scepter = modifier_item_hallowed_scepter
local CRIT_BLADE_ACTIVE = "modifier_item_magic_crit_blade_active"
local CRIT_BLADE_MRES_DEBUFF = "modifier_item_magic_crit_blade_mres_debuff"
local CRIT_BLADE_CAST_PARTICLE = "particles/items2_fx/veil_of_discord.vpcf"
____exports.ItemMagicCritBlade = __TS__Class()
local ItemMagicCritBlade = ____exports.ItemMagicCritBlade
ItemMagicCritBlade.name = "ItemMagicCritBlade"
__TS__ClassExtends(ItemMagicCritBlade, ScepterItem)
function ItemMagicCritBlade.prototype.____constructor(self, ...)
    ScepterItem.prototype.____constructor(self, ...)
    self.activeModifierName = CRIT_BLADE_ACTIVE
    self.castSound = "Hero_DragonKnight.BreathFire"
end
function ItemMagicCritBlade.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_item_magic_crit_blade.name
end
function ItemMagicCritBlade.prototype.OnSpellStart(self)
    ScepterItem.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("active_duration")
    local radius = self:GetSpecialValueFor("active_radius")
    local particle = ParticleManager:CreateParticle(CRIT_BLADE_CAST_PARTICLE, PATTACH_ABSORIGIN, caster)
    ParticleManager:SetParticleControl(
        particle,
        1,
        Vector(radius, radius, radius)
    )
    ParticleManager:ReleaseParticleIndex(particle)
    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        bit.bor(DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_BASIC),
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    for ____, enemy in ipairs(enemies) do
        ApplyItemDataDrivenModifier(
            nil,
            caster,
            enemy,
            CRIT_BLADE_MRES_DEBUFF,
            {duration = calculateStatusResistedDuration(nil, duration, enemy)}
        )
    end
end
ItemMagicCritBlade = __TS__DecorateLegacy(
    {registerAbility(nil, "item_magic_crit_blade")},
    ItemMagicCritBlade
)
____exports.ItemMagicCritBlade = ItemMagicCritBlade
--- 魔龙狂舞被动：主动期间智力法强翻倍，并对魔法与纯粹伤害判定法术暴击。
____exports.modifier_item_magic_crit_blade = __TS__Class()
local modifier_item_magic_crit_blade = ____exports.modifier_item_magic_crit_blade
modifier_item_magic_crit_blade.name = "modifier_item_magic_crit_blade"
__TS__ClassExtends(modifier_item_magic_crit_blade, ScepterPassiveModifier)
function modifier_item_magic_crit_blade.prototype.____constructor(self, ...)
    ScepterPassiveModifier.prototype.____constructor(self, ...)
    self.statsModifierName = "modifier_item_magic_crit_blade_stats"
    self.activeMultiplier = 1
    self.critChance = 0
    self.critMultiplier = 1
    self.lastCritTime = 0
end
function modifier_item_magic_crit_blade.prototype.OnCreated(self)
    local ability = self:GetAbility()
    self.activeMultiplier = ability and ability:GetSpecialValueFor("spell_amp_multiplier") or 1
    self.critChance = ability and ability:GetSpecialValueFor("spell_crit_chance") or 0
    self.critMultiplier = (ability and ability:GetSpecialValueFor("spell_crit_multiplier") or 100) / 100
    ScepterPassiveModifier.prototype.OnCreated(self)
    if IsServer() then
        ModifierEventHub:RegisterDamageByAttacker(
            self:GetParent(),
            self,
            function(event) return self:OnParentDealDamage(event) end
        )
    end
end
function modifier_item_magic_crit_blade.prototype.OnDestroy(self)
    ScepterPassiveModifier.prototype.OnDestroy(self)
    if IsServer() then
        ModifierEventHub:UnregisterDamageByAttacker(
            self:GetParent(),
            self
        )
    end
end
function modifier_item_magic_crit_blade.prototype.GetModifierSpellAmplify_Percentage(self)
    local amp = ScepterPassiveModifier.prototype.GetModifierSpellAmplify_Percentage(self)
    if amp == 0 or not self:GetParent():HasModifier(CRIT_BLADE_ACTIVE) then
        return amp
    end
    return amp * self.activeMultiplier
end
function modifier_item_magic_crit_blade.prototype.OnParentDealDamage(self, event)
    if not self.effective then
        return
    end
    if event.original_damage < 50 then
        return
    end
    if event.damage_type == DAMAGE_TYPE_PHYSICAL then
        return
    end
    if bit.band(
        event.damage_flags,
        bit.bor(DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION, DOTA_DAMAGE_FLAG_REFLECTION)
    ) ~= 0 then
        return
    end
    local target = event.unit
    if target:IsBuilding() then
        return
    end
    local now = GameRules:GetGameTime()
    if now < self.lastCritTime + 0.1 then
        return
    end
    if RandomFloat(0, 100) > self.critChance then
        return
    end
    self.lastCritTime = now
    ApplyDamage({
        victim = target,
        attacker = event.attacker,
        damage = event.original_damage * (self.critMultiplier - 1),
        damage_type = event.damage_type,
        damage_flags = bit.bor(DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION, DOTA_DAMAGE_FLAG_REFLECTION),
        ability = self:GetAbility()
    })
    SendOverheadEventMessage(
        nil,
        OVERHEAD_ALERT_DAMAGE,
        target,
        event.damage * self.critMultiplier,
        nil
    )
end
modifier_item_magic_crit_blade = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_magic_scepter")},
    modifier_item_magic_crit_blade
)
____exports.modifier_item_magic_crit_blade = modifier_item_magic_crit_blade
return ____exports
