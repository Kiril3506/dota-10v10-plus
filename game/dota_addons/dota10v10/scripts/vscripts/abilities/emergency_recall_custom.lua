emergency_recall_custom = class({})
LinkLuaModifier("modifier_emergency_recall_passive", "abilities/emergency_recall_custom.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_emergency_recall_target_cd", "abilities/emergency_recall_custom.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_emergency_recall_save_logic", "abilities/emergency_recall_custom.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_emergency_recall_talent_buff", "abilities/emergency_recall_custom.lua", LUA_MODIFIER_MOTION_NONE)

function emergency_recall_custom:GetIntrinsicModifierName()
    return "modifier_emergency_recall_passive"
end

modifier_emergency_recall_passive = class({})
function modifier_emergency_recall_passive:IsHidden() return true end

function modifier_emergency_recall_passive:OnCreated()
    if IsServer() then self:StartIntervalThink(0.1) end
end

function modifier_emergency_recall_passive:OnIntervalThink()
    local caster = self:GetParent()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() or ability:GetLevel() <= 0 or not ability:IsCooldownReady() then return end

    local allies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, 2000, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, ally in pairs(allies) do
        if ally ~= caster and (ally:HasModifier("modifier_wisp_tether_haste") or ally:HasModifier("modifier_wisp_tether")) then
            if not ally:HasModifier("modifier_emergency_recall_target_cd") then
                ally:AddNewModifier(caster, ability, "modifier_emergency_recall_save_logic", {duration = 0.2})
            end
        end
    end
end

modifier_emergency_recall_save_logic = class({})
function modifier_emergency_recall_save_logic:IsHidden() return true end
function modifier_emergency_recall_save_logic:DeclareFunctions()
    return { MODIFIER_PROPERTY_MIN_HEALTH, MODIFIER_EVENT_ON_TAKEDAMAGE }
end

function modifier_emergency_recall_save_logic:GetMinHealth() return 1 end

function modifier_emergency_recall_save_logic:OnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    
    local target = self:GetParent()
    local caster = self:GetCaster()
    local ability = self:GetAbility()

    if target:GetHealth() <= 1 and caster:IsAlive() and ability:IsCooldownReady() then
        
        FindClearSpaceForUnit(target, caster:GetAbsOrigin(), true)
        
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_wisp/wisp_relocate_teleport.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
        ParticleManager:ReleaseParticleIndex(pfx)

        local hp_before = caster:GetHealth()
        local cost_pct = ability:GetSpecialValueFor("save_hp_cost_pct")
        local hp_to_lose = hp_before * (cost_pct / 100)
        
        caster:ModifyHealth(hp_before - hp_to_lose, ability, true, 0)
        target:Heal(hp_to_lose, ability)

        -- Логика таланта 25 уровня
        -- Укажи здесь точное техническое имя своего таланта
        local talent = caster:FindAbilityByName("special_bonus_unique_wisp_emergency_recall_buff")
        if talent and talent:GetLevel() > 0 then
            target:AddNewModifier(caster, ability, "modifier_emergency_recall_talent_buff", {duration = ability:GetSpecialValueFor("talent_buff_duration")})
        end

        target:AddNewModifier(caster, ability, "modifier_emergency_recall_target_cd", {duration = ability:GetSpecialValueFor("target_cooldown")})
        ability:StartCooldown(ability:GetSpecialValueFor("ability_cooldown"))
        
        -- ПРИНУДИТЕЛЬНЫЙ КД НА ТИЗЕР
        local tether = caster:FindAbilityByName("wisp_tether")
        if tether then
            tether:StartCooldown(tether:GetCooldown(tether:GetLevel()))
        end

        caster:RemoveModifierByName("modifier_wisp_tether")
        target:RemoveModifierByName("modifier_emergency_recall_save_logic")
        
        caster:EmitSound("Hero_Wisp.Relocate.End")
        target:EmitSound("Hero_Wisp.Relocate.End")
    end
end

-- Модификатор баффа от таланта
modifier_emergency_recall_talent_buff = class({})
function modifier_emergency_recall_talent_buff:IsHidden() return false end
function modifier_emergency_recall_talent_buff:IsPurgable() return true end

function modifier_emergency_recall_talent_buff:OnCreated()
    self.heal_amp = self:GetAbility():GetSpecialValueFor("talent_heal_amp")
end

function modifier_emergency_recall_talent_buff:DeclareFunctions()
    return { MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE }
end

function modifier_emergency_recall_talent_buff:GetModifierHPRegenAmplify_Percentage()
    return self.heal_amp
end

modifier_emergency_recall_target_cd = class({})
function modifier_emergency_recall_target_cd:IsDebuff() return true end
function modifier_emergency_recall_target_cd:IsPurgable() return false end