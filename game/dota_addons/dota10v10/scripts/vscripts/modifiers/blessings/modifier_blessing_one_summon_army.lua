-- modifier_blessing_one_summon_army.lua
LinkLuaModifier("modifier_blessing_summon_buff", "modifiers/blessings/modifier_blessing_one_summon_army.lua", LUA_MODIFIER_MOTION_NONE)

modifier_blessing_one_summon_army = class({})

function modifier_blessing_one_summon_army:IsHidden() return false end
function modifier_blessing_one_summon_army:IsPurgable() return false end
function modifier_blessing_one_summon_army:RemoveOnDeath() return false end
function modifier_blessing_one_summon_army:IsPermanent() return true end
function modifier_blessing_one_summon_army:GetTexture() return "lone_druid_spirit_bear" end

function modifier_blessing_one_summon_army:OnCreated()
    if IsServer() then
        self:StartIntervalThink(3.0)
        self.spawn_timer = 0
    end
end

function modifier_blessing_one_summon_army:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() or not parent:IsAlive() then return end

    -- Проверяем подконтрольных существ
    local team = parent:GetTeamNumber()
    local pID = parent:GetPlayerOwnerID()
    local units = FindUnitsInRadius(
        team,
        parent:GetAbsOrigin(),
        nil,
        FIND_UNITS_EVERYWHERE,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_ALL,
        0,
        FIND_ANY_ORDER,
        false
    )

    local has_summons = false
    for _, u in pairs(units) do
        if u ~= parent and u:GetPlayerOwnerID() == pID and not u:IsRealHero() and not u:IsBuilding() and not u:IsCourier() then
            has_summons = true
            if not u:HasModifier("modifier_blessing_summon_buff") then
                u:AddNewModifier(parent, nil, "modifier_blessing_summon_buff", {})
            end
            local bMod = u:FindModifierByName("modifier_blessing_summon_buff")
            if bMod then
                bMod:SetStackCount(self:GetStackCount())
            end
        end
    end

    -- Автоспавн защитника каждые 30 сек если нет живого защитника
    self.spawn_timer = (self.spawn_timer or 0) + 3.0
    if not has_summons and self.spawn_timer >= 30.0 then
        self.spawn_timer = 0
        local unitName = (self:GetStackCount() >= 2) and "npc_dota_warlock_golem_3" or "npc_dota_warlock_golem_1"
        local golem = CreateUnitByName(unitName, parent:GetAbsOrigin() + RandomVector(150), true, parent, parent, team)
        if golem then
            golem:SetControllableByPlayer(pID, true)
            golem:SetOwner(parent)
            golem:AddNewModifier(parent, nil, "modifier_kill", { duration = 40.0 })
            golem:AddNewModifier(parent, nil, "modifier_blessing_summon_buff", {})
            local bMod = golem:FindModifierByName("modifier_blessing_summon_buff")
            if bMod then
                bMod:SetStackCount(self:GetStackCount())
            end
        end
    end
end

--------------------------------------------------------------------------------
-- Buff for summons
--------------------------------------------------------------------------------
modifier_blessing_summon_buff = class({})

function modifier_blessing_summon_buff:IsHidden() return false end
function modifier_blessing_summon_buff:IsPurgable() return false end
function modifier_blessing_summon_buff:GetTexture() return "lone_druid_spirit_bear" end

function modifier_blessing_summon_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_blessing_summon_buff:GetModifierBaseDamageOutgoing_Percentage()
    return (self:GetStackCount() >= 2) and 120 or 60
end

function modifier_blessing_summon_buff:GetModifierExtraHealthBonus()
    return (self:GetStackCount() >= 2) and 1500 or 600
end

function modifier_blessing_summon_buff:GetModifierAttackSpeedBonus_Constant()
    return (self:GetStackCount() >= 2) and 70 or 30
end

function modifier_blessing_summon_buff:GetModifierMoveSpeedBonus_Constant()
    return (self:GetStackCount() >= 2) and 60 or 40
end

function modifier_blessing_summon_buff:OnAttackLanded(keys)
    if not IsServer() then return end
    if self:GetStackCount() < 2 then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    local target = keys.target
    if not target or target:IsNull() or not target:IsAlive() then return end

    if RollPercentage(20) and not target:IsMagicImmune() then
        target:AddNewModifier(parent, nil, "modifier_stunned", { duration = 0.6 })
    end
end
