pcall(require, "heroes/innates/innates_support")

innate_dexterous_team = innate_dexterous_team or class({})

LinkLuaModifier("modifier_innate_dexterous_team", "heroes/innates/innate_dexterous_team", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_dexterous_team_effect", "heroes/innates/innate_dexterous_team", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_dexterous_team_vengeance_stack", "heroes/innates/innate_dexterous_team", LUA_MODIFIER_MOTION_NONE)

-- Вспомогательные классы улучшений для менеджера благословений
LinkLuaModifier("modifier_innate_dexterous_team_dex_vengeance", "heroes/innates/innate_dexterous_team", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_dexterous_team_dex_backstab", "heroes/innates/innate_dexterous_team", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_dexterous_team_dex_ethereal_touch", "heroes/innates/innate_dexterous_team", LUA_MODIFIER_MOTION_NONE)

modifier_innate_dexterous_team_dex_vengeance = class({})
function modifier_innate_dexterous_team_dex_vengeance:IsHidden() return true end
function modifier_innate_dexterous_team_dex_vengeance:IsPurgable() return false end
function modifier_innate_dexterous_team_dex_vengeance:RemoveOnDeath() return false end

modifier_innate_dexterous_team_dex_backstab = class({})
function modifier_innate_dexterous_team_dex_backstab:IsHidden() return true end
function modifier_innate_dexterous_team_dex_backstab:IsPurgable() return false end
function modifier_innate_dexterous_team_dex_backstab:RemoveOnDeath() return false end

modifier_innate_dexterous_team_dex_ethereal_touch = class({})
function modifier_innate_dexterous_team_dex_ethereal_touch:IsHidden() return true end
function modifier_innate_dexterous_team_dex_ethereal_touch:IsPurgable() return false end
function modifier_innate_dexterous_team_dex_ethereal_touch:RemoveOnDeath() return false end

-- Временный бафф возмездия на герое: отображает таймер 15 сек и количество стаков (до 3)
modifier_innate_dexterous_team_vengeance_stack = class({})
function modifier_innate_dexterous_team_vengeance_stack:IsHidden() return false end
function modifier_innate_dexterous_team_vengeance_stack:IsDebuff() return false end
function modifier_innate_dexterous_team_vengeance_stack:IsPurgable() return false end
function modifier_innate_dexterous_team_vengeance_stack:GetTexture() return "innates/innate_dexterous_team" end

function innate_dexterous_team:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_dexterous_team:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_dexterous_team:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

function innate_dexterous_team:GetIntrinsicModifierName()
    return "modifier_innate_dexterous_team"
end

--------------------------------------------------------------------------------
-- Основной модификатор на герое
--------------------------------------------------------------------------------
modifier_innate_dexterous_team = class({})

function modifier_innate_dexterous_team:IsHidden() return false end
function modifier_innate_dexterous_team:IsPurgable() return false end
function modifier_innate_dexterous_team:RemoveOnDeath() return false end
function modifier_innate_dexterous_team:GetAttributes() return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_PERMANENT end
function modifier_innate_dexterous_team:GetTexture() return "innates/innate_dexterous_team" end

function modifier_innate_dexterous_team:IsAura() return not self.is_illusion end
function modifier_innate_dexterous_team:GetAuraRadius() return 99999 end
function modifier_innate_dexterous_team:GetAuraDuration() return 0.5 end
function modifier_innate_dexterous_team:GetModifierAura() return "modifier_innate_dexterous_team_effect" end
function modifier_innate_dexterous_team:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_innate_dexterous_team:GetAuraSearchType() return DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_OTHER end
function modifier_innate_dexterous_team:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS end

function modifier_innate_dexterous_team:GetAuraEntityReject(unit)
    if not unit or unit:IsNull() then return true end
    if unit == self.parent then return true end
    if unit:IsHero() or unit:IsIllusion() or unit:IsBuilding() then return true end

    -- Проверяем принадлежность владельцу способности
    local pID = self.player_id or (self.parent and self.parent:GetPlayerOwnerID())
    if pID and pID >= 0 and unit:GetPlayerOwnerID() == pID then return false end
    if unit.GetSummoner and unit:GetSummoner() == self.parent then return false end
    if unit.GetOwner and unit:GetOwner() == self.parent then return false end
    if unit.IsControllableByPlayer and unit:IsControllableByPlayer(pID) then return false end

    return true
end

function modifier_innate_dexterous_team:CheckState()
    return {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_innate_dexterous_team:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_EVASION_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_EVENT_ON_DEATH,
    }
end

function modifier_innate_dexterous_team:GetModifierIgnoreMovespeedLimit()
    return 1
