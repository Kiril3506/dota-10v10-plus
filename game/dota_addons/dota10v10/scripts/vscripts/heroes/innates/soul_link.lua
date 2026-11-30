pcall(require, "heroes/innates/innates_support")

innate_soul_link = class({})

function innate_soul_link:HasInnateUpgrade(upgrade_name)
    return (self._innate_upgrades and self._innate_upgrades[upgrade_name] == true) or false
end

function innate_soul_link:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_soul_link:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

function innate_soul_link:GetIntrinsicModifierName()
    return "modifier_innate_soul_link"
end

LinkLuaModifier("modifier_innate_soul_link", "heroes/innates/soul_link", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_soul_link_buff", "heroes/innates/soul_link", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_soul_link_shared_stats", "heroes/innates/soul_link", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_soul_link_damage_reduction", "heroes/innates/soul_link", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_soul_link_heal_link", "heroes/innates/soul_link", LUA_MODIFIER_MOTION_NONE)

-- Network marker modifiers for upgrades
modifier_innate_soul_link_shared_stats = class({})
function modifier_innate_soul_link_shared_stats:IsHidden() return true end
function modifier_innate_soul_link_shared_stats:IsPurgable() return false end
function modifier_innate_soul_link_shared_stats:RemoveOnDeath() return false end

modifier_innate_soul_link_damage_reduction = class({})
function modifier_innate_soul_link_damage_reduction:IsHidden() return true end
function modifier_innate_soul_link_damage_reduction:IsPurgable() return false end
function modifier_innate_soul_link_damage_reduction:RemoveOnDeath() return false end

modifier_innate_soul_link_heal_link = class({})
function modifier_innate_soul_link_heal_link:IsHidden() return true end
function modifier_innate_soul_link_heal_link:IsPurgable() return false end
function modifier_innate_soul_link_heal_link:RemoveOnDeath() return false end

--------------------------------------------------------------------------------
-- Main Hero Aura Modifier
--------------------------------------------------------------------------------
modifier_innate_soul_link = class({})

modifier_innate_soul_link.summon_target_exceptions = {
    aghsfort_mars_bulwark_soldier = true,
    npc_dota_broodmother_web = true,
    npc_dota_techies_minefield_sign = true,
    npc_dota_techies_remote_mine = true,
    npc_dota_centaur_cart = true,
    npc_dota_treant_eyes = true,
    npc_dota_unit_tidehunter_anchor = true,
    npc_dota_grimstroke_ink_creature = true,
    npc_dota_dark_willow_creature = true,
    npc_dota_ignis_fatuus = true,
    npc_dota_stormspirit_remnant = true,
    npc_dota_ember_spirit_remnant = true,
    npc_dota_earth_spirit_stone = true,
    npc_dota_aether_remnant = true,
    npc_dota_gyrocopter_homing_missile = true,
    npc_dota_phantomassassin_gravestone = true,
    npc_dota_templar_assassin_psionic_trap = true,
    npc_dota_rattletrap_cog = true,
    npc_dota_juggernaut_healing_ward = true,
    npc_dota_sentry_wards = true,
    npc_dota_observer_wards = true,
}

function modifier_innate_soul_link:IsHidden() return true end
function modifier_innate_soul_link:IsDebuff() return false end
function modifier_innate_soul_link:IsPurgable() return false end
function modifier_innate_soul_link:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_soul_link:IsAura() return true end
function modifier_innate_soul_link:GetAuraRadius() return 900 end
function modifier_innate_soul_link:GetModifierAura() return "modifier_innate_soul_link_buff" end
function modifier_innate_soul_link:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_innate_soul_link:GetAuraSearchType() return DOTA_UNIT_TARGET_BASIC end
function modifier_innate_soul_link:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end

function modifier_innate_soul_link:GetAuraEntityReject(unit)
    if not unit or unit:IsNull() then return true end
    if unit == self.parent then return true end
    if unit:IsHero() then return true end
    if unit:IsBuilding() or unit:IsCourier() then return true end
    if self.summon_target_exceptions[unit:GetUnitName()] then return true end

    -- Проверяем, что существо принадлежит герою (призыв)
    local is_owned = false
    if unit.GetPlayerOwnerID and unit:GetPlayerOwnerID() == self.parent:GetPlayerOwnerID() then
        is_owned = true
    elseif unit.GetOwner and unit:GetOwner() == self.parent then
        is_owned = true
    elseif unit.GetSummoner and unit:GetSummoner() == self.parent then
        is_owned = true
    end
    if not is_owned then return true end

    return false
