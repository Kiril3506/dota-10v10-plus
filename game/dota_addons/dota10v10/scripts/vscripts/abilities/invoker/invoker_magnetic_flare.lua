invoker_magnetic_flare = class({})

LinkLuaModifier("modifier_invoker_magnetic_flare_thinker", "abilities/invoker/invoker_magnetic_flare", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_magnetic_flare_debuff", "abilities/invoker/invoker_magnetic_flare", LUA_MODIFIER_MOTION_NONE)

function invoker_magnetic_flare:OnSpellStart()
    local caster = self:GetCaster()
    local target_pos = self:GetCursorPosition()
    
    local wex = caster:FindAbilityByName("invoker_wex_lua")
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local exort = caster:FindAbilityByName("invoker_exort_lua")
    local wex_level = wex and wex:GetLevel() or 1
    local quas_level = quas and quas:GetLevel() or 1
    local exort_level = exort and exort:GetLevel() or 1
    
    local quas_ability = caster:FindAbilityByName("invoker_quas")
    if quas_ability and quas_ability:GetLevel() > 0 then quas_level = quas_ability:GetLevel() end
    
    local wex_ability = caster:FindAbilityByName("invoker_wex")
    if wex_ability and wex_ability:GetLevel() > 0 then wex_level = wex_ability:GetLevel() end
    
    local exort_ability = caster:FindAbilityByName("invoker_exort")
    if exort_ability and exort_ability:GetLevel() > 0 then exort_level = exort_ability:GetLevel() end

    local damage = self:GetLevelSpecialValueFor("damage", exort_level - 1)
    local mana_burn = self:GetLevelSpecialValueFor("mana_burn", wex_level - 1)
    local attack_slow = self:GetLevelSpecialValueFor("attack_slow", quas_level - 1)
    
    local radius = self:GetSpecialValueFor("radius")
    local zone_duration = self:GetSpecialValueFor("zone_duration")

    EmitSoundOnLocationWithCaster(target_pos, "Hero_Invoker.EMP.Discharge", caster)
    
    local blast_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_emp.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(blast_pfx, 0, target_pos)
    ParticleManager:SetParticleControl(blast_pfx, 1, Vector(radius, 0, 0))

    local gameTime = 2.0
    GameRules:GetGameModeEntity():SetContextThink(DoUniqueString("destroy_emp_particle"), function()
        ParticleManager:DestroyParticle(blast_pfx, true)
        ParticleManager:ReleaseParticleIndex(blast_pfx)
        return nil
    end, gameTime)

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        target_pos,
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(enemies) do
        local current_mana = enemy:GetMana()
        local burned_mana = math.min(current_mana, mana_burn)
        
        enemy:Script_ReduceMana(burned_mana, self)
        
        local final_damage = damage + burned_mana

        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = final_damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self
        })
    end

    CreateModifierThinker(
        caster,
        self,
        "modifier_invoker_magnetic_flare_thinker",
        {
            duration = zone_duration,
            radius = radius,
            attack_slow = attack_slow
        },
        target_pos,
        caster:GetTeamNumber(),
        false
    )
end

modifier_invoker_magnetic_flare_thinker = class({})

function modifier_invoker_magnetic_flare_thinker:OnCreated(kv)
    if not IsServer() then return end
    self.radius = kv.radius
    self.attack_slow = kv.attack_slow
    
    self:StartIntervalThink(0.03)
end

function modifier_invoker_magnetic_flare_thinker:OnIntervalThink()
    local center = self:GetParent():GetAbsOrigin()
    
    local enemies = FindUnitsInRadius(
        self:GetCaster():GetTeamNumber(),
        center,
        nil,
        self.radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(enemies) do
        if enemy and not enemy:IsNull() and enemy:IsAlive() then
            local enemy_pos = enemy:GetAbsOrigin()
            local dir = (center - enemy_pos):Normalized()
            dir.z = 0
            local dist = (center - enemy_pos):Length2D()
            
            if dist > 30 then
                local new_pos = enemy_pos + dir * 4.5 
                enemy:SetAbsOrigin(new_pos)
            end
        end
    end
end

function modifier_invoker_magnetic_flare_thinker:IsAura() return true end
function modifier_invoker_magnetic_flare_thinker:GetModifierAura() return "modifier_invoker_magnetic_flare_debuff" end
function modifier_invoker_magnetic_flare_thinker:GetAuraRadius() return self.radius end
function modifier_invoker_magnetic_flare_thinker:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_invoker_magnetic_flare_thinker:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end

modifier_invoker_magnetic_flare_debuff = class({})

function modifier_invoker_magnetic_flare_debuff:OnCreated(kv)
    if not IsServer() then return end
    local thinker = self:GetAuraOwner()
    if thinker then
        local modifier = thinker:FindModifierByName("modifier_invoker_magnetic_flare_thinker")
        if modifier then
            self.attack_slow = modifier.attack_slow
            self:SetHasCustomTransmitterData(true)
        end
    end
end

function modifier_invoker_magnetic_flare_debuff:AddCustomTransmitterData()
    return { attack_slow = self.attack_slow }
end

function modifier_invoker_magnetic_flare_debuff:HandleCustomTransmitterData(data)
    self.attack_slow = data.attack_slow
end

function modifier_invoker_magnetic_flare_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT }
end

function modifier_invoker_magnetic_flare_debuff:GetModifierAttackSpeedBonus_Constant()
    return self.attack_slow or -30
end