local ____lualib = require("lualib_bundle")
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local __TS__Delete = ____lualib.__TS__Delete
local ____exports = {}
local ____lifesteal = require("modules.lifesteal.lifesteal")
local Lifesteal = ____lifesteal.Lifesteal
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
local SHOTGUN_COOLDOWN_MODIFIERS = {"modifier_item_shotgun_cooldown", "modifier_item_shotgun_v2_cooldown", "modifier_item_six_paths_reincarnation_gun_cooldown"}
local REINCARNATION_DAMAGE_TYPES = {DAMAGE_TYPE_PHYSICAL, DAMAGE_TYPE_MAGICAL, DAMAGE_TYPE_PURE}
local function rollReincarnationDamageType(self)
    return REINCARNATION_DAMAGE_TYPES[RandomInt(0, #REINCARNATION_DAMAGE_TYPES - 1) + 1]
end
local function hasShotgunCooldown(self, unit)
    return __TS__ArraySome(
        SHOTGUN_COOLDOWN_MODIFIERS,
        function(____, modifierName) return unit:HasModifier(modifierName) end
    )
end
local function capPureDamageByArmor(self, rawDamage, target, capMultiplier)
    local armor = target:GetPhysicalArmorValue(false)
    if armor <= 0 then
        return rawDamage
    end
    local armorMultiplier = 1 - 0.06 * armor / (1 + 0.06 * armor)
    return math.min(rawDamage, rawDamage * armorMultiplier * capMultiplier)
end
____exports.ItemSixPathsReincarnationGun = __TS__Class()
local ItemSixPathsReincarnationGun = ____exports.ItemSixPathsReincarnationGun
ItemSixPathsReincarnationGun.name = "ItemSixPathsReincarnationGun"
__TS__ClassExtends(ItemSixPathsReincarnationGun, BaseItem)
function ItemSixPathsReincarnationGun.prototype.GetIntrinsicModifierName(self)
    return "modifier_item_six_paths_reincarnation_gun"
end
function ItemSixPathsReincarnationGun.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    caster:AddNewModifier(
        caster,
        self,
        "modifier_item_six_paths_reincarnation_gun_active",
        {duration = self:GetSpecialValueFor("active_duration")}
    )
end
ItemSixPathsReincarnationGun = __TS__DecorateLegacy(
    {registerAbility(nil, "item_six_paths_reincarnation_gun")},
    ItemSixPathsReincarnationGun
)
____exports.ItemSixPathsReincarnationGun = ItemSixPathsReincarnationGun
____exports.ModifierItemSixPathsReincarnationGun = __TS__Class()
local ModifierItemSixPathsReincarnationGun = ____exports.ModifierItemSixPathsReincarnationGun
ModifierItemSixPathsReincarnationGun.name = "ModifierItemSixPathsReincarnationGun"
__TS__ClassExtends(ModifierItemSixPathsReincarnationGun, BaseItemModifier)
function ModifierItemSixPathsReincarnationGun.prototype.____constructor(self, ...)
    BaseItemModifier.prototype.____constructor(self, ...)
    self.statsModifierName = "modifier_item_six_paths_reincarnation_gun_stats"
    self.attackRadius = 400
    self.attackPercent = 45
    self.internalCooldown = 0.05
    self.mageSlayerDuration = 3
    self.spellLifesteal = 30
    self.pureDamageCapMultiplier = 3
end
function ModifierItemSixPathsReincarnationGun.prototype.OnCreated(self)
    local ability = self:GetAbility()
    if ability then
        self.attackRadius = ability:GetSpecialValueFor("attack_radius")
        self.attackPercent = ability:GetSpecialValueFor("attack_percent")
        self.internalCooldown = ability:GetSpecialValueFor("internal_cooldown")
        self.mageSlayerDuration = ability:GetSpecialValueFor("mage_slayer_duration")
        self.spellLifesteal = ability:GetSpecialValueFor("spell_lifesteal")
        self.pureDamageCapMultiplier = ability:GetSpecialValueFor("pure_damage_cap_multiplier")
    end
    BaseItemModifier.prototype.OnCreated(self)
    if IsServer() then
        local parent = self:GetParent()
        Lifesteal:Set(parent, self, 0, self.spellLifesteal)
        ModifierEventHub:RegisterAttackLandedByAttacker(
            parent,
            self,
            function(event) return self:OnParentAttackLanded(event) end
        )
    end
end
function ModifierItemSixPathsReincarnationGun.prototype.OnRefresh(self)
    self:OnCreated()
end
function ModifierItemSixPathsReincarnationGun.prototype.OnDestroy(self)
    BaseItemModifier.prototype.OnDestroy(self)
    if IsServer() then
        local parent = self:GetParent()
        Lifesteal:Remove(parent, self)
        ModifierEventHub:UnregisterAttackLandedByAttacker(parent, self)
    end
end
function ModifierItemSixPathsReincarnationGun.prototype.OnParentAttackLanded(self, event)
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local target = event.target
    if not ability or event.attacker ~= parent or parent:IsIllusion() then
        return
    end
    if not target or target:IsNull() or target:GetTeamNumber() == parent:GetTeamNumber() then
        return
    end
    if target:IsBuilding() or target:IsOther() then
        return
    end
    local debuffDuration = calculateStatusResistedDuration(nil, self.mageSlayerDuration, target)
    target:AddNewModifier(parent, ability, "modifier_item_six_paths_reincarnation_gun_debuff", {duration = debuffDuration})
    if hasShotgunCooldown(nil, parent) then
        return
    end
    local preReductionAttackDamage = math.max(event.original_damage, 0)
    if preReductionAttackDamage <= 0 then
        return
    end
    parent:AddNewModifier(parent, ability, "modifier_item_six_paths_reincarnation_gun_cooldown", {duration = self.internalCooldown})
    local splashDamage = preReductionAttackDamage * self.attackPercent / 100
    local splashDamageType = rollReincarnationDamageType(nil)
    local enemies = FindUnitsInRadius(
        parent:GetTeamNumber(),
        target:GetAbsOrigin(),
        nil,
        self.attackRadius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        bit.bor(DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_BASIC),
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    local particle = ParticleManager:CreateParticle("particles/custom/shrapnel.vpcf", PATTACH_CUSTOMORIGIN, nil)
    ParticleManager:SetParticleControl(
        particle,
        0,
        target:GetAbsOrigin()
    )
    ParticleManager:ReleaseParticleIndex(particle)
    for ____, enemy in ipairs(enemies) do
        do
            if enemy == target then
                goto __continue22
            end
            if enemy:IsBuilding() or enemy:IsOther() then
                goto __continue22
            end
            local damage = splashDamageType == DAMAGE_TYPE_PURE and capPureDamageByArmor(nil, splashDamage, enemy, self.pureDamageCapMultiplier) or splashDamage
            ApplyDamage({
                victim = enemy,
                attacker = parent,
                damage = damage,
                damage_type = splashDamageType,
                damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_REFLECTION,
                ability = ability
            })
        end
        ::__continue22::
    end
end
ModifierItemSixPathsReincarnationGun = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_six_paths_reincarnation_gun", "modifier_item_six_paths_reincarnation_gun")},
    ModifierItemSixPathsReincarnationGun
)
____exports.ModifierItemSixPathsReincarnationGun = ModifierItemSixPathsReincarnationGun
____exports.ModifierItemSixPathsReincarnationGunCooldown = __TS__Class()
local ModifierItemSixPathsReincarnationGunCooldown = ____exports.ModifierItemSixPathsReincarnationGunCooldown
ModifierItemSixPathsReincarnationGunCooldown.name = "ModifierItemSixPathsReincarnationGunCooldown"
__TS__ClassExtends(ModifierItemSixPathsReincarnationGunCooldown, BaseItemModifier)
function ModifierItemSixPathsReincarnationGunCooldown.prototype.____constructor(self, ...)
    BaseItemModifier.prototype.____constructor(self, ...)
    self.statsModifierName = ""
end
function ModifierItemSixPathsReincarnationGunCooldown.prototype.IsHidden(self)
    return true
end
function ModifierItemSixPathsReincarnationGunCooldown.prototype.RemoveOnDeath(self)
    return true
end
ModifierItemSixPathsReincarnationGunCooldown = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_six_paths_reincarnation_gun", "modifier_item_six_paths_reincarnation_gun_cooldown")},
    ModifierItemSixPathsReincarnationGunCooldown
)
____exports.ModifierItemSixPathsReincarnationGunCooldown = ModifierItemSixPathsReincarnationGunCooldown
____exports.ModifierItemSixPathsReincarnationGunDebuff = __TS__Class()
local ModifierItemSixPathsReincarnationGunDebuff = ____exports.ModifierItemSixPathsReincarnationGunDebuff
ModifierItemSixPathsReincarnationGunDebuff.name = "ModifierItemSixPathsReincarnationGunDebuff"
__TS__ClassExtends(ModifierItemSixPathsReincarnationGunDebuff, BaseItemModifier)
function ModifierItemSixPathsReincarnationGunDebuff.prototype.____constructor(self, ...)
    BaseItemModifier.prototype.____constructor(self, ...)
    self.statsModifierName = ""
    self.spellDamageReduction = 30
    self.damagePerType = 90
    self.damageInterval = 1
    self.hasTicked = false
end
function ModifierItemSixPathsReincarnationGunDebuff.prototype.OnCreated(self)
    self:refreshValues()
    if IsServer() then
        self:StartIntervalThink(self.damageInterval)
    end
end
function ModifierItemSixPathsReincarnationGunDebuff.prototype.OnRefresh(self)
    self:refreshValues()
end
function ModifierItemSixPathsReincarnationGunDebuff.prototype.refreshValues(self)
    local ability = self:GetAbility()
    if not ability then
        return
    end
    self.spellDamageReduction = ability:GetSpecialValueFor("mage_slayer_spell_damage_reduction")
    self.damagePerType = ability:GetSpecialValueFor("mage_slayer_damage_per_type")
    self.damageInterval = ability:GetSpecialValueFor("mage_slayer_damage_interval")
end
function ModifierItemSixPathsReincarnationGunDebuff.prototype.IsHidden(self)
    return false
end
function ModifierItemSixPathsReincarnationGunDebuff.prototype.IsDebuff(self)
    return true
end
function ModifierItemSixPathsReincarnationGunDebuff.prototype.IsPurgable(self)
    return true
end
function ModifierItemSixPathsReincarnationGunDebuff.prototype.GetAttributes(self)
    return MODIFIER_ATTRIBUTE_NONE
end
function ModifierItemSixPathsReincarnationGunDebuff.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE}
end
function ModifierItemSixPathsReincarnationGunDebuff.prototype.GetModifierTotalDamageOutgoing_Percentage(self, event)
    if event.attacker == self:GetParent() and event.inflictor then
        return -self.spellDamageReduction
    end
    return 0
