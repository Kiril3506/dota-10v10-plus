pcall(require, "heroes/innates/innates_support")

innate_blank_soul = class({})

function innate_blank_soul:HasInnateUpgrade(upgrade_name)
    return (self._innate_upgrades and self._innate_upgrades[upgrade_name] == true) or false
end

function innate_blank_soul:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_blank_soul:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

function innate_blank_soul:GetIntrinsicModifierName()
    return "modifier_innate_blank_soul"
end

LinkLuaModifier("modifier_innate_blank_soul", "heroes/innates/blank_soul", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_blank_soul_aura", "heroes/innates/blank_soul", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_blank_soul_bs_increased_effect", "heroes/innates/blank_soul", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_blank_soul_bs_spell_damage", "heroes/innates/blank_soul", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_blank_soul_bs_buff_ally", "heroes/innates/blank_soul", LUA_MODIFIER_MOTION_NONE)

-- Helper modifiers on caster to reliably synchronize upgrade state across server & client
modifier_innate_blank_soul_bs_increased_effect = class({})
function modifier_innate_blank_soul_bs_increased_effect:IsHidden() return true end
function modifier_innate_blank_soul_bs_increased_effect:IsPurgable() return false end
function modifier_innate_blank_soul_bs_increased_effect:IsDebuff() return false end
function modifier_innate_blank_soul_bs_increased_effect:RemoveOnDeath() return false end

modifier_innate_blank_soul_bs_spell_damage = class({})
function modifier_innate_blank_soul_bs_spell_damage:IsHidden() return true end
function modifier_innate_blank_soul_bs_spell_damage:IsPurgable() return false end
function modifier_innate_blank_soul_bs_spell_damage:IsDebuff() return false end
function modifier_innate_blank_soul_bs_spell_damage:RemoveOnDeath() return false end

modifier_innate_blank_soul_bs_buff_ally = class({})
function modifier_innate_blank_soul_bs_buff_ally:IsHidden() return true end
function modifier_innate_blank_soul_bs_buff_ally:IsPurgable() return false end
function modifier_innate_blank_soul_bs_buff_ally:IsDebuff() return false end
function modifier_innate_blank_soul_bs_buff_ally:RemoveOnDeath() return false end

--------------------------------------------------------------------------------
-- Main Aura Emitter (on Hero)
--------------------------------------------------------------------------------
modifier_innate_blank_soul = class({})

function modifier_innate_blank_soul:IsHidden() return true end
function modifier_innate_blank_soul:IsDebuff() return false end
function modifier_innate_blank_soul:IsPurgable() return false end
function modifier_innate_blank_soul:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_blank_soul:IsAura() return true end
function modifier_innate_blank_soul:GetAuraRadius()
    return self.radius or 700
end

function modifier_innate_blank_soul:GetAuraSearchTeam()
    if self:HasUpgrade("bs_buff_ally") then
        return DOTA_UNIT_TARGET_TEAM_BOTH
    else
        return DOTA_UNIT_TARGET_TEAM_ENEMY
    end
end

function modifier_innate_blank_soul:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_innate_blank_soul:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

function modifier_innate_blank_soul:GetModifierAura()
    return "modifier_innate_blank_soul_aura"
end

function modifier_innate_blank_soul:HasUpgrade(upgrade_name)
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return false end

    if caster:HasModifier("modifier_innate_blank_soul_" .. upgrade_name) then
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

function modifier_innate_blank_soul:OnCreated()
    self:OnRefresh()
end

