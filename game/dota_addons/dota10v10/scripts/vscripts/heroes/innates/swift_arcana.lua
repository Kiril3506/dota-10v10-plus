pcall(require, "heroes/innates/innates_support")

innate_swift_arcana = class({})

function innate_swift_arcana:HasInnateUpgrade(upgrade_name)
    return (self._innate_upgrades and self._innate_upgrades[upgrade_name] == true) or false
end

function innate_swift_arcana:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_swift_arcana:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

function innate_swift_arcana:GetIntrinsicModifierName()
    return "modifier_innate_swift_arcana"
end

LinkLuaModifier("modifier_innate_swift_arcana", "heroes/innates/swift_arcana", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_swift_arcana_buff", "heroes/innates/swift_arcana", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_swift_arcana_sa_cdr", "heroes/innates/swift_arcana", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_swift_arcana_sa_damage_burst", "heroes/innates/swift_arcana", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_swift_arcana_sa_free_cast", "heroes/innates/swift_arcana", LUA_MODIFIER_MOTION_NONE)

-- Network marker modifiers for upgrades
modifier_innate_swift_arcana_sa_cdr = class({})
function modifier_innate_swift_arcana_sa_cdr:IsHidden() return true end
function modifier_innate_swift_arcana_sa_cdr:IsPurgable() return false end
function modifier_innate_swift_arcana_sa_cdr:RemoveOnDeath() return false end

modifier_innate_swift_arcana_sa_damage_burst = class({})
function modifier_innate_swift_arcana_sa_damage_burst:IsHidden() return true end
function modifier_innate_swift_arcana_sa_damage_burst:IsPurgable() return false end
function modifier_innate_swift_arcana_sa_damage_burst:RemoveOnDeath() return false end

modifier_innate_swift_arcana_sa_free_cast = class({})
function modifier_innate_swift_arcana_sa_free_cast:IsHidden() return true end
function modifier_innate_swift_arcana_sa_free_cast:IsPurgable() return false end
function modifier_innate_swift_arcana_sa_free_cast:RemoveOnDeath() return false end

--------------------------------------------------------------------------------
-- Main Intrinsic Passive Modifier
--------------------------------------------------------------------------------
modifier_innate_swift_arcana = class({})

function modifier_innate_swift_arcana:IsHidden() return true end
function modifier_innate_swift_arcana:IsDebuff() return false end
function modifier_innate_swift_arcana:IsPurgable() return false end
function modifier_innate_swift_arcana:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_swift_arcana:HasUpgrade(upgrade_name)
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return false end

    if parent:HasModifier("modifier_innate_swift_arcana_" .. upgrade_name) then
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

function modifier_innate_swift_arcana:OnCreated()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self:OnRefresh()
end

function modifier_innate_swift_arcana:OnRefresh()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()

    if IsServer() and self.parent and not self.parent:IsNull() then
        local up1 = self:HasUpgrade("sa_cdr")
        local up2 = self:HasUpgrade("sa_damage_burst")
        local up3 = self:HasUpgrade("sa_free_cast")

        if up1 and not self.parent:HasModifier("modifier_innate_swift_arcana_sa_cdr") then
            self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_swift_arcana_sa_cdr", {})
        elseif not up1 and self.parent:HasModifier("modifier_innate_swift_arcana_sa_cdr") then
            self.parent:RemoveModifierByName("modifier_innate_swift_arcana_sa_cdr")
        end

        if up2 and not self.parent:HasModifier("modifier_innate_swift_arcana_sa_damage_burst") then
            self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_swift_arcana_sa_damage_burst", {})
        elseif not up2 and self.parent:HasModifier("modifier_innate_swift_arcana_sa_damage_burst") then
            self.parent:RemoveModifierByName("modifier_innate_swift_arcana_sa_damage_burst")
        end

        if up3 and not self.parent:HasModifier("modifier_innate_swift_arcana_sa_free_cast") then
            self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_swift_arcana_sa_free_cast", {})
        elseif not up3 and self.parent:HasModifier("modifier_innate_swift_arcana_sa_free_cast") then
            self.parent:RemoveModifierByName("modifier_innate_swift_arcana_sa_free_cast")
        end
    end
end

function modifier_innate_swift_arcana:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
    }
end