end
function ModifierItemSixPathsReincarnationGunDebuff.prototype.OnIntervalThink(self)
    if not IsServer() then
        return
    end
    if not self.hasTicked then
        self.hasTicked = true
        return
    end
    local target = self:GetParent()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    if not caster or not ability or not target:IsAlive() then
        return
    end
    for ____, damageType in ipairs({DAMAGE_TYPE_PHYSICAL, DAMAGE_TYPE_MAGICAL, DAMAGE_TYPE_PURE}) do
        ApplyDamage({
            victim = target,
            attacker = caster,
            damage = self.damagePerType,
            damage_type = damageType,
            damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_REFLECTION,
            ability = ability
        })
    end
end
ModifierItemSixPathsReincarnationGunDebuff = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_six_paths_reincarnation_gun", "modifier_item_six_paths_reincarnation_gun_debuff")},
    ModifierItemSixPathsReincarnationGunDebuff
)
____exports.ModifierItemSixPathsReincarnationGunDebuff = ModifierItemSixPathsReincarnationGunDebuff
____exports.ModifierItemSixPathsReincarnationGunActive = __TS__Class()
local ModifierItemSixPathsReincarnationGunActive = ____exports.ModifierItemSixPathsReincarnationGunActive
ModifierItemSixPathsReincarnationGunActive.name = "ModifierItemSixPathsReincarnationGunActive"
__TS__ClassExtends(ModifierItemSixPathsReincarnationGunActive, BaseItemModifier)
function ModifierItemSixPathsReincarnationGunActive.prototype.____constructor(self, ...)
    BaseItemModifier.prototype.____constructor(self, ...)
    self.statsModifierName = ""
    self.attackDamageTypes = {}
    self.pureDamageCapMultiplier = 3
