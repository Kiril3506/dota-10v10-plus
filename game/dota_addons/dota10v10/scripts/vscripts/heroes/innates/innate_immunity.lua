pcall(require, "heroes/innates/innates_support")

innate_immunity = class({})

function innate_immunity:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_immunity:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_immunity:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_immunity", "heroes/innates/innate_immunity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_immunity_debuff_immune", "heroes/innates/innate_immunity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_immunity_second_chance_cooldown", "heroes/innates/innate_immunity", LUA_MODIFIER_MOTION_NONE)

-- Вспомогательные классы улучшений
LinkLuaModifier("modifier_innate_immunity_immunity_shield_size", "heroes/innates/innate_immunity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_immunity_immunity_buff_on_break", "heroes/innates/innate_immunity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_immunity_immunity_second_chance", "heroes/innates/innate_immunity", LUA_MODIFIER_MOTION_NONE)

modifier_innate_immunity_immunity_shield_size = class({})
function modifier_innate_immunity_immunity_shield_size:IsHidden() return true end
function modifier_innate_immunity_immunity_shield_size:IsPurgable() return false end
function modifier_innate_immunity_immunity_shield_size:RemoveOnDeath() return false end

modifier_innate_immunity_immunity_buff_on_break = class({})
function modifier_innate_immunity_immunity_buff_on_break:IsHidden() return true end
function modifier_innate_immunity_immunity_buff_on_break:IsPurgable() return false end
function modifier_innate_immunity_immunity_buff_on_break:RemoveOnDeath() return false end

modifier_innate_immunity_immunity_second_chance = class({})
function modifier_innate_immunity_immunity_second_chance:IsHidden() return true end
function modifier_innate_immunity_immunity_second_chance:IsPurgable() return false end
function modifier_innate_immunity_immunity_second_chance:RemoveOnDeath() return false end

function innate_immunity:GetIntrinsicModifierName()
    return "modifier_innate_immunity"
end

--------------------------------------------------------------------------------
-- Основной модификатор барьера
--------------------------------------------------------------------------------
modifier_innate_immunity = class({})

function modifier_innate_immunity:IsHidden() return false end
function modifier_innate_immunity:IsPurgable() return false end
function modifier_innate_immunity:RemoveOnDeath() return false end
function modifier_innate_immunity:GetAttributes() return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_PERMANENT end
function modifier_innate_immunity:GetTexture() return "innates/innate_immunity" end

function modifier_innate_immunity:HasUpgrade(upgrade_name)
    if not upgrade_name then return false end
    local parent = self:GetParent()
    if parent and not parent:IsNull() then
        local pID = parent:GetPlayerOwnerID()
        if BlessingsManager and BlessingsManager.players and BlessingsManager.players[pID] then
            if BlessingsManager.players[pID].upgrade_id == upgrade_name then
                return true
            end
        end
        if parent:HasModifier("modifier_innate_immunity_" .. upgrade_name) then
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

function modifier_innate_immunity:OnCreated()
    self.ability = self:GetAbility()
    self.parent = self:GetParent()
    self.last_damage_time = -999

    if IsServer() then
        self.shield_capacity = self:GetMaxCapacity()
        self:SetStackCount(math.floor(self.shield_capacity))
        self:StartIntervalThink(0.5)
    end
end

function modifier_innate_immunity:OnRefresh()
    self.shield_capacity = self:GetMaxCapacity()
    if not IsServer() then return end
    if self:GetStackCount() <= 0 then
        self:SetStackCount(math.floor(self.shield_capacity))
    end
end

function modifier_innate_immunity:GetMaxCapacity()
    if not self.parent or self.parent:IsNull() then return 500 end

    -- Базовый множитель: 1.5x от суммы атрибутов
    local mult = 1.5

    -- Улучшение: Могучий щит (immunity_shield_size) - увеличение до 2.5x
    if self:HasUpgrade("immunity_shield_size") or self:HasUpgrade("immunity_bonus_multiplier") then
        mult = 2.5
    end

    local str = (self.parent.GetStrength and self.parent:GetStrength()) or 0
    local agi = (self.parent.GetAgility and self.parent:GetAgility()) or 0
    local int = (self.parent.GetIntellect and self.parent:GetIntellect(false)) or 0
    local total_stats = str + agi + int

    return math.max(100, math.floor(total_stats * mult))
end

