pcall(require, "heroes/innates/innates_support")

---@class innate_elemental_trinity:CDOTA_Ability_Lua
innate_elemental_trinity = class({})

function innate_elemental_trinity:HasInnateUpgrade(upgrade_name)
    if not upgrade_name then return false end
    if self._innate_upgrades and self._innate_upgrades[upgrade_name] == true then
        return true
    end
    if _G.INNATE_UPGRADE_ALIASES and _G.INNATE_UPGRADE_ALIASES[upgrade_name] then
        local alias = _G.INNATE_UPGRADE_ALIASES[upgrade_name]
        if self._innate_upgrades and self._innate_upgrades[alias] == true then
            return true
        end
    end
    return false
end

function innate_elemental_trinity:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true

    local caster = self:GetCaster()
    if caster and not caster:IsNull() then
        local mod = caster:FindModifierByName("modifier_innate_elemental_trinity")
        if mod and mod.OnRefresh then
            mod:OnRefresh()
        end
    end
end

function innate_elemental_trinity:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

function innate_elemental_trinity:GetIntrinsicModifierName()
    return "modifier_innate_elemental_trinity"
end

function innate_elemental_trinity:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_invoker/invoker_exort_orb.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_invoker/invoker_wex_orb.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_invoker/invoker_quas_orb.vpcf", context)
    PrecacheResource("particle", "particles/items_fx/chain_lightning.vpcf", context)
    PrecacheResource("particle", "particles/generic_gameplay/generic_lifesteal.vpcf", context)
    PrecacheResource("particle", "particles/generic_gameplay/generic_slow.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_jakiro/jakiro_liquid_fire_explosion.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_chen/chen_hand_of_god.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_invoker.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_items.vsndevts", context)
end