end

function modifier_innate_soul_link:HasUpgrade(upgrade_name)
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return false end

    if caster:HasModifier("modifier_innate_soul_link_" .. upgrade_name) then
        return true
    end

    local ability = self:GetAbility()
    if ability and not ability:IsNull() and ability.HasInnateUpgrade and ability:HasInnateUpgrade(upgrade_name) then
        return true
    end

    local playerID = caster:GetPlayerOwnerID()
    if playerID and playerID >= 0 then
        local pTable = CustomNetTables:GetTableValue("blessings", "player_" .. playerID)
        if pTable and pTable.upgrade_id == upgrade_name then
            return true
        end
    end

    return false
end

function modifier_innate_soul_link:OnCreated()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.linked_units = {}
    self:OnRefresh()
end

function modifier_innate_soul_link:OnRefresh()
    self.ability = self:GetAbility()
    self.parent = self:GetParent()

    if IsServer() and self.parent and not self.parent:IsNull() then
        local up1 = self:HasUpgrade("soul_link_shared_stats")
        local up2 = self:HasUpgrade("soul_link_damage_reduction")
        local up3 = self:HasUpgrade("soul_link_heal_link")

        if up1 and not self.parent:HasModifier("modifier_innate_soul_link_shared_stats") then
            self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_soul_link_shared_stats", {})
        elseif not up1 and self.parent:HasModifier("modifier_innate_soul_link_shared_stats") then
            self.parent:RemoveModifierByName("modifier_innate_soul_link_shared_stats")
        end

        if up2 and not self.parent:HasModifier("modifier_innate_soul_link_damage_reduction") then
            self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_soul_link_damage_reduction", {})
        elseif not up2 and self.parent:HasModifier("modifier_innate_soul_link_damage_reduction") then
            self.parent:RemoveModifierByName("modifier_innate_soul_link_damage_reduction")
        end

        if up3 and not self.parent:HasModifier("modifier_innate_soul_link_heal_link") then
            self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_soul_link_heal_link", {})
        elseif not up3 and self.parent:HasModifier("modifier_innate_soul_link_heal_link") then
            self.parent:RemoveModifierByName("modifier_innate_soul_link_heal_link")
        end
    end
end

function modifier_innate_soul_link:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTAL_CONSTANT_BLOCK,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_HEALTH_GAINED,
    }
end

function modifier_innate_soul_link:GetBestLinkedTarget()
    if not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return nil end

    local best_target = nil
    local best_hp = -1

    local hero_pos = self.parent:GetAbsOrigin()

    -- 1. Сначала ищем среди призванных существ и союзников в registered list
    for unit in pairs(self.linked_units or {}) do
        if unit and not unit:IsNull() and unit:IsAlive() and unit ~= self.parent then
            local dist = (unit:GetAbsOrigin() - hero_pos):Length2D()
            if dist <= 900 then
                local hp = unit:GetHealth()
                if hp > best_hp then
                    best_hp = hp
                    best_target = unit
                end
            end
        end
    end

    -- Ищем только среди призванных существ в self.linked_units

    return best_target
end