-- Проверка и активация «Второго шанса» (immunity_second_chance)
function modifier_innate_immunity:CheckTriggerSecondChance()
    if not IsServer() or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end
    if not self:HasUpgrade("immunity_second_chance") then return end

    if self.parent:HasModifier("modifier_innate_immunity_second_chance_cooldown") then
        return
    end

    local hp_pct = (self.parent:GetHealth() / self.parent:GetMaxHealth()) * 100
    if hp_pct < 25 then
        -- 60 сек перезарядки
        self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_immunity_second_chance_cooldown", { duration = 60.0 })

        -- Восстанавливаем 50% барьера
        local max_cap = self:GetMaxCapacity()
        local heal_amount = math.floor(max_cap * 0.5)
        local new_shield = math.min(max_cap, self:GetStackCount() + heal_amount)
        self:SetStackCount(new_shield)

        -- Эффекты
        self.parent:EmitSound("Item.GuardianGreaves.Target")
        local pfx = ParticleManager:CreateParticle("particles/items3_fx/lotus_orb_shield.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
        ParticleManager:ReleaseParticleIndex(pfx)
    end
end

function modifier_innate_immunity:OnIntervalThink()
    if not IsServer() or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end

    -- Постоянная проверка второго шанса при низком здоровье
    self:CheckTriggerSecondChance()

    -- Полное восстановление барьера через 8 сек. после выхода из боя
    local now = GameRules:GetGameTime()
    local max_cap = self:GetMaxCapacity()
    if now - self.last_damage_time >= 8.0 and self:GetStackCount() < max_cap then
        self:SetStackCount(max_cap)
        local pfx = ParticleManager:CreateParticle("particles/items2_fx/medallion_of_courage_friend.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
        ParticleManager:ReleaseParticleIndex(pfx)
    end
end

function modifier_innate_immunity:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_RESPAWN,
    }
end

function modifier_innate_immunity:OnRespawn(keys)
    if keys.unit == self.parent then
        self.shield_capacity = self:GetMaxCapacity()
        self:SetStackCount(math.floor(self.shield_capacity))
    end
end

function modifier_innate_immunity:OnTakeDamage(keys)
    if not IsServer() then return end
    if keys.unit ~= self.parent then return end
    self:CheckTriggerSecondChance()
end

function modifier_innate_immunity:GetModifierIncomingDamageConstant(event)
    if not IsServer() then
        return self:GetStackCount()
    end

    if event.damage <= 0 or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return 0 end

    self.last_damage_time = GameRules:GetGameTime()

    -- Если урон уронит здоровье ниже 25%, активируем «Второй шанс» заблаговременно
    if self:HasUpgrade("immunity_second_chance") and not self.parent:HasModifier("modifier_innate_immunity_second_chance_cooldown") then
        local current_hp = self.parent:GetHealth()
        local max_hp = self.parent:GetMaxHealth()
        if (current_hp - event.damage) / max_hp < 0.25 then
            self:CheckTriggerSecondChance()
        end
    end

    local current_shield = self:GetStackCount()

    if current_shield > event.damage then
        self:SetStackCount(math.floor(current_shield - event.damage))
        return -event.damage
    elseif current_shield > 0 then
        self:SetStackCount(0)
        self.parent:Purge(false, true, false, true, true)

        -- Улучшение: Золотой иммунитет (immunity_buff_on_break) - невосприимчивость к эффектам и 100% статус-резист на 3 сек
        if self:HasUpgrade("immunity_buff_on_break") or self:HasUpgrade("immunity_debuff_immunity") then
            self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_immunity_debuff_immune", { duration = 3.0 })
        end

        self.parent:EmitSound("Item.LotusOrb.Destroy")
        return -current_shield
    end

    return 0
end

--------------------------------------------------------------------------------
-- Улучшение: Золотой иммунитет (3 сек)
--------------------------------------------------------------------------------
modifier_innate_immunity_debuff_immune = class({})

function modifier_innate_immunity_debuff_immune:IsHidden() return false end
function modifier_innate_immunity_debuff_immune:IsDebuff() return false end
function modifier_innate_immunity_debuff_immune:IsPurgable() return false end
function modifier_innate_immunity_debuff_immune:GetTexture() return "innates/innate_immunity" end

function modifier_innate_immunity_debuff_immune:CheckState()
    return {
        [MODIFIER_STATE_DEBUFF_IMMUNE] = true,
    }
end

function modifier_innate_immunity_debuff_immune:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
    }
end

function modifier_innate_immunity_debuff_immune:GetModifierStatusResistanceStacking()
    return 100
end

function modifier_innate_immunity_debuff_immune:GetEffectName()
    return "particles/items_fx/black_king_bar_avatar.vpcf"
end

function modifier_innate_immunity_debuff_immune:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

--------------------------------------------------------------------------------
-- Перезарядка «Второго шанса» (60 сек)
--------------------------------------------------------------------------------
modifier_innate_immunity_second_chance_cooldown = class({})

function modifier_innate_immunity_second_chance_cooldown:IsHidden() return false end
function modifier_innate_immunity_second_chance_cooldown:IsDebuff() return true end
function modifier_innate_immunity_second_chance_cooldown:IsPurgable() return false end
function modifier_innate_immunity_second_chance_cooldown:RemoveOnDeath() return false end
function modifier_innate_immunity_second_chance_cooldown:GetTexture() return "innates/innate_immunity" end