end

function modifier_innate_dexterous_team:HasUpgrade(upgrade_name)
    if not upgrade_name then return false end
    local parent = self:GetParent()
    if parent and not parent:IsNull() then
        local pID = parent:GetPlayerOwnerID()
        if BlessingsManager and BlessingsManager.players and BlessingsManager.players[pID] then
            if BlessingsManager.players[pID].upgrade_id == upgrade_name then
                return true
            end
        end
        if parent:HasModifier("modifier_innate_dexterous_team_" .. upgrade_name) then
            return true
        end
        if parent:HasModifier("modifier_innate_" .. upgrade_name) then
            return true
        end
    end
    local ability = self:GetAbility()
    if ability and ability.HasInnateUpgrade and ability:HasInnateUpgrade(upgrade_name) then
        return true
    end
    if ability and ability._innate_upgrades and ability._innate_upgrades[upgrade_name] then
        return true
    end
    return false
end

function modifier_innate_dexterous_team:GetVengeanceBonus()
    if not self:HasUpgrade("dex_vengeance") then return 0 end
    if not self.parent or self.parent:IsNull() then return 0 end
    local buff = self.parent:FindModifierByName("modifier_innate_dexterous_team_vengeance_stack")
    if buff and not buff:IsNull() then
        return buff:GetStackCount() * (self.vengeance_bonus or 20)
    end
    return 0
end

function modifier_innate_dexterous_team:GetModifierEvasion_Constant()
    return (self.evasion or 20) + self:GetVengeanceBonus()
end

function modifier_innate_dexterous_team:GetModifierMoveSpeedBonus_Percentage()
    return (self.move_speed_pct or 20) + self:GetVengeanceBonus()
end

function modifier_innate_dexterous_team:GetModifierStatusResistanceStacking()
    return (self.status_resistance or 20) + self:GetVengeanceBonus()
end

-- Улучшение: Удар в спину (dex_backstab) - +50% урона при атаке со спины
function modifier_innate_dexterous_team:GetModifierTotalDamageOutgoing_Percentage(event)
    if not self:HasUpgrade("dex_backstab") then return 0 end
    if not event.target or event.target:IsNull() or not event.attacker or event.attacker ~= self.parent then return 0 end
    if event.damage_category ~= DOTA_DAMAGE_CATEGORY_ATTACK then return 0 end

    local target = event.target
    local facing_direction = target:GetAnglesAsVector().y
    local attack_vector = (self.parent:GetAbsOrigin() - target:GetAbsOrigin()):Normalized()
    local attack_direction = VectorToAngles(attack_vector).y
    local angle_diff = math.abs(AngleDiff(facing_direction, attack_direction))

    if angle_diff > (180 - (self.back_angle or 90)) then
        if IsServer() and not self._backstab_throttle then
            self._backstab_throttle = true
            local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_riki/riki_backstab.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
            ParticleManager:ReleaseParticleIndex(pfx)
            target:EmitSound("Hero_Riki.Backstab")
            if Timers and Timers.CreateTimer then
                Timers:CreateTimer(0.1, function() self._backstab_throttle = false end)
            else
                self._backstab_throttle = false
            end
        end
        return self.damage_bonus or 50
    end
    return 0
end

-- Улучшение: Возмездие отряда (dex_vengeance) - гибель каждого призывного существа дает +20% бонусов на 15 сек (до 3 зарядов)
function modifier_innate_dexterous_team:OnDeath(keys)
    if not IsServer() then return end
    if not self:HasUpgrade("dex_vengeance") then return end

    local dead_unit = keys.unit
    if not dead_unit or dead_unit:IsNull() or dead_unit == self.parent then return end
    if dead_unit:IsHero() or dead_unit:IsIllusion() or dead_unit:IsBuilding() then return end

    local is_my_summon = false
    if dead_unit:GetTeamNumber() == self.parent:GetTeamNumber() then
        if self.player_id and self.player_id >= 0 and dead_unit:GetPlayerOwnerID() == self.player_id then
            is_my_summon = true
        elseif dead_unit.GetSummoner and dead_unit:GetSummoner() == self.parent then
            is_my_summon = true
        elseif dead_unit.GetOwner and (dead_unit:GetOwner() == self.parent or dead_unit:GetOwner() == self.parent:GetOwner()) then
            is_my_summon = true
        elseif dead_unit.IsControllableByPlayer and dead_unit:IsControllableByPlayer(self.player_id) then
            is_my_summon = true
        end
    end
    if not is_my_summon then return end

    local max_stack = self.max_stack or 3
    local duration = self.vengeance_duration or 15.0

    local buff = self.parent:AddNewModifier(self.parent, self:GetAbility(), "modifier_innate_dexterous_team_vengeance_stack", {duration = duration})
    if buff then
        local cur = buff:GetStackCount()
        if cur < max_stack then
            buff:SetStackCount(cur + 1)
        end
        buff:SetDuration(duration, true)
    end
    self.parent:EmitSound("Hero_Sven.WarCry")