LinkLuaModifier("modifier_innate_elemental_trinity", "heroes/innates/innate_elemental_trinity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_elemental_trinity_orb", "heroes/innates/innate_elemental_trinity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_elemental_trinity_fire", "heroes/innates/innate_elemental_trinity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_elemental_trinity_ice", "heroes/innates/innate_elemental_trinity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_elemental_trinity_lightning", "heroes/innates/innate_elemental_trinity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_elemental_trinity_wind", "heroes/innates/innate_elemental_trinity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_elemental_trinity_cold", "heroes/innates/innate_elemental_trinity", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------
-- Controller Modifier: modifier_innate_elemental_trinity
--------------------------------------------------------------------------------
modifier_innate_elemental_trinity = class({})

function modifier_innate_elemental_trinity:IsHidden() return true end
function modifier_innate_elemental_trinity:IsPurgable() return false end
function modifier_innate_elemental_trinity:RemoveOnDeath() return false end
function modifier_innate_elemental_trinity:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT end

function modifier_innate_elemental_trinity:OnCreated()
    self.ability = self:GetAbility()
    self.caster = self:GetCaster()
    self.current_element = 1 -- 1: Fire, 2: Ice, 3: Lightning
    self.cycle_time = 12.0
    self.elapsed = 0

    if IsServer() then
        self:StartIntervalThink(0.5)
        self:ApplyCurrentElement()
    end
end

function modifier_innate_elemental_trinity:OnRefresh()
    if not IsServer() then return end
    if not self.caster or self.caster:IsNull() then return end

    if self.ability and self.ability:HasInnateUpgrade("et_elemental_unity") then
        self:ApplyAllElements()
    else
        self:RefreshActiveElements()
    end

    if self.ability and self.ability:HasInnateUpgrade("et_nature_power") and not self.nature_power_triggered then
        self.nature_power_triggered = true
        self:TriggerNaturePower()
    end
end

function modifier_innate_elemental_trinity:OnIntervalThink()
    if not IsServer() then return end
    if not self.caster or self.caster:IsNull() or not self.caster:IsAlive() then return end

    local has_unity = self.ability and self.ability:HasInnateUpgrade("et_elemental_unity")
    local has_nature = self.ability and self.ability:HasInnateUpgrade("et_nature_power")

    if has_unity then
        self:ApplyAllElements()

        self.elapsed = self.elapsed + 0.5
        if self.elapsed >= self.cycle_time then
            self.elapsed = 0
            if has_nature then
                self:TriggerNaturePower()
            end
        end
        return
    end

    -- Normal cycle every 12 seconds
    self.elapsed = self.elapsed + 0.5
    if self.elapsed >= self.cycle_time then
        self.elapsed = 0
        self:SwitchToNextElement()
    else
        self:EnsureCurrentElementModifier()
    end
end

function modifier_innate_elemental_trinity:ApplyAllElements()
    local fire_mod = self.caster:FindModifierByName("modifier_innate_elemental_trinity_fire")
    if not fire_mod or fire_mod:GetRemainingTime() > 0 then
        self.caster:AddNewModifier(self.caster, self.ability, "modifier_innate_elemental_trinity_fire", nil)
    end

    local ice_mod = self.caster:FindModifierByName("modifier_innate_elemental_trinity_ice")
    if not ice_mod or ice_mod:GetRemainingTime() > 0 then
        self.caster:AddNewModifier(self.caster, self.ability, "modifier_innate_elemental_trinity_ice", nil)
    end

    local light_mod = self.caster:FindModifierByName("modifier_innate_elemental_trinity_lightning")
    if not light_mod or light_mod:GetRemainingTime() > 0 then
        self.caster:AddNewModifier(self.caster, self.ability, "modifier_innate_elemental_trinity_lightning", nil)
    end
end

function modifier_innate_elemental_trinity:RefreshActiveElements()
    local mods = {
        "modifier_innate_elemental_trinity_fire",
        "modifier_innate_elemental_trinity_ice",
        "modifier_innate_elemental_trinity_lightning"
    }
    for _, mod_name in ipairs(mods) do
        local mod = self.caster:FindModifierByName(mod_name)
        if mod and mod.OnRefresh then
            mod:OnRefresh()
        end
    end
end

function modifier_innate_elemental_trinity:SwitchToNextElement()
    if self.ability and self.ability:HasInnateUpgrade("et_nature_power") then
        self:TriggerNaturePower()
    end

    self:RemoveSingleModifiers()

    self.current_element = (self.current_element % 3) + 1
    self:ApplyCurrentElement()
end

function modifier_innate_elemental_trinity:RemoveSingleModifiers()
    self.caster:RemoveModifierByName("modifier_innate_elemental_trinity_fire")
    self.caster:RemoveModifierByName("modifier_innate_elemental_trinity_ice")
    self.caster:RemoveModifierByName("modifier_innate_elemental_trinity_lightning")
    self.caster:RemoveModifierByName("modifier_innate_elemental_trinity_wind")
end

function modifier_innate_elemental_trinity:ApplyCurrentElement()
    local duration = self.cycle_time
    if self.current_element == 1 then
        self.caster:AddNewModifier(self.caster, self.ability, "modifier_innate_elemental_trinity_fire", { duration = duration })
        EmitSoundOn("Hero_Invoker.Exort.Cast", self.caster)
    elseif self.current_element == 2 then
        self.caster:AddNewModifier(self.caster, self.ability, "modifier_innate_elemental_trinity_ice", { duration = duration })
        EmitSoundOn("Hero_Invoker.Quas.Cast", self.caster)
    else
        self.caster:AddNewModifier(self.caster, self.ability, "modifier_innate_elemental_trinity_lightning", { duration = duration })
        EmitSoundOn("Hero_Invoker.Wex.Cast", self.caster)
    end
end

function modifier_innate_elemental_trinity:EnsureCurrentElementModifier()
    local mod_name = (self.current_element == 1 and "modifier_innate_elemental_trinity_fire") or
                     (self.current_element == 2 and "modifier_innate_elemental_trinity_ice") or
                     "modifier_innate_elemental_trinity_lightning"
    if not self.caster:HasModifier(mod_name) then
        local rem = math.max(0.1, self.cycle_time - self.elapsed)
        self.caster:AddNewModifier(self.caster, self.ability, mod_name, { duration = rem })
    end
end

function modifier_innate_elemental_trinity:TriggerNaturePower()
    local parent = self.caster
    if not parent or parent:IsNull() or not parent:IsAlive() then return end

    -- Strong Dispel
    parent:Purge(false, true, false, true, true)

    -- Heal 15% Max HP
    local heal_amount = parent:GetMaxHealth() * 0.15
    parent:Heal(heal_amount, self.ability)
    SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, parent, heal_amount, nil)

    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_chen/chen_hand_of_god.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:ReleaseParticleIndex(pfx)
    EmitSoundOn("Hero_Chen.HandOfGodHealHero", parent)
