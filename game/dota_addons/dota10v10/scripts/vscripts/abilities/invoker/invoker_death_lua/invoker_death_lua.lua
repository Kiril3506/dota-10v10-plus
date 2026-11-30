LinkLuaModifier("modifier_invoker_death_lua", "abilities/invoker/invoker_death_lua/invoker_death_lua.lua", LUA_MODIFIER_MOTION_NONE)

invoker_death_lua = class({})

function invoker_death_lua:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_dazzle/dazzle_shallow_grave.vpcf", context)
end

function invoker_death_lua:OnSpellStart()
    local caster = self:GetCaster()
    local wex_ability = caster:FindAbilityByName("invoker_wex_lua")
    local wexlevel = 1
    
    if wex_ability then
        wexlevel = wex_ability:GetLevel()
    end
    
    local level_index = math.max(0, wexlevel - 1)
    local duration = self:GetLevelSpecialValueFor("duration", level_index)

    caster:AddNewModifier(caster, self, "modifier_invoker_death_lua", { duration = duration })
    caster:EmitSound("Hero_Dazzle.Shallow_Grave")
end

--------------------------------------------------------------------------------

modifier_invoker_death_lua = class({})

function modifier_invoker_death_lua:IsHidden() return false end
function modifier_invoker_death_lua:IsPurgable() return false end
function modifier_invoker_death_lua:GetTexture() return "invoker_death" end

function modifier_invoker_death_lua:OnCreated(kv)
    if not IsServer() then return end

    local pfx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_dazzle/dazzle_shallow_grave.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent()
    )
    
    ParticleManager:SetParticleControlEnt(
        pfx,
        0,
        self:GetParent(),
        PATTACH_ABSORIGIN_FOLLOW,
        "attach_hitloc",
        self:GetParent():GetAbsOrigin(),
        true
    )

    self:AddParticle(pfx, false, false, -1, false, false)
end

function modifier_invoker_death_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MIN_HEALTH,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
    }
end

-- Не даем здоровью упасть ниже 1
function modifier_invoker_death_lua:GetMinHealth(params)
    -- Если урон наносит Culling Blade Акса — минимальное здоровье НЕ работает (дает убить)
    if params and params.inflictor and params.inflictor:GetAbilityName() == "axe_culling_blade" then
        return 0
    end
    return 1
end

function modifier_invoker_death_lua:GetModifierIncomingDamage_Percentage(params)
    if not IsServer() then return end

    if params.inflictor and params.inflictor:GetAbilityName() == "axe_culling_blade" then
        return 0
    end

    local parent = self:GetParent()
    if params.damage >= parent:GetHealth() then
        if params.inflictor and params.inflictor:GetAbilityName() == "axe_culling_blade" then
            parent:SetHealth(0)
        else
            parent:SetHealth(1)
        end
        return -100
    end

    return 0
end