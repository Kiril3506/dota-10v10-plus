local function GetTalentMultiplier(caster)
    local talent = caster:FindAbilityByName("special_bonus_unique_largo_7")
    if talent and talent:GetLevel() > 0 then
        return 1.35
    end
    return 1.0
end

local function ApplySongLogic(self_ability)
    local caster = self_ability:GetCaster()
    local ability_name = self_ability:GetName()
    local modifier_perf = caster:FindModifierByName("modifier_largo_performance")
    local ult = caster:FindAbilityByName("largo_amphibian_rhapsody")
    
    if modifier_perf then
        modifier_perf:IncrementStackCount()
    end

    local radius = self_ability:GetAbilityValue("radius")
    local duration = self_ability:GetAbilityValue("duration")
    
    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(enemies) do
        if ability_name == "largo_song_fight_song" then
            enemy:AddNewModifier(caster, self_ability, "modifier_largo_song_damage_debuff", {duration = duration})
        elseif ability_name == "largo_song_double_time" then
            enemy:AddNewModifier(caster, self_ability, "modifier_largo_song_slow_debuff", {duration = duration})
        elseif ability_name == "largo_song_good_vibrations" then
            enemy:AddNewModifier(caster, self_ability, "modifier_largo_song_heal_debuff", {duration = duration})
        end
    end

    if caster:HasScepter() and ult then
        local last_cast_time = caster.largo_song_last_time or 0
        local current_time = GameRules:GetGameTime()
        local window = ult:GetAbilityValue("chord_window")

        if (current_time - last_cast_time) <= window then
            local groove_count = modifier_perf and modifier_perf:GetStackCount() or 0
            local damage = ult:GetAbilityValue("scepter_base_damage") + (groove_count * ult:GetAbilityValue("scepter_damage_per_stack"))
            
            local damage_table = {
                attacker = caster,
                damage = damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = ult
            }

            for _, enemy in pairs(enemies) do
                damage_table.victim = enemy
                ApplyDamage(damage_table)
            end
            
            local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_emp_explode.vpcf", PATTACH_ABSORIGIN, caster)
            ParticleManager:ReleaseParticleIndex(particle)
        end
        caster.largo_song_last_time = current_time
    end
end

largo_song_fight_song = class({})
largo_song_double_time = class({})
largo_song_good_vibrations = class({})

function largo_song_fight_song:OnSpellStart() ApplySongLogic(self) end
function largo_song_double_time:OnSpellStart() ApplySongLogic(self) end
function largo_song_good_vibrations:OnSpellStart() ApplySongLogic(self) end

LinkLuaModifier("modifier_largo_song_damage_debuff", "heroes/hero_largo/largo_songs", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_largo_song_slow_debuff", "heroes/hero_largo/largo_songs", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_largo_song_heal_debuff", "heroes/hero_largo/largo_songs", LUA_MODIFIER_MOTION_NONE)

modifier_largo_song_damage_debuff = class({})
function modifier_largo_song_damage_debuff:OnCreated()
    self.scaler = GetTalentMultiplier(self:GetCaster())
end
function modifier_largo_song_damage_debuff:OnRefresh()
    self.scaler = GetTalentMultiplier(self:GetCaster())
end
function modifier_largo_song_damage_debuff:DeclareFunctions()
    return {MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE, MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE}
end
function modifier_largo_song_damage_debuff:GetModifierDamageOutgoing_Percentage() 
    return -self:GetAbility():GetAbilityValue("damage_reduction") * self.scaler 
end
function modifier_largo_song_damage_debuff:GetModifierSpellAmplify_Percentage() 
    return -self:GetAbility():GetAbilityValue("spell_amp_reduction") * self.scaler 
end

modifier_largo_song_slow_debuff = class({})
function modifier_largo_song_slow_debuff:OnCreated()
    self.scaler = GetTalentMultiplier(self:GetCaster())
end
function modifier_largo_song_slow_debuff:OnRefresh()
    self.scaler = GetTalentMultiplier(self:GetCaster())
end
function modifier_largo_song_slow_debuff:DeclareFunctions()
    return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE, MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING}
end
function modifier_largo_song_slow_debuff:GetModifierMoveSpeedBonus_Percentage() 
    return -self:GetAbility():GetAbilityValue("move_slow") * self.scaler 
end
function modifier_largo_song_slow_debuff:GetModifierStatusResistanceStacking() 
    return -self:GetAbility():GetAbilityValue("status_resist_reduction") * self.scaler 
end

modifier_largo_song_heal_debuff = class({})
function modifier_largo_song_heal_debuff:OnCreated()
    self.scaler = GetTalentMultiplier(self:GetCaster())
end
function modifier_largo_song_heal_debuff:OnRefresh()
    self.scaler = GetTalentMultiplier(self:GetCaster())
end
function modifier_largo_song_heal_debuff:DeclareFunctions()
    return {MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET, MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE}
end
function modifier_largo_song_heal_debuff:GetModifierHPRegenAmplify_Percentage() 
    return -self:GetAbility():GetAbilityValue("regen_reduction") * self.scaler 
end
function modifier_largo_song_heal_debuff:GetModifierHealAmplify_PercentageTarget() 
    return -self:GetAbility():GetAbilityValue("lifesteal_reduction") * self.scaler 
end