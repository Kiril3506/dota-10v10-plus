largo_amphibian_rhapsody_custom = class({})
LinkLuaModifier("modifier_largo_performance_custom", "heroes/largo/largo_amphibian_rhapsody_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_largo_groove_stack", "heroes/largo/largo_amphibian_rhapsody_custom", LUA_MODIFIER_MOTION_NONE)

function largo_amphibian_rhapsody_custom:OnToggle()
    local caster = self:GetCaster()
    if self:GetToggleState() then
        caster:AddNewModifier(caster, self, "modifier_largo_performance_custom", {})
    else
        caster:RemoveModifierByName("modifier_largo_performance_custom")
    end
end

modifier_largo_performance_custom = class({})

function modifier_largo_performance_custom:IsPurgable() return false end
function modifier_largo_performance_custom:IsHidden() return false end

function modifier_largo_performance_custom:OnCreated()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    
    self.main_abilities = {}
    self.sub_abilities = {"largo_string_damage", "largo_string_slow", "largo_string_sustain"}

    for i = 0, 5 do
        local ab = caster:GetAbilityByIndex(i)
        if ab and ab:GetAbilityName() ~= "largo_amphibian_rhapsody_custom" then
            table.insert(self.main_abilities, ab:GetAbilityName())
        end
    end

    for _, sub_name in pairs(self.sub_abilities) do
        local sub_ability = caster:FindAbilityByName(sub_name)
        if not sub_ability then sub_ability = caster:AddAbility(sub_name) end
        sub_ability:SetLevel(ability:GetLevel())
        sub_ability:SetHidden(false)
    end

    caster:SwapAbilities(self.main_abilities[1], "largo_string_damage", false, true)
    caster:SwapAbilities(self.main_abilities[2], "largo_string_slow", false, true)
    caster:SwapAbilities(self.main_abilities[3], "largo_string_sustain", false, true)

    local bpm = ability:GetSpecialValueFor("rhythm_bpm")
    self.beat_interval = 60 / bpm
    self.next_beat_time = GameRules:GetGameTime() + self.beat_interval
    self:StartIntervalThink(0.01)

    self.aura_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_largo/largo_amphibian_rhapsody_aoe.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(self.aura_pfx, 1, Vector(ability:GetSpecialValueFor("radius"), 1, 1))

    self.ui_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_largo/largo_amphibian_rhapsody_ui.vpcf", PATTACH_OVERHEAD_FOLLOW, caster)
    ParticleManager:SetParticleControl(self.ui_pfx, 1, Vector(self.beat_interval, 0, 0))
end

function modifier_largo_performance_custom:OnIntervalThink()
    local time = GameRules:GetGameTime()
    if time >= self.next_beat_time then
        self.next_beat_time = self.next_beat_time + self.beat_interval
        self:GetCaster():EmitSound("Hero_Largo.Rhythm.Beat")
    end
end

function modifier_largo_performance_custom:CheckRhythm()
    local grace = self:GetAbility():GetSpecialValueFor("rhythm_grace_period")
    local time = GameRules:GetGameTime()
    return (math.abs(time - self.next_beat_time) <= grace or math.abs(time - (self.next_beat_time - self.beat_interval)) <= grace)
end

function modifier_largo_performance_custom:OnDestroy()
    if not IsServer() then return end
    local caster = self:GetCaster()
    caster:SwapAbilities(self.main_abilities[1], "largo_string_damage", true, false)
    caster:SwapAbilities(self.main_abilities[2], "largo_string_slow", true, false)
    caster:SwapAbilities(self.main_abilities[3], "largo_string_sustain", true, false)
    
    for _, sub_name in pairs(self.sub_abilities) do
        local sub = caster:FindAbilityByName(sub_name)
        if sub then sub:SetHidden(true) end
    end
    
    if self.aura_pfx then ParticleManager:DestroyParticle(self.aura_pfx, false) end
    if self.ui_pfx then ParticleManager:DestroyParticle(self.ui_pfx, false) end
    caster:RemoveModifierByName("modifier_largo_groove_stack")
end

function modifier_largo_performance_custom:CheckState()
    return {[MODIFIER_STATE_DISARMED] = true}
end

modifier_largo_groove_stack = class({})
function modifier_largo_groove_stack:IsHidden() return false end
function modifier_largo_groove_stack:DeclareFunctions() return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS, MODIFIER_PROPERTY_MANACOST_PERCENTAGE_STACKING} end
function modifier_largo_groove_stack:GetModifierPhysicalArmorBonus() return self:GetAbility():GetSpecialValueFor("armor_per_stack") * self:GetStackCount() end
function modifier_largo_groove_stack:GetModifierManaCostPercentageStacking() return self:GetAbility():GetSpecialValueFor("song_cost_reduction_per_stack") * self:GetStackCount() end

