pcall(require, "heroes/innates/innates_support")

innate_sovereign = innate_sovereign or class({})

function innate_sovereign:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_sovereign:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_sovereign:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_sovereign", "heroes/innates/innate_sovereign", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_sovereign_effect", "heroes/innates/innate_sovereign", LUA_MODIFIER_MOTION_NONE)

-- Вспомогательные классы улучшений
LinkLuaModifier("modifier_innate_sovereign_sov_increased_radius", "heroes/innates/innate_sovereign", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_sovereign_sov_only_inside", "heroes/innates/innate_sovereign", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_sovereign_sovereign_power_shift", "heroes/innates/innate_sovereign", LUA_MODIFIER_MOTION_NONE)

modifier_innate_sovereign_sov_increased_radius = class({})
function modifier_innate_sovereign_sov_increased_radius:IsHidden() return true end
function modifier_innate_sovereign_sov_increased_radius:IsPurgable() return false end
function modifier_innate_sovereign_sov_increased_radius:RemoveOnDeath() return false end

modifier_innate_sovereign_sov_only_inside = class({})
function modifier_innate_sovereign_sov_only_inside:IsHidden() return true end
function modifier_innate_sovereign_sov_only_inside:IsPurgable() return false end
function modifier_innate_sovereign_sov_only_inside:RemoveOnDeath() return false end

modifier_innate_sovereign_sovereign_power_shift = class({})
function modifier_innate_sovereign_sovereign_power_shift:IsHidden() return true end
function modifier_innate_sovereign_sovereign_power_shift:IsPurgable() return false end
function modifier_innate_sovereign_sovereign_power_shift:RemoveOnDeath() return false end

function innate_sovereign:GetIntrinsicModifierName()
    return "modifier_innate_sovereign"
end

function innate_sovereign:GetCastRange(location, target)
    if self:HasInnateUpgrade("sov_increased_radius") then
        return 1400
    end
    return 900
end

--------------------------------------------------------------------------------
-- Основной модификатор ауры на герое (Повелитель)
--------------------------------------------------------------------------------
modifier_innate_sovereign = class({})

function modifier_innate_sovereign:IsHidden() return false end
function modifier_innate_sovereign:IsPurgable() return false end
function modifier_innate_sovereign:RemoveOnDeath() return false end
function modifier_innate_sovereign:GetAttributes() return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_PERMANENT end
function modifier_innate_sovereign:GetTexture() return "innates/innate_sovereign" end

function modifier_innate_sovereign:IsAura() return not self.is_illusion end

function modifier_innate_sovereign:GetAuraRadius()
    if self:HasUpgrade("sov_increased_radius") then
        return 1400
    end
    return 900
end

function modifier_innate_sovereign:GetAuraDuration() return 0.5 end
function modifier_innate_sovereign:GetModifierAura() return "modifier_innate_sovereign_effect" end
function modifier_innate_sovereign:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_innate_sovereign:GetAuraSearchType() return DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_OTHER end
function modifier_innate_sovereign:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end

function modifier_innate_sovereign:GetAuraEntityReject(unit)
    if not unit or unit:IsNull() then return true end
    if unit == self.parent then return true end
    if unit:IsHero() or unit:IsIllusion() or unit:IsBuilding() then return true end

    -- Проверяем принадлежность владельцу способности
    if unit:GetPlayerOwnerID() == self.player_id then return false end
    if unit.GetSummoner and unit:GetSummoner() == self.parent then return false end
    if unit.GetOwner and unit:GetOwner() == self.parent then return false end
    if unit.IsControllableByPlayer and unit:IsControllableByPlayer(self.player_id) then return false end

    return true
end

function modifier_innate_sovereign:HasUpgrade(upgrade_name)
    if not upgrade_name then return false end
    local parent = self:GetParent()
    if parent and not parent:IsNull() then
        local pID = parent:GetPlayerOwnerID()
        if BlessingsManager and BlessingsManager.players and BlessingsManager.players[pID] then
            if BlessingsManager.players[pID].upgrade_id == upgrade_name then
                return true
            end
        end
        if parent:HasModifier("modifier_innate_sovereign_" .. upgrade_name) then
            return true
        end
        if parent:HasModifier("modifier_innate_" .. upgrade_name) then
            return true
        end
    end
    local ability = self:GetAbility()
    if ability then
        if ability.HasInnateUpgrade and ability:HasInnateUpgrade(upgrade_name) then
            return true
        end
        if ability._innate_upgrades and ability._innate_upgrades[upgrade_name] then
            return true
        end
    end
    return false
end

function modifier_innate_sovereign:OnCreated()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.player_id = self.parent:GetPlayerOwnerID()
    self.is_illusion = self.parent:IsIllusion()

    self:UpdateParticle()
    self:StartIntervalThink(0.5)
end

function modifier_innate_sovereign:OnRefresh()
    self:UpdateParticle()
end

