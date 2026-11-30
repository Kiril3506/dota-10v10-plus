pcall(require, "heroes/innates/innates_support")

innate_bulky_band = class({})

function innate_bulky_band:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_bulky_band:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_bulky_band:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_bulky_band", "heroes/innates/innate_bulky_band", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_bulky_band_effect", "heroes/innates/innate_bulky_band", LUA_MODIFIER_MOTION_NONE)

-- Вспомогательные классы улучшений
LinkLuaModifier("modifier_innate_bulky_band_bb_increased_effect", "heroes/innates/innate_bulky_band", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_bulky_band_bb_alive_bonus", "heroes/innates/innate_bulky_band", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_bulky_band_bb_health_into_damage", "heroes/innates/innate_bulky_band", LUA_MODIFIER_MOTION_NONE)

modifier_innate_bulky_band_bb_increased_effect = class({})
function modifier_innate_bulky_band_bb_increased_effect:IsHidden() return true end
function modifier_innate_bulky_band_bb_increased_effect:IsPurgable() return false end
function modifier_innate_bulky_band_bb_increased_effect:RemoveOnDeath() return false end

modifier_innate_bulky_band_bb_alive_bonus = class({})
function modifier_innate_bulky_band_bb_alive_bonus:IsHidden() return true end
function modifier_innate_bulky_band_bb_alive_bonus:IsPurgable() return false end
function modifier_innate_bulky_band_bb_alive_bonus:RemoveOnDeath() return false end

modifier_innate_bulky_band_bb_health_into_damage = class({})
function modifier_innate_bulky_band_bb_health_into_damage:IsHidden() return true end
function modifier_innate_bulky_band_bb_health_into_damage:IsPurgable() return false end
function modifier_innate_bulky_band_bb_health_into_damage:RemoveOnDeath() return false end

function innate_bulky_band:GetIntrinsicModifierName()
    return "modifier_innate_bulky_band"
end

--------------------------------------------------------------------------------
-- Основной модификатор ауры на герое
--------------------------------------------------------------------------------
modifier_innate_bulky_band = class({})

function modifier_innate_bulky_band:IsHidden() return false end
function modifier_innate_bulky_band:IsPurgable() return false end
function modifier_innate_bulky_band:RemoveOnDeath() return false end
function modifier_innate_bulky_band:GetAttributes() return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_PERMANENT end
function modifier_innate_bulky_band:GetTexture() return "innates/innate_bulky_band" end

function modifier_innate_bulky_band:IsAura() return true end
function modifier_innate_bulky_band:GetAuraRadius() return -1 end
function modifier_innate_bulky_band:GetAuraDuration() return 0.5 end
function modifier_innate_bulky_band:GetModifierAura() return "modifier_innate_bulky_band_effect" end
function modifier_innate_bulky_band:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_innate_bulky_band:GetAuraSearchType() return DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_OTHER end
function modifier_innate_bulky_band:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end

function modifier_innate_bulky_band:GetAuraEntityReject(unit)
    if not unit or unit:IsNull() then return true end
    if unit == self:GetParent() then return true end
    if unit:IsHero() or unit:IsIllusion() or unit:IsBuilding() then return true end

    local parent = self:GetParent()
    local pID = parent:GetPlayerOwnerID()

    if unit:GetPlayerOwnerID() == pID then return false end
    if unit.GetSummoner and unit:GetSummoner() == parent then return false end
    if unit.GetOwner and unit:GetOwner() == parent then return false end
    if unit.IsControllableByPlayer and unit:IsControllableByPlayer(pID) then return false end

    return true
end

function modifier_innate_bulky_band:HasUpgrade(upgrade_name)
    if not upgrade_name then return false end
    local parent = self:GetParent()
    if parent and not parent:IsNull() then
        local pID = parent:GetPlayerOwnerID()
        if BlessingsManager and BlessingsManager.players and BlessingsManager.players[pID] then
            if BlessingsManager.players[pID].upgrade_id == upgrade_name then
                return true
            end
        end
        if parent.HasModifier and parent:HasModifier("modifier_innate_bulky_band_" .. upgrade_name) then
            return true
        end
        if parent.HasModifier and parent:HasModifier("modifier_innate_" .. upgrade_name) then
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

function modifier_innate_bulky_band:OnCreated()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.player_id = self.parent:GetPlayerOwnerID()

    self:SetStackCount(0)

    if IsServer() then
        self:StartIntervalThink(0.5)
        self:OnIntervalThink()
    end
end

function modifier_innate_bulky_band:OnRefresh()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    if IsServer() then
        self:OnIntervalThink()
    end
end

function modifier_innate_bulky_band:OnIntervalThink()
    if not IsServer() or not self.parent or self.parent:IsNull() then return end

    local pID = self.player_id or self.parent:GetPlayerOwnerID()
    local units = FindUnitsInRadius(
        self.parent:GetTeamNumber(),
        Vector(0,0,0),
        nil,
        FIND_UNITS_EVERYWHERE,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_OTHER,
        DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
        FIND_ANY_ORDER,
        false
    )

    local has_alive_summons = false
    for _, u in ipairs(units) do
        if u and not u:IsNull() and u:IsAlive() and u ~= self.parent and not u:IsHero() and not u:IsIllusion() and not u:IsBuilding() then
            if (u:GetPlayerOwnerID() == pID) or (u.GetSummoner and u:GetSummoner() == self.parent) or (u.GetOwner and u:GetOwner() == self.parent) or (u.IsControllableByPlayer and u:IsControllableByPlayer(pID)) then
                has_alive_summons = true
                break
            end
        end
    end

    self.has_alive_summons = has_alive_summons

    -- Если взято улучшение «Защитник повелителя» (bb_alive_bonus) и есть живой миньон: 1 стак защиты
    if self:HasUpgrade("bb_alive_bonus") and has_alive_summons then
        self:SetStackCount(1)
    else
        self:SetStackCount(0)
    end