end

--------------------------------------------------------------------------------
-- Base Orb Visual Modifier
--------------------------------------------------------------------------------
---@class modifier_innate_elemental_trinity_orb:CDOTA_Modifier_Lua
modifier_innate_elemental_trinity_orb = class({})

function modifier_innate_elemental_trinity_orb:IsHidden() return false end
function modifier_innate_elemental_trinity_orb:IsDebuff() return false end
function modifier_innate_elemental_trinity_orb:IsPurgable() return false end
function modifier_innate_elemental_trinity_orb:RemoveOnDeath() return false end

function modifier_innate_elemental_trinity_orb:OnCreated(kv)
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.spin_radius = 125
    self.spin_period = 3.2
    self.offset = self.init_offset or 0

    if self.Init then self:Init() end
    self:OnRefresh()

    if IsServer() then
        if self.orb_fx_name then
            self.orb_fx = ParticleManager:CreateParticle(self.orb_fx_name, PATTACH_ABSORIGIN_FOLLOW, self.parent)
        end
        self:StartIntervalThink(0.04)
    end
end

function modifier_innate_elemental_trinity_orb:OnIntervalThink()
    if not IsServer() then return end
    if not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end

    self.offset = (self.offset + (0.04 / self.spin_period) * (2 * math.pi)) % (2 * math.pi)
    local origin = self.parent:GetAbsOrigin()
    local x = self.spin_radius * math.cos(self.offset)
    local y = self.spin_radius * math.sin(self.offset)
    local z = 120 + math.sin(GameRules:GetGameTime() * 4) * 20

    if self.orb_fx then
        ParticleManager:SetParticleControl(self.orb_fx, 1, origin + Vector(x, y, z))
    end
end

function modifier_innate_elemental_trinity_orb:OnDestroy()
    if IsServer() and self.orb_fx then
        ParticleManager:DestroyParticle(self.orb_fx, false)
        ParticleManager:ReleaseParticleIndex(self.orb_fx)
        self.orb_fx = nil
    end
end

--------------------------------------------------------------------------------
-- Sphere 1: Fire (Огонь)
--------------------------------------------------------------------------------
---@class modifier_innate_elemental_trinity_fire:modifier_innate_elemental_trinity_orb
modifier_innate_elemental_trinity_fire = class(modifier_innate_elemental_trinity_orb)

function modifier_innate_elemental_trinity_fire:GetTexture() return "invoker_exort" end

function modifier_innate_elemental_trinity_fire:Init()
    self.orb_fx_name = "particles/units/heroes/hero_invoker/invoker_exort_orb.vpcf"
    self.init_offset = 0
end

function modifier_innate_elemental_trinity_fire:OnRefresh()
    local has_power = false
    if self.ability and self.ability.HasInnateUpgrade and self.ability:HasInnateUpgrade("et_elemental_power") then
        has_power = true
    end

    self.damage_bonus = has_power and 48 or 30
    self.splash_pct = has_power and 0.80 or 0.50
    self.splash_radius = 300

    if IsServer() then
        self:SetStackCount(self.damage_bonus)
    end
end

function modifier_innate_elemental_trinity_fire:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_innate_elemental_trinity_fire:GetModifierBaseDamageOutgoing_Percentage()
    return self:GetStackCount()
end