end
function ModifierItemSixPathsReincarnationGunActive.prototype.OnCreated(self)
    if IsServer() then
        self.attackDamageTypes = {}
    end
    local ability = self:GetAbility()
    if ability then
        self.pureDamageCapMultiplier = ability:GetSpecialValueFor("pure_damage_cap_multiplier")
    end
end
function ModifierItemSixPathsReincarnationGunActive.prototype.OnRefresh(self)
    self:OnCreated()
end
function ModifierItemSixPathsReincarnationGunActive.prototype.IsHidden(self)
    return false
end
function ModifierItemSixPathsReincarnationGunActive.prototype.IsPurgable(self)
    return false
end
function ModifierItemSixPathsReincarnationGunActive.prototype.GetAttributes(self)
    return MODIFIER_ATTRIBUTE_NONE
end
function ModifierItemSixPathsReincarnationGunActive.prototype.GetTexture(self)
    return "item_six_paths_reincarnation_gun"
end
function ModifierItemSixPathsReincarnationGunActive.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ATTACK_RECORD, MODIFIER_EVENT_ON_ATTACK_LANDED, MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY, MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE}
end
function ModifierItemSixPathsReincarnationGunActive.prototype.OnAttackRecord(self, event)
    if not IsServer() or event.attacker ~= self:GetParent() then
        return
    end
    self.attackDamageTypes[event.record] = rollReincarnationDamageType(nil)
