LinkLuaModifier( "modifier_ability_fort_ray", "abilities/ability_fort_ray.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_fort_ray_moving", "abilities/ability_fort_ray.lua", LUA_MODIFIER_MOTION_NONE )

ability_fort_ray = class({})

-- function ability_fort_ray:GetCooldown()
--     return 10
-- end

function ability_fort_ray:Spawn()
    if not IsServer() then return end
    self:SetHidden(true)
    self:SetLevel(1)
    local ents = Entities:FindAllByClassname("npc_dota_fort")
    for _,ent in pairs(ents) do
        if ent:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
            Timers:CreateTimer(FrameTime(),function()
                if not ent:IsInvulnerable() then
                    self:SetHidden(false)
                    return
                end
                return FrameTime()
            end)
        end
    end
end

function ability_fort_ray:OnSpellStart()
    local fort
    local ents = Entities:FindAllByClassname("npc_dota_fort")
    for _,ent in pairs(ents) do
        if ent:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
            fort = ent
            break
        end
    end

    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), fort:GetAbsOrigin(), nil, 700, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,target in pairs(units) do
        local thinker = CreateModifierThinker(fort, self, "modifier_ability_fort_ray", {duration = 5}, target:GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
        thinker:AddNewModifier(self:GetCaster(), self, "modifier_ability_fort_ray_moving", {})
    end
end

modifier_ability_fort_ray = class({})
--Classifications template
function modifier_ability_fort_ray:IsHidden()
    return true
end

function modifier_ability_fort_ray:IsDebuff()
    return false
end

function modifier_ability_fort_ray:IsPurgable()
    return false
end

function modifier_ability_fort_ray:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_ability_fort_ray:IsStunDebuff()
    return false
end

function modifier_ability_fort_ray:RemoveOnDeath()
    return true
end

function modifier_ability_fort_ray:DestroyOnExpire()
    return true
end

function modifier_ability_fort_ray:OnCreated()
    if not IsServer() then
        return
    end
    local pcf = ParticleManager:CreateParticle("particles/creatures/aghanim/staff_beam.vpcf", PATTACH_CUSTOMORIGIN, nil)
    ParticleManager:SetParticleControl(pcf, 0, self:GetCaster():GetAbsOrigin() + Vector(0,0,200))
    -- ParticleManager:SetParticleControlEnt(pcf, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,100), true)
    ParticleManager:SetParticleControlEnt(pcf, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
    self:AddParticle(pcf, false, false, -1, false, false)
    self:StartIntervalThink(0.2)
end
    
function modifier_ability_fort_ray:OnIntervalThink()
    local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, 300, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, unit in pairs(units) do
        ApplyDamage({
            victim = unit,
            attacker = self:GetCaster(),
            damage = (unit:GetMaxHealth() * 0.05 + 40) / 5,
            damage_type = DAMAGE_TYPE_MAGICAL,
            damage_flags = 0,
            ability = self:GetAbility()
        })
    end
end

function modifier_ability_fort_ray:OnDestroy()
    if not IsServer() then
        return
    end
    UTIL_Remove(self:GetParent())
end

modifier_ability_fort_ray_moving = class({})
--Classifications template
function modifier_ability_fort_ray_moving:IsHidden()
    return true
end

function modifier_ability_fort_ray_moving:IsDebuff()
    return false
end

function modifier_ability_fort_ray_moving:IsPurgable()
    return false
end

function modifier_ability_fort_ray_moving:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_ability_fort_ray_moving:IsStunDebuff()
    return false
end

function modifier_ability_fort_ray_moving:RemoveOnDeath()
    return true
end

function modifier_ability_fort_ray_moving:DestroyOnExpire()
    return true
end

function modifier_ability_fort_ray_moving:OnCreated()
    if not IsServer() then
        return
    end
    self:StartIntervalThink(0.01)
end
    
function modifier_ability_fort_ray_moving:OnIntervalThink()
    local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, 1200, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST , false)
    if units[1] then
        local direction = (units[1]:GetAbsOrigin() - self:GetParent():GetAbsOrigin())
        direction.z = 0
        direction = direction:Normalized() * 3
        self:GetParent():SetAbsOrigin(self:GetParent():GetAbsOrigin()+direction)
    end
end