function modifier_innate_sovereign:OnIntervalThink()
    if not IsServer() then return end
    self:UpdateParticle()
end

function modifier_innate_sovereign:UpdateParticle()
    if not IsServer() or not self.parent or self.parent:IsNull() then return end

    local current_radius = self:GetAuraRadius()
    if self.current_particle_radius == current_radius and self.ring_particle then
        return
    end

    self.current_particle_radius = current_radius

    if self.ring_particle then
        ParticleManager:DestroyParticle(self.ring_particle, true)
        ParticleManager:ReleaseParticleIndex(self.ring_particle)
        self.ring_particle = nil
    end

    local player = PlayerResource:GetPlayer(self.player_id)
    if player then
        self.ring_particle = ParticleManager:CreateParticleForPlayer("particles/custom/innates/sovereign_radius_indicator.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent, player)
        ParticleManager:SetParticleControl(self.ring_particle, 0, self.parent:GetAbsOrigin())
        ParticleManager:SetParticleControl(self.ring_particle, 1, Vector(current_radius * 1.25, 0, 0))
    end
end

function modifier_innate_sovereign:OnDestroy()
    if IsServer() and self.ring_particle then
        ParticleManager:DestroyParticle(self.ring_particle, true)
        ParticleManager:ReleaseParticleIndex(self.ring_particle)
        self.ring_particle = nil
    end
end

--------------------------------------------------------------------------------
-- Модификатор ауры на призванных существах
--------------------------------------------------------------------------------
modifier_innate_sovereign_effect = class({})

function modifier_innate_sovereign_effect:IsHidden() return false end
function modifier_innate_sovereign_effect:IsDebuff() return false end
function modifier_innate_sovereign_effect:IsPurgable() return false end
function modifier_innate_sovereign_effect:GetTexture() return "innates/innate_sovereign" end

function modifier_innate_sovereign_effect:GetCasterHero()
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

function modifier_innate_sovereign_effect:GetMainModifier()
    if not IsServer() then return nil end
    local hero = self:GetCasterHero()
    if hero and not hero:IsNull() and hero.FindModifierByName then
        return hero:FindModifierByName("modifier_innate_sovereign")
    end
    return nil
end

function modifier_innate_sovereign_effect:HasUpgrade(upgrade_name)
    if not IsServer() then
        local stacks = self:GetStackCount()
        if upgrade_name == "sov_only_inside" then
            return (stacks % 2 == 1)
        elseif upgrade_name == "sovereign_power_shift" then
            return (stacks >= 2)
        end
        return false
    end

    local main = self:GetMainModifier()
    if main and main.HasUpgrade and main:HasUpgrade(upgrade_name) then
        return true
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
            local ability = hero:FindAbilityByName("innate_sovereign")
            if ability then
                if ability.HasInnateUpgrade and ability:HasInnateUpgrade(upgrade_name) then
                    return true
                end
                if ability._innate_upgrades and ability._innate_upgrades[upgrade_name] then
                    return true
                end
            end
        end
        if hero.HasModifier and hero:HasModifier("modifier_innate_sovereign_" .. upgrade_name) then
            return true
        end
    end
    return false
end

function modifier_innate_sovereign_effect:OnCreated()
    self.parent = self:GetParent()
    if IsServer() then
        self:OnRefresh()
        self:StartIntervalThink(1.0)
    end
end

function modifier_innate_sovereign_effect:OnRefresh()
    self.parent = self:GetParent()
    if IsServer() then
        local stacks = 0
        if self:HasUpgrade("sov_only_inside") then
            stacks = stacks + 1
        end
        if self:HasUpgrade("sovereign_power_shift") then
            stacks = stacks + 2
        end
        self:SetStackCount(stacks)
    end
end

function modifier_innate_sovereign_effect:OnIntervalThink()
    if not IsServer() then return end
    self:OnRefresh()
end

function modifier_innate_sovereign_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
    }
end

-- Базово: +35% урона. При улучшении «Царская милость (sov_only_inside)»: +60% урона.
function modifier_innate_sovereign_effect:GetModifierBaseDamageOutgoing_Percentage()
    if self:HasUpgrade("sov_only_inside") then
        return 60
    end
    return 35
end

-- Базово: +40 к скорости атаки
function modifier_innate_sovereign_effect:GetModifierAttackSpeedBonus_Constant()
    return 40
end

-- Улучшение: Передача мощи (sovereign_power_shift) - Герой передает 25% своего урона каждому призванному существу в радиусе ауры
function modifier_innate_sovereign_effect:GetModifierPreAttack_BonusDamage()
    if self:HasUpgrade("sovereign_power_shift") then
        local hero = self:GetCasterHero()
        if hero and not hero:IsNull() and hero:IsAlive() then
            local hero_dmg = hero:GetAverageTrueAttackDamage(nil)
            if hero_dmg and hero_dmg > 0 then
                return math.floor(hero_dmg * 0.25)
            end
        end
    end
    return 0
end