-- Перенаправление 25% входящего урона в связанное существо / союзника
function modifier_innate_soul_link:GetModifierTotal_ConstantBlock(event)
    if not IsServer() then return end
    if not event.damage or event.damage <= 0 then return end
    if bit.band(event.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) ~= 0 then return end
    if bit.band(event.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= 0 then return end
    if self._is_redirecting_damage then return end

    local target = self:GetBestLinkedTarget()
    if not target then return end

    -- Базово перенаправляет 25% урона
    local blocked_damage = event.damage * 0.25

    local damage_to_unit = blocked_damage
    if self:HasUpgrade("soul_link_damage_reduction") then
        -- Улучшение: урон снижается на 50% перед передачей связанному существу
        damage_to_unit = blocked_damage * 0.50
    end

    self._is_redirecting_damage = true
    ApplyDamage({
        victim = target,
        attacker = event.attacker or self.parent,
        damage = damage_to_unit,
        damage_type = DAMAGE_TYPE_PURE,
        damage_flags = DOTA_DAMAGE_FLAG_HPLOSS + DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
        ability = self.ability,
    })
    self._is_redirecting_damage = false

    -- Визуальный эффект связи и урона
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_warlock/warlock_fatal_bonds_hit.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControl(pfx, 1, self.parent:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(pfx)

    return blocked_damage
end

-- Передача 25% вампиризма (герой лечит существ, существа лечат героя)
function modifier_innate_soul_link:OnTakeDamage(keys)
    if not IsServer() then return end
    if not keys.unit or keys.unit:IsNull() or not keys.attacker or keys.attacker:IsNull() then return end
    if keys.unit:GetTeam() == keys.attacker:GetTeam() or keys.unit:IsBuilding() then return end
    if not keys.damage or keys.damage <= 0 then return end
    if bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= 0 then return end
    if bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) ~= 0 then return end

    local lifesteal_pct = 0.25
    local heal_amount = keys.damage * lifesteal_pct
    if heal_amount <= 0 then return end

    local hero_pos = self.parent:GetAbsOrigin()

    -- 1. Герой нанёс урон -> лечит связанных существ / союзников в радиусе 900
    if keys.attacker == self.parent then
        for unit in pairs(self.linked_units or {}) do
            if unit and not unit:IsNull() and unit:IsAlive() and unit ~= self.parent then
                local dist = (unit:GetAbsOrigin() - hero_pos):Length2D()
                if dist <= 900 then
                    unit:Heal(heal_amount, self.ability)
                    SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, unit, heal_amount, nil)
                end
            end
        end

    -- 2. Призванное существо / связанный союзник нанёс урон -> лечит владельца (героя)!
    elseif (self.linked_units and self.linked_units[keys.attacker]) or (keys.attacker.GetOwner and keys.attacker:GetOwner() == self.parent) or (keys.attacker.GetSummoner and keys.attacker:GetSummoner() == self.parent) then
        if self.parent:IsAlive() then
            local dist = (keys.attacker:GetAbsOrigin() - hero_pos):Length2D()
            if dist <= 900 then
                self.parent:Heal(heal_amount, self.ability)
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, self.parent, heal_amount, nil)
                local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
                ParticleManager:ReleaseParticleIndex(pfx)
            end
        end
    end
end

-- Дублирование лечения на 100% (Целительный резонанс: soul_link_heal_link)
function modifier_innate_soul_link:OnHealthGained(params)
    if not IsServer() then return end
    if self._is_duplicating_heal then return end
    if not self:HasUpgrade("soul_link_heal_link") then return end
    if not params or not params.unit or params.unit:IsNull() or not params.gain or params.gain <= 0 then return end

    local hero_pos = self.parent:GetAbsOrigin()
    local gain = params.gain

    self._is_duplicating_heal = true

    -- Герой получил лечение -> передаём 100% связанным существам
    if params.unit == self.parent then
        for unit in pairs(self.linked_units or {}) do
            if unit and not unit:IsNull() and unit:IsAlive() and unit ~= self.parent then
                local dist = (unit:GetAbsOrigin() - hero_pos):Length2D()
                if dist <= 900 then
                    unit:Heal(gain, self.ability)
                    SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, unit, gain, nil)
                end
            end
        end
    -- Связанное существо получило лечение -> передаём 100% герою
    elseif self.linked_units and self.linked_units[params.unit] then
        if self.parent:IsAlive() then
            local dist = (params.unit:GetAbsOrigin() - hero_pos):Length2D()
            if dist <= 900 then
                self.parent:Heal(gain, self.ability)
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, self.parent, gain, nil)
            end
        end
    end

    self._is_duplicating_heal = false
end

--------------------------------------------------------------------------------
-- Buff on Linked Targets (Summons and Allies within 900 range)
--------------------------------------------------------------------------------
modifier_innate_soul_link_buff = class({})

