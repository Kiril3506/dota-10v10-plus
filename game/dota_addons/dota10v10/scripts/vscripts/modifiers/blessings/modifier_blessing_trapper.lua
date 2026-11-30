-- modifier_blessing_trapper.lua
LinkLuaModifier("modifier_blessing_trapper_root", "modifiers/blessings/modifier_blessing_trapper.lua", LUA_MODIFIER_MOTION_NONE)

modifier_blessing_trapper = class({})

function modifier_blessing_trapper:IsHidden() return false end
function modifier_blessing_trapper:IsPurgable() return false end
function modifier_blessing_trapper:RemoveOnDeath() return false end
function modifier_blessing_trapper:IsPermanent() return true end
function modifier_blessing_trapper:GetTexture() return "bounty_hunter_jinada" end

function modifier_blessing_trapper:OnCreated()
    self.root_cooldowns = {}
end

function modifier_blessing_trapper:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_blessing_trapper:GetModifierStatusResistanceStacking()
    return (self:GetStackCount() >= 2) and 45 or 25
end

function modifier_blessing_trapper:GetModifierPreAttack_BonusDamage()
    return (self:GetStackCount() >= 2) and 150 or 60
end

function modifier_blessing_trapper:OnAttackLanded(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    local target = keys.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() then return end
    if target:IsMagicImmune() then return end

    local now = GameRules:GetGameTime()
    local entIdx = target:GetEntityIndex()
    local cd = (self:GetStackCount() >= 2) and 3.0 or 4.0

    if not self.root_cooldowns[entIdx] or (now - self.root_cooldowns[entIdx]) >= cd then
        self.root_cooldowns[entIdx] = now
        local duration = (self:GetStackCount() >= 2) and 2.0 or 1.0
        target:AddNewModifier(parent, nil, "modifier_blessing_trapper_root", { duration = duration })
        EmitSoundOn("Hero_BountyHunter.Target", target)
    end
end

--------------------------------------------------------------------------------
-- Root Debuff
--------------------------------------------------------------------------------
modifier_blessing_trapper_root = class({})

function modifier_blessing_trapper_root:IsHidden() return false end
function modifier_blessing_trapper_root:IsDebuff() return true end
function modifier_blessing_trapper_root:IsPurgable() return true end
function modifier_blessing_trapper_root:GetTexture() return "bounty_hunter_jinada" end

function modifier_blessing_trapper_root:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true
    }
end

function modifier_blessing_trapper_root:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
    }
end

function modifier_blessing_trapper_root:GetModifierIncomingDamage_Percentage()
    local caster = self:GetCaster()
    local main = caster and caster:FindModifierByName("modifier_blessing_trapper")
    if main and main:GetStackCount() >= 2 then
        return 30
    end
    return 0
end
