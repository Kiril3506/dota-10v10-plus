-- modifier_blessing_elemental_trinity.lua
LinkLuaModifier("modifier_blessing_elemental_fire", "modifiers/blessings/modifier_blessing_elemental_trinity.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_blessing_elemental_ice", "modifiers/blessings/modifier_blessing_elemental_trinity.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_blessing_elemental_freeze", "modifiers/blessings/modifier_blessing_elemental_trinity.lua", LUA_MODIFIER_MOTION_NONE)

modifier_blessing_elemental_trinity = class({})

function modifier_blessing_elemental_trinity:IsHidden() return false end
function modifier_blessing_elemental_trinity:IsPurgable() return false end
function modifier_blessing_elemental_trinity:RemoveOnDeath() return false end
function modifier_blessing_elemental_trinity:IsPermanent() return true end
function modifier_blessing_elemental_trinity:GetTexture() return "brewmaster_primal_split" end

function modifier_blessing_elemental_trinity:OnCreated()
    self.current_element = 1 -- 1: Fire, 2: Ice, 3: Lightning
    self.freeze_cooldowns = {}
end

function modifier_blessing_elemental_trinity:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_blessing_elemental_trinity:OnAttackLanded(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    local target = keys.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() then return end

    if self:GetStackCount() >= 2 then
        -- Т2: Срабатывают сразу ВСЕ 3 стихии!
        self:ApplyFire(target, 2)
        self:ApplyIce(target, 2)
        self:ApplyLightning(target, 2)
    else
        -- Т1: Стихии чередуются
        if self.current_element == 1 then
            self:ApplyFire(target, 1)
            self.current_element = 2
        elseif self.current_element == 2 then
            self:ApplyIce(target, 1)
            self.current_element = 3
        else
            self:ApplyLightning(target, 1)
            self.current_element = 1
        end
    end
end

function modifier_blessing_elemental_trinity:ApplyFire(target, tier)
    local parent = self:GetParent()
    target:AddNewModifier(parent, nil, "modifier_blessing_elemental_fire", { duration = 4.0, tier = tier })
end

function modifier_blessing_elemental_trinity:ApplyIce(target, tier)
    local parent = self:GetParent()
    if tier >= 2 then
        local now = GameRules:GetGameTime()
        local entIdx = target:GetEntityIndex()
        if not self.freeze_cooldowns[entIdx] or (now - self.freeze_cooldowns[entIdx]) >= 4.0 then
            self.freeze_cooldowns[entIdx] = now
            target:AddNewModifier(parent, nil, "modifier_blessing_elemental_freeze", { duration = 0.8 })
        end
    else
        target:AddNewModifier(parent, nil, "modifier_blessing_elemental_ice", { duration = 3.0 })
    end
end

function modifier_blessing_elemental_trinity:ApplyLightning(target, tier)
    local parent = self:GetParent()
    local max_targets = (tier >= 2) and 5 or 3
    local damage = (tier >= 2) and 300 or 150
    local ministun = (tier >= 2)

    local hit = {}
    local current = target

    for i = 1, max_targets do
        if not current or current:IsNull() or not current:IsAlive() then break end
        hit[current] = true

        ApplyDamage({
            victim = current,
            attacker = parent,
            damage = damage,
            damage_type = DAMAGE_TYPE_MAGICAL
        })

        if ministun then
            current:AddNewModifier(parent, nil, "modifier_stunned", { duration = 0.2 })
        end

        local pfx = ParticleManager:CreateParticle("particles/items_fx/chain_lightning.vpcf", PATTACH_ABSORIGIN_FOLLOW, current)
        ParticleManager:ReleaseParticleIndex(pfx)

        -- Ищем следующую цель
        local next_target = nil
        local enemies = FindUnitsInRadius(
            parent:GetTeamNumber(),
            current:GetAbsOrigin(),
            nil,
            500,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            0,
            FIND_CLOSEST,
            false
        )
        for _, e in pairs(enemies) do
            if not hit[e] and e:IsAlive() then
                next_target = e
                break
            end
        end
        current = next_target
    end
end

--------------------------------------------------------------------------------
-- Fire DoT
--------------------------------------------------------------------------------
modifier_blessing_elemental_fire = class({})

function modifier_blessing_elemental_fire:IsHidden() return false end
function modifier_blessing_elemental_fire:IsDebuff() return true end
function modifier_blessing_elemental_fire:GetTexture() return "brewmaster_fire_permanent_immolation" end

function modifier_blessing_elemental_fire:OnCreated(kv)
    if IsServer() then
        self.tier = (kv and kv.tier) or 1
        self:StartIntervalThink(1.0)
    end
end

function modifier_blessing_elemental_fire:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()
    if not parent or parent:IsNull() or not parent:IsAlive() then return end
    if not caster or caster:IsNull() then return end

    local damage = 40
    if self.tier >= 2 then
        damage = parent:GetMaxHealth() * 0.06
    end

    ApplyDamage({
        victim = parent,
        attacker = caster,
        damage = damage,
        damage_type = DAMAGE_TYPE_MAGICAL
    })
end

--------------------------------------------------------------------------------
-- Ice Slow
--------------------------------------------------------------------------------
modifier_blessing_elemental_ice = class({})

function modifier_blessing_elemental_ice:IsHidden() return false end
function modifier_blessing_elemental_ice:IsDebuff() return true end
function modifier_blessing_elemental_ice:GetTexture() return "crystal_maiden_frostbite" end

function modifier_blessing_elemental_ice:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_blessing_elemental_ice:GetModifierMoveSpeedBonus_Percentage()
    return -35
end

--------------------------------------------------------------------------------
-- Ice Freeze (Stun)
--------------------------------------------------------------------------------
modifier_blessing_elemental_freeze = class({})

function modifier_blessing_elemental_freeze:IsHidden() return false end
function modifier_blessing_elemental_freeze:IsDebuff() return true end
function modifier_blessing_elemental_freeze:GetTexture() return "ancient_apparition_cold_feet" end

function modifier_blessing_elemental_freeze:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_FROZEN] = true
    }
end