largo_string_base = class({})
function largo_string_base:OnSpellStart()
    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_largo_performance_custom")
    if not mod then return end
    
    local is_hit = mod:CheckRhythm()
    local feedback_pfx = is_hit and "particles/units/heroes/hero_largo/largo_amphibian_rhapsody_ui_background_feedback_perfect.vpcf" or "particles/units/heroes/hero_largo/largo_amphibian_rhapsody_ui_background_feedback_miss.vpcf"
    
    local pfx = ParticleManager:CreateParticle(feedback_pfx, PATTACH_OVERHEAD_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(pfx)

    if is_hit then
        caster:EmitSound("Hero_Largo.Rhythm.Hit")
        self:ApplyStringEffect()
        local groove = caster:FindModifierByName("modifier_largo_groove_stack") or caster:AddNewModifier(caster, caster:FindAbilityByName("largo_amphibian_rhapsody_custom"), "modifier_largo_groove_stack", {duration = 5})
        if groove and groove:GetStackCount() < 5 then groove:IncrementStackCount() end
    else
        caster:EmitSound("Hero_Largo.Rhythm.Miss")
        local groove = caster:FindModifierByName("modifier_largo_groove_stack")
        if groove then if groove:GetStackCount() > 1 then groove:DecrementStackCount() else groove:Destroy() end end
    end
end

function largo_string_base:ApplyStringEffect()
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")
    local units = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
    
    local burst_pfx = ParticleManager:CreateParticle(self:GetBurstParticle(), PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(burst_pfx, 1, Vector(radius, 0, 0))
    ParticleManager:ReleaseParticleIndex(burst_pfx)

    for _, unit in pairs(units) do
        unit:AddNewModifier(caster, self, self:GetDebuffName(), {duration = self:GetSpecialValueFor("debuff_duration")})
        if caster:HasScepter() then
            local dmg = 50 + (10 * (caster:GetModifierStackCount("modifier_largo_groove_stack", caster)))
            ApplyDamage({victim = unit, attacker = caster, damage = dmg, damage_type = DAMAGE_TYPE_MAGICAL, ability = self})
        end
    end
end

largo_string_damage = class(largo_string_base)
LinkLuaModifier("modifier_largo_string_damage", "heroes/largo/largo_amphibian_rhapsody_custom", LUA_MODIFIER_MOTION_NONE)
function largo_string_damage:GetDebuffName() return "modifier_largo_string_damage" end
function largo_string_damage:GetBurstParticle() return "particles/units/heroes/hero_largo/largo_amphibian_rhapsody_fightsong_buff.vpcf" end

largo_string_slow = class(largo_string_base)
LinkLuaModifier("modifier_largo_string_slow", "heroes/largo/largo_amphibian_rhapsody_custom", LUA_MODIFIER_MOTION_NONE)
function largo_string_slow:GetDebuffName() return "modifier_largo_string_slow" end
function largo_string_slow:GetBurstParticle() return "particles/units/heroes/hero_largo/largo_amphibian_rhapsody_doubletime_buff.vpcf" end

largo_string_sustain = class(largo_string_base)
LinkLuaModifier("modifier_largo_string_sustain", "heroes/largo/largo_amphibian_rhapsody_custom", LUA_MODIFIER_MOTION_NONE)
function largo_string_sustain:GetDebuffName() return "modifier_largo_string_sustain" end
function largo_string_sustain:GetBurstParticle() return "particles/units/heroes/hero_largo/largo_amphibian_rhapsody_heal.vpcf" end

modifier_largo_string_damage = class({})
function modifier_largo_string_damage:IsDebuff() return true end
function modifier_largo_string_damage:DeclareFunctions() return {MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE, MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE} end
function modifier_largo_string_damage:GetModifierDamageOutgoing_Percentage() 
    local v = self:GetAbility():GetSpecialValueFor("damage_reduction_pct")
    return (self:GetCaster():HasModifier("special_bonus_unique_largo_7") and -v*1.35 or -v)
end
function modifier_largo_string_damage:GetModifierSpellAmplify_Percentage() 
    local v = self:GetAbility():GetSpecialValueFor("magic_damage_reduction_pct")
    return (self:GetCaster():HasModifier("special_bonus_unique_largo_7") and -v*1.35 or -v)
end

modifier_largo_string_slow = class({})
function modifier_largo_string_slow:IsDebuff() return true end
function modifier_largo_string_slow:DeclareFunctions() return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE, MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING} end
function modifier_largo_string_slow:GetModifierMoveSpeedBonus_Percentage()
    local v = self:GetAbility():GetSpecialValueFor("movespeed_slow_pct")
    return (self:GetCaster():HasModifier("special_bonus_unique_largo_7") and -v*1.35 or -v)
end
function modifier_largo_string_slow:GetModifierStatusResistanceStacking()
    local v = self:GetAbility():GetSpecialValueFor("status_resistance_reduction_pct")
    return (self:GetCaster():HasModifier("special_bonus_unique_largo_7") and -v*1.35 or -v)
end

modifier_largo_string_sustain = class({})
function modifier_largo_string_sustain:IsDebuff() return true end
function modifier_largo_string_sustain:DeclareFunctions() return {MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET, MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE} end
function modifier_largo_string_sustain:GetModifierHealAmplify_PercentageTarget()
    local v = self:GetAbility():GetSpecialValueFor("heal_reduction_pct")
    return (self:GetCaster():HasModifier("special_bonus_unique_largo_7") and -v*1.35 or -v)
end
function modifier_largo_string_sustain:GetModifierLifestealAmplify_Percentage()
    local v = self:GetAbility():GetSpecialValueFor("lifesteal_reduction_pct")
    return (self:GetCaster():HasModifier("special_bonus_unique_largo_7") and -v*1.35 or -v)
end