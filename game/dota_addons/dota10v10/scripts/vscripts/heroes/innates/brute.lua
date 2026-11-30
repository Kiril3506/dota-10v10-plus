pcall(require, "heroes/innates/innates_support")

innate_brute = class({})

function innate_brute:HasInnateUpgrade(upgrade_name)
    return (self._innate_upgrades and self._innate_upgrades[upgrade_name] == true) or false
end

function innate_brute:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_brute:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

function innate_brute:GetIntrinsicModifierName()
    return "modifier_innate_brute"
end

LinkLuaModifier("modifier_innate_brute", "heroes/innates/brute", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_brute_brute_str_bonus", "heroes/innates/brute", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_brute_brute_hp_regen", "heroes/innates/brute", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_brute_brute_smash", "heroes/innates/brute", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_brute_smash_cooldown", "heroes/innates/brute", LUA_MODIFIER_MOTION_NONE)

-- Network helper modifiers
modifier_innate_brute_brute_str_bonus = class({})
function modifier_innate_brute_brute_str_bonus:IsHidden() return true end
function modifier_innate_brute_brute_str_bonus:IsPurgable() return false end
function modifier_innate_brute_brute_str_bonus:RemoveOnDeath() return false end

modifier_innate_brute_brute_hp_regen = class({})
function modifier_innate_brute_brute_hp_regen:IsHidden() return true end
function modifier_innate_brute_brute_hp_regen:IsPurgable() return false end
function modifier_innate_brute_brute_hp_regen:RemoveOnDeath() return false end

modifier_innate_brute_brute_smash = class({})
function modifier_innate_brute_brute_smash:IsHidden() return true end
function modifier_innate_brute_brute_smash:IsPurgable() return false end
function modifier_innate_brute_brute_smash:RemoveOnDeath() return false end

modifier_innate_brute_smash_cooldown = class({})
function modifier_innate_brute_smash_cooldown:IsHidden() return false end
function modifier_innate_brute_smash_cooldown:IsDebuff() return false end
function modifier_innate_brute_smash_cooldown:IsPurgable() return false end
function modifier_innate_brute_smash_cooldown:GetTexture() return "centaur_hoof_stomp" end

--------------------------------------------------------------------------------
-- Main Intrinsic Passive Modifier
--------------------------------------------------------------------------------
modifier_innate_brute = class({})

function modifier_innate_brute:IsHidden() return true end
function modifier_innate_brute:IsDebuff() return false end
function modifier_innate_brute:IsPurgable() return false end
function modifier_innate_brute:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_brute:HasUpgrade(upgrade_name)
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return false end

    if parent:HasModifier("modifier_innate_brute_" .. upgrade_name) then
        return true
    end

    local ability = self:GetAbility()
    if ability and not ability:IsNull() and ability.HasInnateUpgrade and ability:HasInnateUpgrade(upgrade_name) then
        return true
    end

    local playerID = parent:GetPlayerOwnerID()
    if playerID and playerID >= 0 then
        local pTable = CustomNetTables:GetTableValue("blessings", "player_" .. playerID)
        if pTable and pTable.upgrade_id == upgrade_name then
            return true
        end
    end

    return false
end

function modifier_innate_brute:OnCreated(keys)
    self.parent = self:GetParent()
    self.last_smash_time = 0
    self:OnRefresh(keys)
end