end
function ModifierItemSixPathsReincarnationGunActive.prototype.GetModifierTotalDamageOutgoing_Percentage(self, event)
    if not IsServer() then
        return 0
    end
    if event.attacker ~= self:GetParent() or event.damage_category ~= DOTA_DAMAGE_CATEGORY_ATTACK then
        return 0
    end
    if event.target:IsBuilding() or event.target:IsOther() then
        return 0
    end
    local damageType = self:getOrCreateDamageType(event.record)
    return damageType == DAMAGE_TYPE_PHYSICAL and 0 or -100
end
function ModifierItemSixPathsReincarnationGunActive.prototype.OnAttackLanded(self, event)
    if not IsServer() or event.attacker ~= self:GetParent() then
        return
    end
    if event.target:IsBuilding() or event.target:IsOther() then
        return
    end
    local damageType = self:getOrCreateDamageType(event.record)
    if damageType == DAMAGE_TYPE_PHYSICAL then
        return
    end
    local ability = self:GetAbility()
    local target = event.target
    if not ability or not target or target:IsNull() then
        return
    end
    local convertedDamage = math.max(event.original_damage, 0)
    if convertedDamage <= 0 then
        return
    end
    if damageType == DAMAGE_TYPE_PURE then
        convertedDamage = capPureDamageByArmor(nil, convertedDamage, target, self.pureDamageCapMultiplier)
    end
    ApplyDamage({
        victim = target,
        attacker = self:GetParent(),
        damage = convertedDamage,
        damage_type = damageType,
        damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_REFLECTION,
        ability = ability
    })
    local ____temp_0
    if damageType == DAMAGE_TYPE_PURE then
        ____temp_0 = OVERHEAD_ALERT_BONUS_PURE_DAMAGE
    else
        ____temp_0 = OVERHEAD_ALERT_BONUS_SPELL_DAMAGE
    end
    local overheadAlert = ____temp_0
    SendOverheadEventMessage(
        nil,
        overheadAlert,
        target,
        convertedDamage,
        nil
    )
end
function ModifierItemSixPathsReincarnationGunActive.prototype.OnAttackRecordDestroy(self, event)
    if not IsServer() or event.attacker ~= self:GetParent() then
        return
    end
    __TS__Delete(self.attackDamageTypes, event.record)
end
function ModifierItemSixPathsReincarnationGunActive.prototype.getOrCreateDamageType(self, record)
    local existing = self.attackDamageTypes[record]
    if existing ~= nil then
        return existing
    end
    local rolled = rollReincarnationDamageType(nil)
    self.attackDamageTypes[record] = rolled
    return rolled
end
ModifierItemSixPathsReincarnationGunActive = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_six_paths_reincarnation_gun", "modifier_item_six_paths_reincarnation_gun_active")},
    ModifierItemSixPathsReincarnationGunActive
)
____exports.ModifierItemSixPathsReincarnationGunActive = ModifierItemSixPathsReincarnationGunActive
return ____exports