function modifier_innate_elemental_trinity_fire:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker ~= self.parent then return end
    if self.parent:IsIllusion() then return end

    local target = keys.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:IsBuilding() or target:IsOther() then return end
    if target:GetTeamNumber() == self.parent:GetTeamNumber() then return end

    local splash_pct = self.splash_pct or 0.50
    local splash_radius = self.splash_radius or 300
    local raw_dmg = keys.original_damage or keys.damage or 0
    local splash_dmg = raw_dmg * splash_pct
    if splash_dmg <= 0 then return end

    local target_origin = target:GetAbsOrigin()
    local enemies = FindUnitsInRadius(
        self.parent:GetTeamNumber(),
        target_origin,
        nil,
        splash_radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(enemies) do
        if enemy ~= target and enemy:IsAlive() and not enemy:IsBuilding() and not enemy:IsOther() then
            ApplyDamage({
                victim = enemy,
                attacker = self.parent,
                damage = splash_dmg,
                damage_type = DAMAGE_TYPE_PHYSICAL,
                damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
                ability = self.ability
            })
        end
    end

    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_jakiro/jakiro_liquid_fire_explosion.vpcf", PATTACH_ABSORIGIN, target)
    ParticleManager:SetParticleControl(pfx, 0, target_origin)
    ParticleManager:ReleaseParticleIndex(pfx)
    EmitSoundOn("Hero_DragonKnight.ElderDragonForm.Fire", target)
end

--------------------------------------------------------------------------------
-- Sphere 2: Ice / Cold (Холод)
--------------------------------------------------------------------------------
---@class modifier_innate_elemental_trinity_ice:modifier_innate_elemental_trinity_orb
modifier_innate_elemental_trinity_ice = class(modifier_innate_elemental_trinity_orb)

function modifier_innate_elemental_trinity_ice:GetTexture() return "invoker_quas" end

function modifier_innate_elemental_trinity_ice:Init()
    self.orb_fx_name = "particles/units/heroes/hero_invoker/invoker_quas_orb.vpcf"
    self.init_offset = (2 * math.pi) / 3
end

function modifier_innate_elemental_trinity_ice:OnRefresh()
    local has_power = false
    if self.ability and self.ability.HasInnateUpgrade and self.ability:HasInnateUpgrade("et_elemental_power") then
        has_power = true
    end

    self.lifesteal_pct = has_power and 0.40 or 0.25
    self.slow_pct = has_power and 64 or 40
    self.slow_duration = 3.0

    if IsServer() then
        self:SetStackCount(has_power and 40 or 25)
    end
end

function modifier_innate_elemental_trinity_ice:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_TOOLTIP,
    }
end

function modifier_innate_elemental_trinity_ice:OnTooltip()
    return self:GetStackCount()
end

function modifier_innate_elemental_trinity_ice:OnTakeDamage(keys)
    if not IsServer() then return end
    if keys.attacker ~= self.parent then return end
    if self.parent:IsIllusion() then return end

    local victim = keys.unit
    if not victim or victim:IsNull() or victim == self.parent then return end
    if victim:IsBuilding() or victim:IsOther() then return end
    if victim:GetTeamNumber() == self.parent:GetTeamNumber() then return end

    if bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL) ~= 0 or
       bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= 0 then
        return
    end

    if keys.damage <= 0 then return end

    local lifesteal_pct = self.lifesteal_pct or 0.25
    local heal = keys.damage * lifesteal_pct
    if heal > 0 then
        self.parent:Heal(heal, self.ability)
        local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
        ParticleManager:ReleaseParticleIndex(pfx)
    end
end

function modifier_innate_elemental_trinity_ice:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker ~= self.parent then return end
    if self.parent:IsIllusion() then return end

    local target = keys.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:IsBuilding() or target:IsOther() then return end
    if target:GetTeamNumber() == self.parent:GetTeamNumber() then return end

    local debuff = target:AddNewModifier(self.parent, self.ability, "modifier_innate_elemental_trinity_cold", { duration = self.slow_duration or 3.0 })
    if debuff then
        debuff:SetStackCount(self.slow_pct or 40)
    end
    EmitSoundOn("Hero_Invoker.IceWall.Slow", target)
end

--------------------------------------------------------------------------------
-- Sphere 3: Lightning / Wind (Молния)
--------------------------------------------------------------------------------
---@class modifier_innate_elemental_trinity_lightning:modifier_innate_elemental_trinity_orb
modifier_innate_elemental_trinity_lightning = class(modifier_innate_elemental_trinity_orb)

function modifier_innate_elemental_trinity_lightning:GetTexture() return "invoker_wex" end