function modifier_innate_blank_soul:OnRefresh()
    local ability = self:GetAbility()
    self.radius = 700
    if ability and not ability:IsNull() then
        local r = ability:GetSpecialValueFor("radius")
        if r and r > 0 then
            self.radius = r
        end
    end

    if IsServer() then
        local caster = self:GetCaster()
        if caster and not caster:IsNull() then
            local up1 = self:HasUpgrade("bs_increased_effect")
            local up2 = self:HasUpgrade("bs_spell_damage")
            local up3 = self:HasUpgrade("bs_buff_ally")

            if up1 and not caster:HasModifier("modifier_innate_blank_soul_bs_increased_effect") then
                caster:AddNewModifier(caster, ability, "modifier_innate_blank_soul_bs_increased_effect", {})
            elseif not up1 and caster:HasModifier("modifier_innate_blank_soul_bs_increased_effect") then
                caster:RemoveModifierByName("modifier_innate_blank_soul_bs_increased_effect")
            end

            if up2 and not caster:HasModifier("modifier_innate_blank_soul_bs_spell_damage") then
                caster:AddNewModifier(caster, ability, "modifier_innate_blank_soul_bs_spell_damage", {})
            elseif not up2 and caster:HasModifier("modifier_innate_blank_soul_bs_spell_damage") then
                caster:RemoveModifierByName("modifier_innate_blank_soul_bs_spell_damage")
            end

            if up3 and not caster:HasModifier("modifier_innate_blank_soul_bs_buff_ally") then
                caster:AddNewModifier(caster, ability, "modifier_innate_blank_soul_bs_buff_ally", {})
            elseif not up3 and caster:HasModifier("modifier_innate_blank_soul_bs_buff_ally") then
                caster:RemoveModifierByName("modifier_innate_blank_soul_bs_buff_ally")
            end
        end
    end
end

--------------------------------------------------------------------------------
-- Aura Modifier on Targets (Debuff on Enemies, Buff on Allies)
--------------------------------------------------------------------------------
modifier_innate_blank_soul_aura = class({})

function modifier_innate_blank_soul_aura:IsDebuff()
    return self:IsOnEnemy()
end

function modifier_innate_blank_soul_aura:IsPurgable()
    return false
end

function modifier_innate_blank_soul_aura:IsOnEnemy()
    local caster = self:GetCaster()
    local parent = self:GetParent()
    if caster and parent and not caster:IsNull() and not parent:IsNull() then
        return caster:GetTeamNumber() ~= parent:GetTeamNumber()
    end
    return true
end

function modifier_innate_blank_soul_aura:HasUpgrade(upgrade_name)
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return false end

    if caster:HasModifier("modifier_innate_blank_soul_" .. upgrade_name) then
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

function modifier_innate_blank_soul_aura:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
    }
end

function modifier_innate_blank_soul_aura:GetModifierMagicalResistanceBonus()
    if self:IsOnEnemy() then
        if self:HasUpgrade("bs_increased_effect") then
            return -35
        end
        return -20
    else
        if self:HasUpgrade("bs_buff_ally") then
            return 25
        end
        return 0
    end
end

function modifier_innate_blank_soul_aura:GetModifierStatusResistanceStacking()
    if self:IsOnEnemy() then
        if self:HasUpgrade("bs_increased_effect") then
            return -40
        end
        return -20
    else
        if self:HasUpgrade("bs_buff_ally") then
            return 25
        end
        return 0
    end
end

function modifier_innate_blank_soul_aura:GetModifierIncomingDamage_Percentage(keys)
    if not self:IsOnEnemy() then return 0 end
    if not self:HasUpgrade("bs_spell_damage") then return 0 end

    -- Очищение (Purified): Аура также снижает сопротивление любому входящему урону от способностей на 20%
    -- (+20% входящего урона от всех способностей/заклинаний)
    if keys and (keys.inflictor ~= nil or keys.damage_category == DOTA_DAMAGE_CATEGORY_SPELL) then
        local ability = self:GetAbility()
        local bonus = (ability and not ability:IsNull() and ability:GetSpecialValueFor("spell_damage_upgrade")) or 20
        if bonus <= 0 then bonus = 20 end
        return bonus
    end
    return 0
end

function modifier_innate_blank_soul_aura:GetEffectName()
    if self:IsOnEnemy() then
        return "particles/custom/innates/blank_soul_debuff.vpcf"
    end
    return nil
end

function modifier_innate_blank_soul_aura:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

function modifier_innate_blank_soul_aura:ShouldUseOverheadOffset()
    return false
end
