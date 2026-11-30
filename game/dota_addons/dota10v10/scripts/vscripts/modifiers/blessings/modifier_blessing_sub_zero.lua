-- modifier_blessing_sub_zero.lua
LinkLuaModifier("modifier_blessing_sub_zero_chill", "modifiers/blessings/modifier_blessing_sub_zero.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_blessing_sub_zero_shield", "modifiers/blessings/modifier_blessing_sub_zero.lua", LUA_MODIFIER_MOTION_NONE)

modifier_blessing_sub_zero = class({})

function modifier_blessing_sub_zero:IsHidden() return false end
function modifier_blessing_sub_zero:IsPurgable() return false end
function modifier_blessing_sub_zero:RemoveOnDeath() return false end
function modifier_blessing_sub_zero:IsPermanent() return true end
function modifier_blessing_sub_zero:GetTexture() return "ancient_apparition_cold_feet" end

function modifier_blessing_sub_zero:OnCreated()
    if IsServer() then
        self:StartIntervalThink(1.0)
        self.shield_timer = 0
    end
end

function modifier_blessing_sub_zero:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() or not parent:IsAlive() then return end

    -- Проверка щита каждые 20 сек
    self.shield_timer = (self.shield_timer or 0) + 1.0
    if self.shield_timer >= 20.0 then
        self.shield_timer = 0
        local shield_hp = (self:GetStackCount() >= 2) and 1200 or 500
        local mod = parent:AddNewModifier(parent, nil, "modifier_blessing_sub_zero_shield", {})
        if mod then
            mod:SetStackCount(shield_hp)
        end
    end

    -- На Т2 аура метели: наносит 100 урона/сек и замедляет врагов в радиусе 600
    if self:GetStackCount() >= 2 then
        local enemies = FindUnitsInRadius(
            parent:GetTeamNumber(),
            parent:GetAbsOrigin(),
            nil,
            600,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            0,
            FIND_ANY_ORDER,
            false
        )
        for _, enemy in pairs(enemies) do
            if enemy:IsAlive() then
                ApplyDamage({
                    victim = enemy,
                    attacker = parent,
                    damage = 100,
                    damage_type = DAMAGE_TYPE_MAGICAL
                })
                enemy:AddNewModifier(parent, nil, "modifier_blessing_sub_zero_chill", { duration = 1.5 })
            end
        end
    end
end

function modifier_blessing_sub_zero:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_blessing_sub_zero:OnAttackLanded(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    local target = keys.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() then return end

    target:AddNewModifier(parent, nil, "modifier_blessing_sub_zero_chill", { duration = 3.0 })
end

--------------------------------------------------------------------------------
-- Chill Debuff
--------------------------------------------------------------------------------
modifier_blessing_sub_zero_chill = class({})

function modifier_blessing_sub_zero_chill:IsHidden() return false end
function modifier_blessing_sub_zero_chill:IsDebuff() return true end
function modifier_blessing_sub_zero_chill:IsPurgable() return true end
function modifier_blessing_sub_zero_chill:GetTexture() return "ancient_apparition_cold_feet" end

function modifier_blessing_sub_zero_chill:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
    }
end

function modifier_blessing_sub_zero_chill:GetModifierMoveSpeedBonus_Percentage()
    local caster = self:GetCaster()
    local main = caster and caster:FindModifierByName("modifier_blessing_sub_zero")
    return (main and main:GetStackCount() >= 2) and -50 or -35
end

function modifier_blessing_sub_zero_chill:GetModifierAttackSpeedBonus_Constant()
    local caster = self:GetCaster()
    local main = caster and caster:FindModifierByName("modifier_blessing_sub_zero")
    return (main and main:GetStackCount() >= 2) and -100 or -60
end

--------------------------------------------------------------------------------
-- Sub Zero Shield
--------------------------------------------------------------------------------
modifier_blessing_sub_zero_shield = class({})

function modifier_blessing_sub_zero_shield:IsHidden() return false end
function modifier_blessing_sub_zero_shield:IsPurgable() return false end
function modifier_blessing_sub_zero_shield:GetTexture() return "lich_frost_armor" end

function modifier_blessing_sub_zero_shield:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTAL_CONSTANT_BLOCK
    }
end

function modifier_blessing_sub_zero_shield:GetModifierTotal_ConstantBlock(keys)
    if not IsServer() then return end
    local damage = keys.damage
    local current_shield = self:GetStackCount()

    if damage >= current_shield then
        self:ExplodeShield()
        self:Destroy()
        return current_shield
    else
        self:SetStackCount(current_shield - damage)
        return damage
    end
end

function modifier_blessing_sub_zero_shield:ExplodeShield()
    local parent = self:GetParent()
    local main = parent:FindModifierByName("modifier_blessing_sub_zero")
    if main and main:GetStackCount() >= 2 then
        local enemies = FindUnitsInRadius(
            parent:GetTeamNumber(),
            parent:GetAbsOrigin(),
            nil,
            450,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            0,
            FIND_ANY_ORDER,
            false
        )
        for _, enemy in pairs(enemies) do
            if enemy:IsAlive() then
                enemy:AddNewModifier(parent, nil, "modifier_blessing_elemental_freeze", { duration = 1.5 })
            end
        end
        EmitSoundOn("Hero_Ancient_Apparition.IceBlastRelease.Tick", parent)
    end
end