function modifier_innate_brute:OnRefresh(keys)
    self.parent = self:GetParent()
    local ability = self:GetAbility()

    self.base_str = 0
    self.level_str = 1.5

    if ability and not ability:IsNull() then
        self.base_str = ability:GetSpecialValueFor("base_str") or 0
        local l_str = ability:GetSpecialValueFor("level_str")
        if l_str and l_str > 0 then
            self.level_str = l_str
        end
    end

    if IsServer() and self.parent and not self.parent:IsNull() then
        if self.parent.SetPrimaryAttribute then
            self.parent:SetPrimaryAttribute(DOTA_ATTRIBUTE_STRENGTH)
        end

        local up1 = self:HasUpgrade("brute_str_bonus")
        local up2 = self:HasUpgrade("brute_hp_regen")
        local up3 = self:HasUpgrade("brute_smash")

        if up1 and not self.parent:HasModifier("modifier_innate_brute_brute_str_bonus") then
            self.parent:AddNewModifier(self.parent, ability, "modifier_innate_brute_brute_str_bonus", {})
        elseif not up1 and self.parent:HasModifier("modifier_innate_brute_brute_str_bonus") then
            self.parent:RemoveModifierByName("modifier_innate_brute_brute_str_bonus")
        end

        if up2 and not self.parent:HasModifier("modifier_innate_brute_brute_hp_regen") then
            self.parent:AddNewModifier(self.parent, ability, "modifier_innate_brute_brute_hp_regen", {})
        elseif not up2 and self.parent:HasModifier("modifier_innate_brute_brute_hp_regen") then
            self.parent:RemoveModifierByName("modifier_innate_brute_brute_hp_regen")
        end

        if up3 and not self.parent:HasModifier("modifier_innate_brute_brute_smash") then
            self.parent:AddNewModifier(self.parent, ability, "modifier_innate_brute_brute_smash", {})
        elseif not up3 and self.parent:HasModifier("modifier_innate_brute_brute_smash") then
            self.parent:RemoveModifierByName("modifier_innate_brute_brute_smash")
        end

        if self.parent.CalculateStatBonus then
            pcall(function() self.parent:CalculateStatBonus(true) end)
        end
    end
end

function modifier_innate_brute:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
    }
end

function modifier_innate_brute:GetModifierBonusStats_Strength()
    if not self.parent or self.parent:IsNull() then return 0 end
    local level_bonus = self.level_str or 1.5
    if self:HasUpgrade("brute_str_bonus") then
        level_bonus = level_bonus + 2.0
    end
    return (self.base_str or 0) + level_bonus * self.parent:GetLevel()
end

-- Регенерация здоровья за единицу Силы:
-- Базово: +0.25 регенерации за единицу Силы
-- Улучшение brute_hp_regen ("Несокрушимость"): увеличена до +0.50 за единицу Силы
function modifier_innate_brute:GetModifierConstantHealthRegen()
    if not self.parent or self.parent:IsNull() or not self.parent.GetStrength then return 0 end
    local regen_per_str = 0.25
    if self:HasUpgrade("brute_hp_regen") then
        regen_per_str = 0.50
    end
    return self.parent:GetStrength() * regen_per_str
end

-- +1% к урону за каждые 400 максимального здоровья
function modifier_innate_brute:GetModifierTotalDamageOutgoing_Percentage()
    if not self.parent or self.parent:IsNull() then return 0 end
    local max_hp = self.parent:GetMaxHealth()
    if max_hp and max_hp > 0 then
        return math.floor(max_hp / 400)
    end
    return 0
end

-- Сокрушающий удар (Heavy Slam / brute_smash)
-- 25% шанс оглушить на 1.2 сек. и нанести 150 + 8% максимального здоровья урона
-- ПЕРЕЗАРЯДКА: 1.0 секунда
function modifier_innate_brute:GetModifierProcAttack_Feedback(keys)
    if not IsServer() then return end
    if not self:HasUpgrade("brute_smash") then return end
    if not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end
    if keys.attacker ~= self.parent or not keys.target or keys.target:IsNull() or not keys.target:IsAlive() then return end
    if keys.target:GetTeamNumber() == self.parent:GetTeamNumber() then return end
    if keys.target:IsBuilding() or keys.target:IsOther() then return end

    -- Проверка перезарядки баша: ровно 1.0 секунда
    local now = GameRules:GetGameTime()
    if self.last_smash_time and (now - self.last_smash_time < 1.0) then
        return
    end
    if self.parent:HasModifier("modifier_innate_brute_smash_cooldown") then
        return
    end

    if RollPercentage(25) then
        self.last_smash_time = now
        self.parent:AddNewModifier(self.parent, self:GetAbility(), "modifier_innate_brute_smash_cooldown", { duration = 1.0 })

        keys.target:EmitSound("Hero_Centaur.HoofStomp")
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_centaur/centaur_hoof_stomp.vpcf", PATTACH_ABSORIGIN_FOLLOW, keys.target)
        ParticleManager:ReleaseParticleIndex(pfx)

        keys.target:AddNewModifier(self.parent, self:GetAbility(), "modifier_stunned", { duration = 1.2 })

        local bonus_dmg = 150 + (self.parent:GetMaxHealth() * 0.08)
        ApplyDamage({
            victim = keys.target,
            attacker = self.parent,
            damage = bonus_dmg,
            damage_type = DAMAGE_TYPE_PHYSICAL,
            ability = self:GetAbility()
        })
    end
end