end

function modifier_innate_dexterous_team:OnCreated()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()

    if not IsValidEntity(self.parent) then return end
    self.player_id = self.parent:GetPlayerOwnerID()
    self.is_illusion = self.parent:IsIllusion()

    self:OnRefresh()
end

function modifier_innate_dexterous_team:OnRefresh()
    local ability = self:GetAbility()
    if ability then
        self.evasion = ability:GetSpecialValueFor("evasion")
        self.move_speed_pct = ability:GetSpecialValueFor("move_speed_pct")
        self.status_resistance = ability:GetSpecialValueFor("status_resistance")
        self.vengeance_bonus = ability:GetSpecialValueFor("vengeance_bonus")
        self.max_stack = ability:GetSpecialValueFor("max_stack")
        self.vengeance_duration = ability:GetSpecialValueFor("vengeance_duration")
        self.damage_bonus = ability:GetSpecialValueFor("damage_bonus")
        self.back_angle = ability:GetSpecialValueFor("back_angle")
    end
    self.evasion = self.evasion or 20
    self.move_speed_pct = self.move_speed_pct or 20
    self.status_resistance = self.status_resistance or 20
    self.vengeance_bonus = self.vengeance_bonus or 20
    self.max_stack = self.max_stack or 3
    self.vengeance_duration = self.vengeance_duration or 15
    self.damage_bonus = self.damage_bonus or 50
    self.back_angle = self.back_angle or 90
end

--------------------------------------------------------------------------------
-- Модификатор ауры на призванных существах
--------------------------------------------------------------------------------
modifier_innate_dexterous_team_effect = class({})

function modifier_innate_dexterous_team_effect:IsHidden() return false end
function modifier_innate_dexterous_team_effect:IsPurgable() return false end
function modifier_innate_dexterous_team_effect:GetTexture() return "innates/innate_dexterous_team" end

function modifier_innate_dexterous_team_effect:GetCasterHero()
    local caster = self:GetCaster()
    if caster and not caster:IsNull() and caster.IsHero and caster:IsHero() then
        return caster
    end
    local aura_owner = self:GetAuraOwner()
    if aura_owner and not aura_owner:IsNull() and aura_owner.IsHero and aura_owner:IsHero() then
        return aura_owner
    end
    local parent = self:GetParent()
    if parent and not parent:IsNull() and parent.GetPlayerOwnerID then
        local pID = parent:GetPlayerOwnerID()
        if PlayerResource and PlayerResource.GetSelectedHeroEntity then
            return PlayerResource:GetSelectedHeroEntity(pID)
        end
    end
    return nil
end

function modifier_innate_dexterous_team_effect:GetMainModifier()
    if not IsServer() then return nil end
    local hero = self:GetCasterHero()
    if hero and not hero:IsNull() and hero.FindModifierByName then
        return hero:FindModifierByName("modifier_innate_dexterous_team")
    end
    return nil
end

function modifier_innate_dexterous_team_effect:HasUpgrade(upgrade_name)
    if not IsServer() then
        local stacks = self:GetStackCount()
        if upgrade_name == "dex_backstab" then
            return (stacks % 2 == 1)
        elseif upgrade_name == "dex_ethereal_touch" then
            return (stacks >= 2)
        end
        return false
    end

    local main = self:GetMainModifier()
    if main and main.HasUpgrade then
        return main:HasUpgrade(upgrade_name)
    end
    local hero = self:GetCasterHero()
    if hero and not hero:IsNull() then
        local pID = (hero.GetPlayerOwnerID and hero:GetPlayerOwnerID()) or -1
        if BlessingsManager and BlessingsManager.players and BlessingsManager.players[pID] then
            if BlessingsManager.players[pID].upgrade_id == upgrade_name then
                return true
            end
        end
        if hero.FindAbilityByName then
            local ability = hero:FindAbilityByName("innate_dexterous_team")
            if ability then
                if ability.HasInnateUpgrade and ability:HasInnateUpgrade(upgrade_name) then
                    return true
                end
                if ability._innate_upgrades and ability._innate_upgrades[upgrade_name] then
                    return true
                end
            end
        end
        if hero.HasModifier and hero:HasModifier("modifier_innate_dexterous_team_" .. upgrade_name) then
            return true
        end
    end
    return false