function modifier_innate_soul_link_buff:IsHidden() return false end
function modifier_innate_soul_link_buff:IsDebuff() return false end
function modifier_innate_soul_link_buff:IsPurgable() return false end
function modifier_innate_soul_link_buff:GetTexture() return "innates/innate_soul_link" end

function modifier_innate_soul_link_buff:OnCreated()
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()

    if IsServer() and self.caster and not self.caster:IsNull() then
        local main_mod = self.caster:FindModifierByName("modifier_innate_soul_link")
        if main_mod and main_mod.linked_units then
            main_mod.linked_units[self.parent] = true
        end
    end

    self:StartIntervalThink(0.5)
end

function modifier_innate_soul_link_buff:OnDestroy()
    if IsServer() and self.caster and not self.caster:IsNull() then
        local main_mod = self.caster:FindModifierByName("modifier_innate_soul_link")
        if main_mod and main_mod.linked_units then
            main_mod.linked_units[self.parent] = nil
        end
    end
end

function modifier_innate_soul_link_buff:OnIntervalThink()
    if not IsServer() then return end
    if not self.caster or self.caster:IsNull() or not self.parent or self.parent:IsNull() then return end

    -- Периодически обновляем отображаемый стек или проверяем живого кастера
    local pct = 0.15
    local main_mod = self.caster:FindModifierByName("modifier_innate_soul_link")
    if main_mod and main_mod:HasUpgrade("soul_link_shared_stats") then
        pct = 0.30
    end

    local total_bonus = 0
    if self.caster.GetStrength then
        total_bonus = math.floor((self.caster:GetStrength() + self.caster:GetAgility() + self.caster:GetIntellect(false)) * pct / 3)
    end
    self:SetStackCount(total_bonus)
end

function modifier_innate_soul_link_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS,
    }
end

function modifier_innate_soul_link_buff:GetSharedStatsPct()
    if not self.caster or self.caster:IsNull() then return 0.15 end
    local main_mod = self.caster:FindModifierByName("modifier_innate_soul_link")
    if main_mod and main_mod:HasUpgrade("soul_link_shared_stats") then
        return 0.30
    end
    return 0.15
end

-- Союзные герои получают атрибуты
function modifier_innate_soul_link_buff:GetModifierBonusStats_Strength()
    if not self.caster or self.caster:IsNull() or not self.caster.GetStrength then return 0 end
    return math.floor(self.caster:GetStrength() * self:GetSharedStatsPct())
end

function modifier_innate_soul_link_buff:GetModifierBonusStats_Agility()
    if not self.caster or self.caster:IsNull() or not self.caster.GetAgility then return 0 end
    return math.floor(self.caster:GetAgility() * self:GetSharedStatsPct())
end

function modifier_innate_soul_link_buff:GetModifierBonusStats_Intellect()
    if not self.caster or self.caster:IsNull() or not self.caster.GetIntellect then return 0 end
    return math.floor(self.caster:GetIntellect(false) * self:GetSharedStatsPct())
end

-- Призванные существа (крипы) не имеют атрибутов, поэтому получают прямой бонус к HP и урону от статов героя!
function modifier_innate_soul_link_buff:GetModifierPreAttack_BonusDamage()
    if not self.parent or self.parent:IsNull() or self.parent:IsHero() then return 0 end
    if not self.caster or self.caster:IsNull() or not self.caster.GetStrength then return 0 end
    local avg_stat = (self.caster:GetStrength() + self.caster:GetAgility() + self.caster:GetIntellect(false)) / 3
    return math.floor(avg_stat * self:GetSharedStatsPct())
end

function modifier_innate_soul_link_buff:GetModifierExtraHealthBonus()
    if not self.parent or self.parent:IsNull() or self.parent:IsHero() then return 0 end
    if not self.caster or self.caster:IsNull() or not self.caster.GetStrength then return 0 end
    return math.floor(self.caster:GetStrength() * 22 * self:GetSharedStatsPct())
end

function modifier_innate_soul_link_buff:GetEffectName()
    return "particles/units/heroes/hero_warlock/warlock_fatal_bonds_icon.vpcf"
end

function modifier_innate_soul_link_buff:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end