end

function modifier_innate_bulky_band:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
    }
end

-- Владелец (герой) НЕ получает базовые бонусы свиты!
-- Герой получает +20 брони и +25% сопротивления магии ТОЛЬКО при улучшении «Защитник повелителя (bb_alive_bonus)», пока жив миньон!
function modifier_innate_bulky_band:GetModifierPhysicalArmorBonus()
    if (self:GetStackCount() == 1) or (self:HasUpgrade("bb_alive_bonus") and self.has_alive_summons) then
        return 20
    end
    return 0
end

function modifier_innate_bulky_band:GetModifierMagicalResistanceBonus()
    if (self:GetStackCount() == 1) or (self:HasUpgrade("bb_alive_bonus") and self.has_alive_summons) then
        return 25
    end
    return 0
end

--------------------------------------------------------------------------------
-- Модификатор на призванных существах (Свита)
--------------------------------------------------------------------------------
modifier_innate_bulky_band_effect = class({})

function modifier_innate_bulky_band_effect:IsHidden() return false end
function modifier_innate_bulky_band_effect:IsDebuff() return false end
function modifier_innate_bulky_band_effect:IsPurgable() return false end
function modifier_innate_bulky_band_effect:GetTexture() return "innates/innate_bulky_band" end

function modifier_innate_bulky_band_effect:GetCasterHero()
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

function modifier_innate_bulky_band_effect:GetMainModifier()
    if not IsServer() then return nil end
    local hero = self:GetCasterHero()
    if hero and not hero:IsNull() and hero.FindModifierByName then
        return hero:FindModifierByName("modifier_innate_bulky_band")
    end
    return nil
end

function modifier_innate_bulky_band_effect:HasUpgrade(upgrade_name)
    if not IsServer() then
        local stacks = self:GetStackCount()
        if upgrade_name == "bb_increased_effect" then
            return (stacks % 2 == 1)
        elseif upgrade_name == "bb_health_into_damage" then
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
            local ability = hero:FindAbilityByName("innate_bulky_band")
            if ability then
                if ability.HasInnateUpgrade and ability:HasInnateUpgrade(upgrade_name) then
                    return true
                end
                if ability._innate_upgrades and ability._innate_upgrades[upgrade_name] then
                    return true
                end
            end
        end
        if hero.HasModifier and hero:HasModifier("modifier_innate_bulky_band_" .. upgrade_name) then
            return true
        end
    end
    return false
end

function modifier_innate_bulky_band_effect:OnCreated()
    self.parent = self:GetParent()
    if IsServer() then
        self:OnRefresh()
        self:StartIntervalThink(1.0)
    end
end

function modifier_innate_bulky_band_effect:OnRefresh()
    self.parent = self:GetParent()
    if IsServer() then
        -- Синхронизируем улучшения в стаки для безопасного отображения на клиенте:
        -- bit 0 (1): bb_increased_effect (+60% HP, +12 брони, +40% резиста)
        -- bit 1 (2): bb_health_into_damage (+3% HP в урон)
        local stacks = 0
        if self:HasUpgrade("bb_increased_effect") then
            stacks = stacks + 1
        end
        if self:HasUpgrade("bb_health_into_damage") then
            stacks = stacks + 2
        end
        self:SetStackCount(stacks)
    end
end

function modifier_innate_bulky_band_effect:OnIntervalThink()
    if not IsServer() then return end
    self:OnRefresh()
end

function modifier_innate_bulky_band_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_EXTRA_HEALTH_PERCENTAGE,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
    }
end

-- Базово +35% здоровья; при улучшении «Еще мощнее (bb_increased_effect)»: +60%
function modifier_innate_bulky_band_effect:GetModifierExtraHealthPercentage()
    local has_inc = (self:GetStackCount() % 2 == 1) or (IsServer() and self:HasUpgrade("bb_increased_effect"))
    if has_inc then
        return 60
    end
    return 35
end

-- Базово +6 брони; при улучшении «Еще мощнее (bb_increased_effect)»: +12
function modifier_innate_bulky_band_effect:GetModifierPhysicalArmorBonus()
    local has_inc = (self:GetStackCount() % 2 == 1) or (IsServer() and self:HasUpgrade("bb_increased_effect"))
    if has_inc then
        return 12
    end
    return 6
end

-- Базово +25% сопротивления магии; при улучшении «Еще мощнее (bb_increased_effect)»: +40%
function modifier_innate_bulky_band_effect:GetModifierMagicalResistanceBonus()
    local has_inc = (self:GetStackCount() % 2 == 1) or (IsServer() and self:HasUpgrade("bb_increased_effect"))
    if has_inc then
        return 40
    end
    return 25
end

-- Улучшение: Мышечная масса (bb_health_into_damage) - +3% от максимального здоровья в урон от атак
function modifier_innate_bulky_band_effect:GetModifierPreAttack_BonusDamage()
    local has_dmg = (self:GetStackCount() >= 2) or (IsServer() and self:HasUpgrade("bb_health_into_damage"))
    if has_dmg and self.parent and not self.parent:IsNull() then
        return self.parent:GetMaxHealth() * 0.03
    end
    return 0
end
