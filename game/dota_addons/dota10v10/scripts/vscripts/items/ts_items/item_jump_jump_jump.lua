local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____damage_2Dcalculation = require("utils.damage-calculation")
local calculateStatusResistedDuration = ____damage_2Dcalculation.calculateStatusResistedDuration
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseItem = ____dota_ts_adapter.BaseItem
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____base_item_modifier = require("items.ts_items.base_item_modifier")
local BaseItemModifier = ____base_item_modifier.BaseItemModifier
--- 跳！跳！跳！刀：正常施放跳过去化身流星砸下，备用施放原地召唤星落砸远处。
____exports.ItemJumpJumpJump = __TS__Class()
local ItemJumpJumpJump = ____exports.ItemJumpJumpJump
ItemJumpJumpJump.name = "ItemJumpJumpJump"
__TS__ClassExtends(ItemJumpJumpJump, BaseItem)
function ItemJumpJumpJump.prototype.GetIntrinsicModifierName(self)
    return ____exports.ModifierItemJumpJumpJumpPassive.name
end
function ItemJumpJumpJump.prototype.GetCastRange(self)
    return self:GetSpecialValueFor(self:IsMeteorArmed() and "remote_cast_range" or "blink_range")
end
function ItemJumpJumpJump.prototype.GetAOERadius(self)
    return self:GetSpecialValueFor("impact_radius")
end
function ItemJumpJumpJump.prototype.CastFilterResultLocation(self)
    if IsServer() and not self:IsMeteorArmed() and self:GetCaster():IsRooted() then
        return UF_FAIL_CUSTOM
    end
    return UF_SUCCESS
end
function ItemJumpJumpJump.prototype.GetCustomCastErrorLocation(self)
    return "#dota_hud_error_jump_jump_jump_rooted"
end
function ItemJumpJumpJump.prototype.MeteorByDefault(self)
    return false
end
function ItemJumpJumpJump.prototype.IsMeteorArmed(self)
    return (IsServer() and self:GetAltCastState()) ~= self:MeteorByDefault()
end
function ItemJumpJumpJump.prototype.OnSpellStart(self)
    if self:ShouldAltCast() ~= self:MeteorByDefault() then
        self:CallMeteor()
    else
        self:BlinkAndFall()
    end
end
function ItemJumpJumpJump.prototype.BlinkAndFall(self)
    local caster = self:GetCaster()
    local target = self:GetCursorPosition()
    caster:EmitSound("DOTA_Item.BlinkDagger.Activate")
    local startFx = ParticleManager:CreateParticle("particles/items_fx/blink_dagger_start.vpcf", PATTACH_ABSORIGIN, caster)
    ParticleManager:ReleaseParticleIndex(startFx)
    FindClearSpaceForUnit(caster, target, true)
    ProjectileManager:ProjectileDodge(caster)
    caster:EmitSound("DOTA_Item.MeteorHammer.Cast")
    caster:EmitSound("Blink_Layer.Swift")
    caster:EmitSound("Blink_Layer.Arcane")
    local endFx = ParticleManager:CreateParticle("particles/items_fx/blink_dagger_end.vpcf", PATTACH_ABSORIGIN, caster)
    ParticleManager:ReleaseParticleIndex(endFx)
    local fallTime = self:GetSpecialValueFor("meteor_fall_time")
    self:PlayMeteorFall(
        caster:GetAbsOrigin(),
        fallTime
    )
    caster:AddNewModifier(caster, self, ____exports.modifier_item_jump_jump_jump_meteor_form.name, {duration = fallTime})
    Timers:CreateTimer(
        fallTime,
        function()
            if not IsValidEntity(self) or not IsValidEntity(caster) then
                return
            end
            self:OnLanded(caster)
        end
    )
end
function ItemJumpJumpJump.prototype.OnLanded(self, caster)
    local origin = caster:GetAbsOrigin()
    local radius = self:GetSpecialValueFor("impact_radius")
    caster:EmitSound("Blink_Layer.Overwhelming")
    local burstFx = ParticleManager:CreateParticle("particles/items3_fx/blink_overwhelming_burst.vpcf", PATTACH_CUSTOMORIGIN, caster)
    ParticleManager:SetParticleControl(burstFx, 0, origin)
    ParticleManager:SetParticleControl(
        burstFx,
        1,
        Vector(radius, radius, radius)
    )
    ParticleManager:ReleaseParticleIndex(burstFx)
    local buffDuration = self:GetSpecialValueFor("buff_duration")
    caster:AddNewModifier(caster, self, "modifier_item_swift_blink_buff", {duration = buffDuration})
    caster:AddNewModifier(caster, self, "modifier_item_arcane_blink_buff", {duration = buffDuration})
    local heal = self:GetSpecialValueFor("heal_amount")
    local mana = self:GetSpecialValueFor("mana_amount")
    caster:Heal(heal, self)
    caster:GiveMana(mana)
    SendOverheadEventMessage(
        nil,
        OVERHEAD_ALERT_HEAL,
        caster,
        heal,
        nil
    )
    SendOverheadEventMessage(
        nil,
        OVERHEAD_ALERT_MANA_ADD,
        caster,
        mana,
        nil
    )
    local slowDuration = self:GetSpecialValueFor("stun_duration") + self:GetSpecialValueFor("slow_duration")
    for ____, enemy in ipairs(self:Impact(caster, origin)) do
        do
            if enemy:IsBuilding() then
                goto __continue17
            end
            enemy:AddNewModifier(
                caster,
                self,
                "modifier_item_overwhelming_blink_debuff",
                {duration = calculateStatusResistedDuration(nil, slowDuration, enemy)}
            )
        end
        ::__continue17::
    end
