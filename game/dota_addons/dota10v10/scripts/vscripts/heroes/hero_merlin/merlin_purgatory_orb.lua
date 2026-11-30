LinkLuaModifier("modifier_merlin_purgatory_orb", 		"heroes/hero_merlin/merlin_purgatory_orb", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_merlin_purgatory_orb_shard",	"heroes/hero_merlin/merlin_purgatory_orb", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

merlin_purgatory_orb = class({})

--------------------------------------------------------------------------------

function merlin_purgatory_orb:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/merlin/merlin_purgatory_orb_base.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/merlin/merlin_purgatory_orb_pulse.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/merlin/merlin_purgatory_orb_destruction.vpcf", context)	
end

--------------------------------------------------------------------------------

function merlin_purgatory_orb:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function merlin_purgatory_orb:OnSpellStart()
	local hCaster = self:GetCaster()

	CreateModifierThinker(
		hCaster,
		self,
		"modifier_merlin_purgatory_orb",
		{duration = -1},
		self:GetCursorPosition(),
		hCaster:GetTeamNumber(),
		false
	)
end

--------------------------------------------------------------------------------

modifier_merlin_purgatory_orb = class({})

--------------------------------------------------------------------------------

function modifier_merlin_purgatory_orb:OnCreated(kv)
	if not IsServer() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	local vOrigin = hParent:GetAbsOrigin()

	self.nValue = hAbility:GetSpecialValueFor("damage_heal")
	self.nIntBonus = hAbility:GetSpecialValueFor("int_as_bonus") / 100
	self.nPulses = hAbility:GetSpecialValueFor("pulses")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
	self.flInterval = hAbility:GetSpecialValueFor("interval")

	self.hDamageTable = {
		attacker = self:GetCaster(),
		victim = nil,
		damage = self.nValue,
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility
	}

	self.nViewerID = AddFOWViewer(hParent:GetTeamNumber(), vOrigin, self.nRadius, 10, false)
	GridNav:DestroyTreesAroundPoint(hParent:GetAbsOrigin(), 75, true)

	local nBaseFX = ParticleManager:CreateParticle("particles/units/heroes/merlin/merlin_purgatory_orb_base.vpcf", PATTACH_ABSORIGIN, hParent)

	self:AddParticle(nBaseFX, true, false, -1, false, false)
	self:StartIntervalThink(self.flInterval)

	EmitSoundOn("Merlin.PurgatoryOrb.Spawn", hParent)
	EmitSoundOn("Merlin.PurgatoryOrb.Loop", hParent)
end

--------------------------------------------------------------------------------

function modifier_merlin_purgatory_orb:OnDestroy()
	if not IsServer() then return end
	local hParent = self:GetParent()

	StopSoundOn("Merlin.PurgatoryOrb.Loop", hParent)
	EmitSoundOn("Merlin.PurgatoryOrb.Destruction", hParent)
	RemoveFOWViewer(hParent:GetTeamNumber(), self.nViewerID)

	
	local nDestructionFX = ParticleManager:CreateParticle("particles/units/heroes/merlin/merlin_purgatory_orb_destruction.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(nDestructionFX, 0, hParent:GetAbsOrigin() + Vector(0, 0, 10))
	ParticleManager:ReleaseParticleIndex(nDestructionFX)
end


--------------------------------------------------------------------------------

function modifier_merlin_purgatory_orb:OnIntervalThink()
    if not IsServer() then return end

    local hParent = self:GetParent()
    local hCaster = self:GetCaster()
    local hAbility = self:GetAbility()
    
    if not hCaster or hCaster:IsNull() or not hAbility or hAbility:IsNull() then
        self:Destroy()
        return
    end

    local vOrigin = hParent:GetAbsOrigin()
    local nAllyTeam = hCaster:GetTeamNumber()
    
    -- Расчет урона и лечения: База + (Интеллект * Мультипликатор)
    local nFinalValue = self.nValue + hCaster:GetIntellect(true) * self.nIntBonus
    
    -- ЗАМЕНА HasShard на проверку модификатора
    local bShard = hCaster:HasModifier("modifier_item_aghanims_shard")
    local nRootDuration = hAbility:GetSpecialValueFor("shard_root_duration")
    
    self.hDamageTable.damage = nFinalValue

    EmitSoundOn("Merlin.PurgatoryOrb.Wave", hParent)

    -- Поиск юнитов (союзников и врагов)
    local hUnits = FindUnitsInRadius(
        nAllyTeam, 
        vOrigin, 
        nil, 
        self.nRadius, 
        DOTA_UNIT_TARGET_TEAM_BOTH, 
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 
        DOTA_UNIT_TARGET_FLAG_NONE, 
        0, 
        false
    )
    
    for _, hUnit in pairs(hUnits) do
        if hUnit and not hUnit:IsNull() and hUnit:IsAlive() then
            if hUnit:GetTeamNumber() == nAllyTeam then
                -- Лечение союзников
                hUnit:HealWithParams(nFinalValue, hAbility, false, true, hCaster, false)
                
                -- Замена PopupHealing на стандартный эффект (зеленые цифры)
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, hUnit, nFinalValue, nil)
            else
                -- Урон врагам
                self.hDamageTable.victim = hUnit
                ApplyDamage(self.hDamageTable)

                -- Эффект Шарда (Оцепенение)
                if bShard then
                    hUnit:AddNewModifier(hCaster, hAbility, "modifier_merlin_purgatory_orb_shard", {
                        duration = nRootDuration * (1 - hUnit:GetStatusResistance())
                    })
                end
            end
        end
    end

    -- Визуальный эффект пульсации
    local nPulseFX = ParticleManager:CreateParticle("particles/units/heroes/merlin/merlin_purgatory_orb_pulse.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(nPulseFX, 0, vOrigin)
    ParticleManager:SetParticleControl(nPulseFX, 1, Vector(self.nRadius, self.nRadius, self.nRadius))
    ParticleManager:ReleaseParticleIndex(nPulseFX)

    self.nPulses = self.nPulses - 1

    if self.nPulses < 1 then 
        self:Destroy() 
    end
end


--------------------------------------------------------------------------------

modifier_merlin_purgatory_orb_shard = class({})

--------------------------------------------------------------------------------

function modifier_merlin_purgatory_orb_shard:CheckState()
	return {[MODIFIER_STATE_ROOTED] = true}
end

--------------------------------------------------------------------------------

function modifier_merlin_purgatory_orb_shard:GetEffectName()
	return "particles/units/heroes/hero_oracle/oracle_fortune_purge_root_pnt.vpcf"
end

--------------------------------------------------------------------------------

function modifier_merlin_purgatory_orb_shard:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end