end

function modifier_innate_dexterous_team_effect:GetVengeanceBonus()
    if not IsServer() then return 0 end
    local hero = self:GetCasterHero()
    if hero and not hero:IsNull() and hero.FindModifierByName then
        local buff = hero:FindModifierByName("modifier_innate_dexterous_team_vengeance_stack")
        if buff and not buff:IsNull() then
            return buff:GetStackCount() * 20
        end
    end
    return 0
end

function modifier_innate_dexterous_team_effect:CheckState()
    return {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_innate_dexterous_team_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_EVASION_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_STATUS_RESISTANCE,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_innate_dexterous_team_effect:GetModifierIgnoreMovespeedLimit()
    return 1
end

function modifier_innate_dexterous_team_effect:GetModifierEvasion_Constant()
    return 20 + self:GetVengeanceBonus()
end

function modifier_innate_dexterous_team_effect:GetModifierMoveSpeedBonus_Percentage()
    return 20 + self:GetVengeanceBonus()
end

function modifier_innate_dexterous_team_effect:GetModifierStatusResistance()
    return 20 + self:GetVengeanceBonus()
end

function modifier_innate_dexterous_team_effect:GetModifierStatusResistanceStacking()
    return 20 + self:GetVengeanceBonus()
end

-- Улучшение: Удар в спину (dex_backstab) - свита также наносит +50% урона в спину
function modifier_innate_dexterous_team_effect:GetModifierTotalDamageOutgoing_Percentage(event)
    if not self:HasUpgrade("dex_backstab") then return 0 end
    if not event.target or event.target:IsNull() or not event.attacker or event.attacker ~= self:GetParent() then return 0 end
    if event.damage_category ~= DOTA_DAMAGE_CATEGORY_ATTACK then return 0 end

    local target = event.target
    local facing_direction = target:GetAnglesAsVector().y
    local attack_vector = (self:GetParent():GetAbsOrigin() - target:GetAbsOrigin()):Normalized()
    local attack_direction = VectorToAngles(attack_vector).y
    local angle_diff = math.abs(AngleDiff(facing_direction, attack_direction))

    if angle_diff > 90 then
        if IsServer() and not self._backstab_throttle then
            self._backstab_throttle = true
            local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_riki/riki_backstab.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
            ParticleManager:ReleaseParticleIndex(pfx)
            target:EmitSound("Hero_Riki.Backstab")
            if Timers and Timers.CreateTimer then
                Timers:CreateTimer(0.1, function() self._backstab_throttle = false end)
            else
                self._backstab_throttle = false
            end
        end
        return 50
    end
    return 0
end

-- Улучшение: Эфирное касание (dex_ethereal_touch) - атаки призванных существ наносят 35% от их урона в виде чистого урона
function modifier_innate_dexterous_team_effect:OnAttackLanded(keys)
    if not IsServer() then return end
    if not self:HasUpgrade("dex_ethereal_touch") then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    if not keys.target or keys.target:IsNull() or not keys.target:IsAlive() then return end
    if keys.target:IsBuilding() or keys.target:IsMagicImmune() then return end

    local dmg_val = keys.damage
    if not dmg_val or dmg_val <= 0 then
        dmg_val = parent:GetAverageTrueAttackDamage(keys.target)
    end
    local pure_dmg = dmg_val * 0.35
    if pure_dmg <= 0 then return end

    local hero = self:GetCasterHero()
    local ability = (hero and hero:FindAbilityByName("innate_dexterous_team")) or self:GetAbility()

    ApplyDamage({
        victim = keys.target,
        attacker = parent,
        damage = pure_dmg,
        damage_type = DAMAGE_TYPE_PURE,
        damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
        ability = ability,
    })

    SendOverheadEventMessage(nil, OVERHEAD_ALERT_DAMAGE, keys.target, pure_dmg, nil)

    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_pugna/pugna_ward_attack_light.vpcf", PATTACH_ABSORIGIN_FOLLOW, keys.target)
    ParticleManager:ReleaseParticleIndex(pfx)
    keys.target:EmitSound("Hero_Pugna.Attack")
end

function modifier_innate_dexterous_team_effect:OnCreated()
    self.parent = self:GetParent()
    if self.parent and not self.parent:IsNull() and self.parent.CalculateStatBonus then
        self.parent:CalculateStatBonus(true)
    end
    self:OnRefresh()
end

function modifier_innate_dexterous_team_effect:OnRefresh()
    self.parent = self:GetParent()
    if self.parent and not self.parent:IsNull() and self.parent.CalculateStatBonus then
        self.parent:CalculateStatBonus(true)
    end
end
