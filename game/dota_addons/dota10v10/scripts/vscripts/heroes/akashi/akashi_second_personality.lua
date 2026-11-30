LinkLuaModifier("modifier_akashi_second_personality", "heroes/akashi/akashi_second_personality.lua", LUA_MODIFIER_MOTION_NONE)

local function SwapAkashiStance(caster, to_second_personality)
    local abilities = {
        {"akashi_zugzwang", "ankle_breaker"},
        {"perfect_pass", "emperors_territory"},
        {"perfect_rhythmic_play", "emperors_authority"},
        {"akashi_second_personality", "akashi_first_personality"}
    }

    for _, pair in ipairs(abilities) do
        local base_ab_name = pair[1]
        local alter_ab_name = pair[2]

        local base_ab = caster:FindAbilityByName(base_ab_name)
        local alter_ab = caster:FindAbilityByName(alter_ab_name)

        if not alter_ab and base_ab then
            alter_ab = caster:AddAbility(alter_ab_name)
            alter_ab:SetHidden(true)
        end
        if not base_ab and alter_ab then
            base_ab = caster:AddAbility(base_ab_name)
            base_ab:SetHidden(true)
        end

        if base_ab and alter_ab then
            if to_second_personality then
                alter_ab:SetLevel(base_ab:GetLevel())
                caster:SwapAbilities(base_ab_name, alter_ab_name, false, true)
            else
                base_ab:SetLevel(alter_ab:GetLevel())
                caster:SwapAbilities(base_ab_name, alter_ab_name, true, false)
            end
        end
    end
end

--------------------------------------------------------------------------------
akashi_second_personality = class({})

function akashi_second_personality:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(6, self:GetLevel()) 
    end
end

function akashi_second_personality:Precache(ctx)
    PrecacheResource("soundfile", "soundevents/akashi_5.vsndevts", ctx)
    PrecacheResource("soundfile", "soundevents/akashi_6.vsndevts", ctx)
end


function akashi_second_personality:OnSpellStart()
    local caster = self:GetCaster()
    caster:EmitSound("akashi_5")

    caster:AddNewModifier(caster, self, "modifier_akashi_second_personality", {})
    SwapAkashiStance(caster, true)
end

function akashi_second_personality:CastFilterResult()
    if self:GetCaster():HasModifier("modifier_akashi_zone_flow_active") then 
        return UF_FAIL_CUSTOM 
    end
    return UF_SUCCESS
end

function akashi_second_personality:GetCustomCastError() return "Нельзя сменить личность в Зоне" end

--------------------------------------------------------------------------------
akashi_first_personality = class({})

function akashi_first_personality:OnSpellStart()
    local caster = self:GetCaster()
    caster:EmitSound("akashi_6")

    caster:RemoveModifierByName("modifier_akashi_second_personality")
    SwapAkashiStance(caster, false)
end

function akashi_first_personality:CastFilterResult()
    if self:GetCaster():HasModifier("modifier_akashi_zone_flow_active") or self:GetCaster():HasModifier("modifier_kise_zone") then 
        return UF_FAIL_CUSTOM 
    end
    return UF_SUCCESS
end

function akashi_first_personality:GetCustomCastError() return "Нельзя сменить личность в Зоне" end

--------------------------------------------------------------------------------
modifier_akashi_second_personality = class({})

function modifier_akashi_second_personality:IsHidden() return false end
function modifier_akashi_second_personality:IsPurgable() return false end
function modifier_akashi_second_personality:RemoveOnDeath() return false end