function modifier_innate_swift_arcana:OnAbilityFullyCast(params)
    if not IsServer() then return end
    if not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end
    if params.unit ~= self.parent then return end
    if not params.ability or params.ability:IsNull() then return end
    if params.ability:IsItem() then return end
    if params.ability:IsPassive() then return end

    local duration = 6.0
    local max_stacks = 3

    -- 1. Накладываем или обновляем бафф Стремительной магии
    local buff = self.parent:FindModifierByName("modifier_innate_swift_arcana_buff")
    if not buff then
        buff = self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_swift_arcana_buff", {duration = duration})
        if buff then buff:SetStackCount(1) end
    else
        local current = buff:GetStackCount()
        if current < max_stacks then
            buff:SetStackCount(current + 1)
        end
        buff:SetDuration(duration, true)
    end

    -- 2. Улучшение sa_damage_burst ("Магический взрыв (Arcane Surge)")
    -- Волна в радиусе 500, наносящая 150 + 1.2x Интеллекта урона
    if self:HasUpgrade("sa_damage_burst") then
        local radius = 500
        local intellect = (self.parent.GetIntellect and self.parent:GetIntellect()) or 0
        local burst_dmg = 150 + 1.2 * intellect

        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_keeper_of_the_light/keeper_of_the_light_chakra_magic.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
        ParticleManager:ReleaseParticleIndex(pfx)
        self.parent:EmitSound("Hero_KeeperOfTheLight.ChakraMagic")

        local enemies = FindUnitsInRadius(
            self.parent:GetTeamNumber(),
            self.parent:GetAbsOrigin(),
            nil,
            radius,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            DOTA_UNIT_TARGET_FLAG_NONE,
            FIND_ANY_ORDER,
            false
        )
        for _, enemy in ipairs(enemies) do
            if enemy and not enemy:IsNull() and enemy:IsAlive() then
                ApplyDamage({
                    victim = enemy,
                    attacker = self.parent,
                    damage = burst_dmg,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    ability = self.ability,
                })
            end
        end
    end

    -- 3. Улучшение sa_free_cast ("Бесплатное колдовство (Effortless Flow)")
    -- 20% шанс применить способность без затрат маны
    if self:HasUpgrade("sa_free_cast") then
        if RollPercentage(20) then
            local mana_cost = params.ability:GetManaCost(-1)
            if mana_cost > 0 then
                self.parent:GiveMana(mana_cost)
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_MANA_ADD, self.parent, mana_cost, nil)
            end
        end
    end
end

--------------------------------------------------------------------------------
-- Buff on Hero: +20% MS, +30 AS, -15% CDR per stack (up to 3 stacks)
--------------------------------------------------------------------------------
modifier_innate_swift_arcana_buff = class({})

function modifier_innate_swift_arcana_buff:IsHidden() return false end
function modifier_innate_swift_arcana_buff:IsDebuff() return false end
function modifier_innate_swift_arcana_buff:IsPurgable() return true end
function modifier_innate_swift_arcana_buff:GetTexture() return "innates/innate_arcane_acceleration" end

function modifier_innate_swift_arcana_buff:HasUpgrade(upgrade_name)
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return false end

    if caster:HasModifier("modifier_innate_swift_arcana_" .. upgrade_name) then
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

function modifier_innate_swift_arcana_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
    }
end

-- +20% скорости передвижения за заряд
function modifier_innate_swift_arcana_buff:GetModifierMoveSpeedBonus_Percentage()
    return 20 * self:GetStackCount()
end

-- +30 скорости атаки за заряд
function modifier_innate_swift_arcana_buff:GetModifierAttackSpeedBonus_Constant()
    return 30 * self:GetStackCount()
end

-- Снижение времени перезарядки:
-- Базово: 5% за заряд (-15% на 3 зарядах)
-- При улучшении sa_cdr: 10% за заряд (-30% на 3 зарядах)
function modifier_innate_swift_arcana_buff:GetModifierPercentageCooldown()
    local per_stack = 5
    if self:HasUpgrade("sa_cdr") then
        per_stack = 10
    end
    return per_stack * self:GetStackCount()
end

function modifier_innate_swift_arcana_buff:GetEffectName()
    return "particles/units/heroes/hero_dark_willow/dark_willow_shadow_realm_trail.vpcf"
end

function modifier_innate_swift_arcana_buff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end