function modifier_innate_elemental_trinity_lightning:Init()
    self.orb_fx_name = "particles/units/heroes/hero_invoker/invoker_wex_orb.vpcf"
    self.init_offset = (4 * math.pi) / 3
end

function modifier_innate_elemental_trinity_lightning:OnRefresh()
    local has_power = false
    if self.ability and self.ability.HasInnateUpgrade and self.ability:HasInnateUpgrade("et_elemental_power") then
        has_power = true
    end

    self.as_bonus = has_power and 80 or 50
    self.chain_damage = has_power and 240 or 150
    self.chain_bounces = has_power and 6 or 4
    self.chain_radius = 500

    if IsServer() then
        self:SetStackCount(self.as_bonus)
    end
end

function modifier_innate_elemental_trinity_lightning:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_innate_elemental_trinity_lightning:GetModifierAttackSpeedBonus_Constant()
    return self:GetStackCount()
end

function modifier_innate_elemental_trinity_lightning:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker ~= self.parent then return end
    if self.parent:IsIllusion() then return end
    if self.is_proccing then return end

    local target = keys.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:IsBuilding() or target:IsOther() then return end
    if target:GetTeamNumber() == self.parent:GetTeamNumber() then return end

    self.is_proccing = true

    local max_bounces = self.chain_bounces or 4
    local chain_damage = self.chain_damage or 150
    local bounce_radius = self.chain_radius or 500
    local hit_targets = {}
    local current_target = target

    EmitSoundOn("Item.Maelstrom.Chain_Lightning", current_target)

    for i = 1, max_bounces do
        if not current_target or current_target:IsNull() or not current_target:IsAlive() then break end
        hit_targets[current_target] = true

        local current_origin = current_target:GetAbsOrigin()

        ApplyDamage({
            victim = current_target,
            attacker = self.parent,
            damage = chain_damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self.ability
        })

        local next_target = nil
        local candidates = FindUnitsInRadius(
            self.parent:GetTeamNumber(),
            current_origin,
            nil,
            bounce_radius,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS,
            FIND_CLOSEST,
            false
        )

        for _, cand in pairs(candidates) do
            if not hit_targets[cand] and cand:IsAlive() and not cand:IsBuilding() and not cand:IsOther() then
                next_target = cand
                break
            end
        end

        if next_target then
            local pfx = ParticleManager:CreateParticle("particles/items_fx/chain_lightning.vpcf", PATTACH_POINT_FOLLOW, current_target)
            ParticleManager:SetParticleControlEnt(pfx, 0, current_target, PATTACH_POINT_FOLLOW, "attach_hitloc", current_origin, true)
            ParticleManager:SetParticleControlEnt(pfx, 1, next_target, PATTACH_POINT_FOLLOW, "attach_hitloc", next_target:GetAbsOrigin(), true)
            ParticleManager:ReleaseParticleIndex(pfx)
            current_target = next_target
        else
            break
        end
    end

    self.is_proccing = false
end

-- Backward compatibility alias
modifier_innate_elemental_trinity_wind = class(modifier_innate_elemental_trinity_lightning)

--------------------------------------------------------------------------------
-- Debuff: Cold / Ice Slow
--------------------------------------------------------------------------------
---@class modifier_innate_elemental_trinity_cold:CDOTA_Modifier_Lua
modifier_innate_elemental_trinity_cold = class({})

function modifier_innate_elemental_trinity_cold:GetTexture() return "invoker_quas" end
function modifier_innate_elemental_trinity_cold:IsPurgable() return true end
function modifier_innate_elemental_trinity_cold:IsDebuff() return true end

function modifier_innate_elemental_trinity_cold:GetEffectName()
    return "particles/generic_gameplay/generic_slow.vpcf"
end

function modifier_innate_elemental_trinity_cold:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_innate_elemental_trinity_cold:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

function modifier_innate_elemental_trinity_cold:GetModifierMoveSpeedBonus_Percentage()
    return -math.abs(self:GetStackCount())
end

function modifier_innate_elemental_trinity_cold:GetModifierAttackSpeedBonus_Constant()
    return -math.abs(self:GetStackCount())
end
