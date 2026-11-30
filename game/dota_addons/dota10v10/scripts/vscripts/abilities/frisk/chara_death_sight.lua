chara_death_sight = class({})
LinkLuaModifier("modifier_chara_death_sight", "abilities/frisk/chara_death_sight.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_chara_death_sight_debuff", "abilities/frisk/chara_death_sight.lua", LUA_MODIFIER_MOTION_NONE)

function chara_death_sight:GetIntrinsicModifierName()
    return "modifier_chara_death_sight"
end

if IsServer() then
    function chara_death_sight:OnHeroCalculateStatBonus()
        local caster = self:GetCaster()
        if not caster or caster:IsNull() then return end

        if caster:HasModifier("modifier_item_aghanims_shard") and not caster:HasModifier("modifier_frisk_neutral_hidden") then
            if self:GetLevel() < 1 then self:SetLevel(1) end
        else
            if self:GetLevel() > 0 then self:SetLevel(0) end
        end
    end
end

--------------------------------------------------------------------------------
-- ПАССИВНЫЙ МОДИФИКАТОР ЧАРЫ
modifier_chara_death_sight = class({})

function modifier_chara_death_sight:IsHidden() return true end
function modifier_chara_death_sight:IsPurgable() return false end

function modifier_chara_death_sight:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_chara_death_sight:OnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end

    -- Накладываем на врага дебафф
    params.target:AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_chara_death_sight_debuff", { duration = 5.0 })
end

function modifier_chara_death_sight:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.5)
end

function modifier_chara_death_sight:OnIntervalThink()
    local parent = self:GetParent()
    local ability = self:GetAbility()

    -- Если нет Шарда или уровня — ничего не делаем
    if not parent:HasModifier("modifier_item_aghanims_shard") or ability:GetLevel() < 1 then 
        return 
    end

    local enemies = FindUnitsInRadius(
        parent:GetTeamNumber(), 
        parent:GetAbsOrigin(), 
        nil, 
        -1, 
        DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HERO, 
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 
        0, 
        false
    )
    
    local threshold = ability:GetSpecialValueFor("low_hp_threshold")

    for _, enemy in pairs(enemies) do
        if enemy:GetHealthPercent() <= threshold then
            AddFOWViewer(parent:GetTeamNumber(), enemy:GetAbsOrigin(), 100, 0.6, false)
        end
    end
end

modifier_chara_death_sight_debuff = class({})

function modifier_chara_death_sight_debuff:IsHidden() return false end
function modifier_chara_death_sight_debuff:IsDebuff() return true end
function modifier_chara_death_sight_debuff:IsPurgable() return true end

function modifier_chara_death_sight_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS }
end

function modifier_chara_death_sight_debuff:GetModifierPhysicalArmorBonus()
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then 
        return 0 
    end

    if not caster:HasModifier("modifier_genocide") then
        return 0
    end
    
    local stacks = self:GetStackCount()
    if genocide_mod and not genocide_mod:IsNull() then
        stacks = genocide_mod:GetStackCount()
    end
    if stacks > 0 then
        stacks = 2
    end

    return stacks * 1
end

function modifier_chara_death_sight_debuff:GetTexture()
    return "chara_death_sight"
end