LinkLuaModifier("modifier_chara_ultimate", "abilities/frisk/chara_ultimate", LUA_MODIFIER_MOTION_NONE)

chara_ultimate = class({})

function chara_ultimate:Precache(ctx)
    PrecacheResource("soundfile", "soundevents/chara_sounds.vsndevts", ctx)
    PrecacheResource("particle", "particles/quadrobe_buff.vpcf", ctx)
    PrecacheResource("particle", "particles/chara_r_status.vpcf", ctx)
    PrecacheResource("particle", "particles/econ/items/drow/drow_arcana/drow_arcana_lifesteal.vpcf", ctx)
    PrecacheResource("particle", "particles/chara_r.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_life_stealer/life_stealer_infest_cast.vpcf", ctx)
end

function chara_ultimate:OnAbilityPhaseStart()
    self.random = RandomInt(1,2)
    EmitSoundOn("chara_r_cast_"..self.random, self:GetCaster())
    return true
end

function chara_ultimate:OnAbilityPhaseInterrupted()
    StopSoundOn("chara_r_cast_"..self.random, self:GetCaster())
end

function chara_ultimate:OnSpellStart()
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_chara_ultimate", {duration = self:GetSpecialValueFor("duration")})
    if not global_sounds_muted then
        EmitSoundOn("chara_r_"..self.random, self:GetCaster())
    end
    local p = ParticleManager:CreateParticle("particles/chara_r.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(p, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:SetParticleControl(p, 1, self:GetCaster():GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(p)
    local rip_modifier = self:GetCaster():FindModifierByName("modifier_rip_and_tear")
    if rip_modifier then
        rip_modifier:ForceRefresh()
    end
end

--------------------------------------------------------------------------------

modifier_chara_ultimate = class({})

function modifier_chara_ultimate:IsHidden() return false end
function modifier_chara_ultimate:IsPurgable() return false end

function modifier_chara_ultimate:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_BASE_ATTACK_TIME_CONSTANT,
        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_DEATH,
    }
end

function modifier_chara_ultimate:OnCreated()
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.lifesteal = self:GetAbility():GetSpecialValueFor("lifesteal_pct") / 100
    
    if not IsServer() then return end
    self.original_team = self:GetParent():GetTeam()
    self:GetParent():SetTeam(DOTA_TEAM_NEUTRALS)

    self:StartIntervalThink(0.1)
end

function modifier_chara_ultimate:OnIntervalThink()
    if not IsServer() then return end
    
    -- FIXED: Убраны вызовы несуществующих методов. Используем константы Доты.
    local vision_radius = 1800
    if not GameRules:IsDaytime() then
        vision_radius = 800
    end

    -- Раскрываем туман войны вокруг Чары для нейтральной команды
    AddFOWViewer(DOTA_TEAM_NEUTRALS, self.parent:GetAbsOrigin(), vision_radius, 0.11, false)
    
    -- Дополнительно даем вижен оригинальной команде, чтобы союзники видели, где бегает Чара
    AddFOWViewer(self.original_team, self.parent:GetAbsOrigin(), 800, 0.11, false)
end

function modifier_chara_ultimate:OnDeath(params)
    if not IsServer() then return end
    if params.attacker ~= self.parent then return end
    
    local target = params.unit
    if not target or target:IsNull() then return end

    -- Если убили героя (союзника или врага)
    if target:IsRealHero() and target ~= self.parent then
        local gold_reward = math.floor(300 + (target:GetLevel() * 10)) 
        local xp_reward = math.floor(100 + (target:GetLevel() * 20))

        local player_id = self.parent:GetPlayerOwnerID()
        if player_id and player_id ~= -1 then
            PlayerResource:ModifyGold(player_id, gold_reward, true, 0)
            SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, target, gold_reward, nil)
        end

        self.parent:AddExperience(xp_reward, DOTA_ModifyXP_HeroKill, false, false)
    
    -- Если убили обычного крипа
    elseif target:IsCreep() then
        local gold_reward = math.floor(target:GetGoldBounty())
        local xp_reward = math.floor(target:GetDeathXP())

        local player_id = self.parent:GetPlayerOwnerID()
        if player_id and player_id ~= -1 and gold_reward > 0 then
            PlayerResource:ModifyGold(player_id, gold_reward, false, 1)
        end
        if xp_reward > 0 then
            self.parent:AddExperience(xp_reward, DOTA_ModifyXP_CreepKill, false, false)
        end
    end
end

function modifier_chara_ultimate:OnDestroy()
    if not IsServer() then return end
    if self.original_team then
        self:GetParent():SetTeam(self.original_team)
    end
    local p = ParticleManager:CreateParticle("particles/units/heroes/hero_life_stealer/life_stealer_infest_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControlEnt(p, 0, self:GetCaster(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(p, 1, self:GetCaster(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(p)
    if not self:GetAbility() then return end
    StopSoundOn("chara_r_"..self:GetAbility().random, self:GetCaster())
end

function modifier_chara_ultimate:GetModifierBaseAttackTimeConstant()
    return self:GetAbility():GetSpecialValueFor("bat")
end

function modifier_chara_ultimate:GetModifierProcAttack_Feedback( params )
    if not IsServer() then return end
    if params.target:GetTeamNumber()==self.parent:GetTeamNumber() then return end
    if params.target:IsBuilding() or params.target:IsOther() then return end
    self.attack_record = params.record
end

function modifier_chara_ultimate:OnTakeDamage( params )
    if not IsServer() then return end
    if self.attack_record ~= params.record then return end
    local heal = params.damage * self.lifesteal
    self.parent:HealWithParams(heal, self.ability, true, true, self.parent, false)
    self:PlayEffects2()
end

function modifier_chara_ultimate:ShouldUseOverheadOffset()
    return true
end

function modifier_chara_ultimate:GetStatusEffectName()
    return "particles/chara_r_status.vpcf"
end

function modifier_chara_ultimate:StatusEffectPriority()
    return MODIFIER_PRIORITY_NORMAL
end

function modifier_chara_ultimate:PlayEffects2()
    local particle_cast = "particles/econ/items/drow/drow_arcana/drow_arcana_lifesteal.vpcf"
    local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, self.parent )
    ParticleManager:ReleaseParticleIndex( effect_cast )
end

function modifier_chara_ultimate:GetEffectName()
    return "particles/quadrobe_buff.vpcf"
end

function modifier_chara_ultimate:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end