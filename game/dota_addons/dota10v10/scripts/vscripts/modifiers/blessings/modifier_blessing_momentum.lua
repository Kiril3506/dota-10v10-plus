-- modifier_blessing_momentum.lua
LinkLuaModifier("modifier_blessing_momentum_stack", "modifiers/blessings/modifier_blessing_momentum.lua", LUA_MODIFIER_MOTION_NONE)

modifier_blessing_momentum = class({})

function modifier_blessing_momentum:IsHidden() return false end
function modifier_blessing_momentum:IsPurgable() return false end
function modifier_blessing_momentum:RemoveOnDeath() return false end
function modifier_blessing_momentum:IsPermanent() return true end
function modifier_blessing_momentum:GetTexture() return "slardar_sprint" end

function modifier_blessing_momentum:CheckState()
    if self:GetStackCount() >= 2 then
        return {
            [MODIFIER_STATE_UNSLOWABLE] = true
        }
    end
    return {}
end

function modifier_blessing_momentum:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_MOVESPEED_LIMIT,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_blessing_momentum:GetModifierMoveSpeedBonus_Constant()
    if self:GetStackCount() >= 2 then
        return 100
    end
    return 60
end

function modifier_blessing_momentum:GetModifierAttackSpeedBonus_Constant()
    if self:GetStackCount() >= 2 then
        return 120
    end
    return 60
end

function modifier_blessing_momentum:GetModifierIgnoreMovespeedLimit()
    return 1
end

function modifier_blessing_momentum:GetModifierMoveSpeed_Limit()
    return 1200
end

function modifier_blessing_momentum:OnAttackLanded(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    local target = keys.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() then return end

    local max_stacks = (self:GetStackCount() >= 2) and 20 or 15
    local stack_mod = parent:FindModifierByName("modifier_blessing_momentum_stack")
    if not stack_mod then
        stack_mod = parent:AddNewModifier(parent, nil, "modifier_blessing_momentum_stack", { duration = 6.0 })
    end
    if stack_mod then
        stack_mod:SetDuration(6.0, true)
        if stack_mod:GetStackCount() < max_stacks then
            stack_mod:IncrementStackCount()
        end
    end

    -- На T2 есть шанс оглушить цель при ударе
    if self:GetStackCount() >= 2 then
        local bash_chance = 15
        if RollPercentage(bash_chance) and not target:IsMagicImmune() then
            target:AddNewModifier(parent, nil, "modifier_stunned", { duration = 0.5 })
            EmitSoundOn("DOTA_Item.SkullBasher", target)
        end
    end
end

--------------------------------------------------------------------------------
-- Stack modifier
--------------------------------------------------------------------------------
modifier_blessing_momentum_stack = class({})

function modifier_blessing_momentum_stack:IsHidden() return false end
function modifier_blessing_momentum_stack:IsPurgable() return true end
function modifier_blessing_momentum_stack:IsDebuff() return false end
function modifier_blessing_momentum_stack:GetTexture() return "slardar_sprint" end

function modifier_blessing_momentum_stack:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
    }
end

function modifier_blessing_momentum_stack:GetModifierAttackSpeedBonus_Constant()
    local main = self:GetParent():FindModifierByName("modifier_blessing_momentum")
    local per_stack = (main and main:GetStackCount() >= 2) and 10 or 5
    return self:GetStackCount() * per_stack
end

function modifier_blessing_momentum_stack:GetModifierPreAttack_BonusDamage()
    local main = self:GetParent():FindModifierByName("modifier_blessing_momentum")
    local per_stack = (main and main:GetStackCount() >= 2) and 10 or 5
    return self:GetStackCount() * per_stack
end