end
function ItemJumpJumpJump.prototype.CallMeteor(self)
    local caster = self:GetCaster()
    local target = self:GetCursorPosition()
    local landTime = self:GetSpecialValueFor("remote_land_time")
    caster:EmitSound("DOTA_Item.MeteorHammer.Cast")
    self:PlayMeteorFall(target, landTime)
    Timers:CreateTimer(
        landTime,
        function()
            if not IsValidEntity(self) or not IsValidEntity(caster) then
                return
            end
            self:Impact(caster, target)
        end
    )
end
function ItemJumpJumpJump.prototype.PlayMeteorFall(self, target, fallTime)
    local fx = ParticleManager:CreateParticle("particles/items4_fx/meteor_hammer_spell.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(
        fx,
        0,
        target:__add(Vector(0, 0, 1000))
    )
    ParticleManager:SetParticleControl(fx, 1, target)
    ParticleManager:SetParticleControl(
        fx,
        2,
        Vector(fallTime, 0, 0)
    )
    ParticleManager:ReleaseParticleIndex(fx)
end
function ItemJumpJumpJump.prototype.Impact(self, caster, origin)
    EmitSoundOnLocationWithCaster(origin, "DOTA_Item.MeteorHammer.Impact", caster)
    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        origin,
        nil,
        self:GetSpecialValueFor("impact_radius"),
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    local stunDuration = self:GetSpecialValueFor("stun_duration")
    local burnDuration = self:GetSpecialValueFor("burn_duration")
    local allStats = caster:IsHero() and caster:GetStrength() + caster:GetAgility() + caster:GetIntellect(false) or 0
    local buildingDamage = self:GetSpecialValueFor("impact_damage_buildings") + allStats * self:GetSpecialValueFor("impact_stat_pct_buildings") / 100
    local unitDamage = self:GetSpecialValueFor("impact_damage_units") + allStats * self:GetSpecialValueFor("impact_stat_pct_units") / 100
    for ____, enemy in ipairs(enemies) do
        local isBuilding = enemy:IsBuilding()
        ApplyDamage({
            attacker = caster,
            victim = enemy,
            damage = isBuilding and buildingDamage or unitDamage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self
        })
        enemy:AddNewModifier(
            caster,
            self,
            "modifier_item_meteor_hammer_burn",
            {duration = calculateStatusResistedDuration(nil, burnDuration, enemy)}
        )
        if not isBuilding then
            enemy:AddNewModifier(
                caster,
                self,
                "modifier_stunned",
                {duration = calculateStatusResistedDuration(nil, stunDuration, enemy)}
            )
        end
    end
    return enemies
end
ItemJumpJumpJump = __TS__DecorateLegacy(
    {registerAbility(nil, "item_jump_jump_jump")},
    ItemJumpJumpJump
)
____exports.ItemJumpJumpJump = ItemJumpJumpJump
--- 落！落！落！刀：施放方式对调，免得想砸星落时误跳进人堆。
____exports.ItemFallFallFall = __TS__Class()
local ItemFallFallFall = ____exports.ItemFallFallFall
ItemFallFallFall.name = "ItemFallFallFall"
__TS__ClassExtends(ItemFallFallFall, ____exports.ItemJumpJumpJump)
function ItemFallFallFall.prototype.MeteorByDefault(self)
    return true
end
ItemFallFallFall = __TS__DecorateLegacy(
    {registerAbility(nil, "item_fall_fall_fall")},
    ItemFallFallFall
)
____exports.ItemFallFallFall = ItemFallFallFall
____exports.ModifierItemJumpJumpJumpPassive = __TS__Class()
local ModifierItemJumpJumpJumpPassive = ____exports.ModifierItemJumpJumpJumpPassive
ModifierItemJumpJumpJumpPassive.name = "ModifierItemJumpJumpJumpPassive"
__TS__ClassExtends(ModifierItemJumpJumpJumpPassive, BaseItemModifier)
function ModifierItemJumpJumpJumpPassive.prototype.____constructor(self, ...)
    BaseItemModifier.prototype.____constructor(self, ...)
    self.statsModifierName = ""
    self.vanillaModifierNames = {"modifier_item_meteor_hammer", "modifier_item_blink_dagger"}
end
ModifierItemJumpJumpJumpPassive = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_jump_jump_jump", "modifier_item_jump_jump_jump")},
    ModifierItemJumpJumpJumpPassive
)
____exports.ModifierItemJumpJumpJumpPassive = ModifierItemJumpJumpJumpPassive
____exports.modifier_item_jump_jump_jump_meteor_form = __TS__Class()
local modifier_item_jump_jump_jump_meteor_form = ____exports.modifier_item_jump_jump_jump_meteor_form
modifier_item_jump_jump_jump_meteor_form.name = "modifier_item_jump_jump_jump_meteor_form"
__TS__ClassExtends(modifier_item_jump_jump_jump_meteor_form, BaseModifier)
function modifier_item_jump_jump_jump_meteor_form.prototype.IsHidden(self)
    return true
end
function modifier_item_jump_jump_jump_meteor_form.prototype.IsPurgable(self)
    return false
end
function modifier_item_jump_jump_jump_meteor_form.prototype.CheckState(self)
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_UNTARGETABLE] = true
    }
end
function modifier_item_jump_jump_jump_meteor_form.prototype.OnCreated(self)
    if IsServer() then
        self:GetParent():AddNoDraw()
    end
end
function modifier_item_jump_jump_jump_meteor_form.prototype.OnDestroy(self)
    if IsServer() then
        self:GetParent():RemoveNoDraw()
    end
end
modifier_item_jump_jump_jump_meteor_form = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_jump_jump_jump")},
    modifier_item_jump_jump_jump_meteor_form
)
____exports.modifier_item_jump_jump_jump_meteor_form = modifier_item_jump_jump_jump_meteor_form
return ____exports
