LinkLuaModifier( "modifier_ability_npc_dota_rax_mele_shield", "abilities/ability_npc_dota_rax_mele_shield.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_rax_mele_shield = class({})

function ability_npc_dota_rax_mele_shield:Spawn()
    if not IsServer() then return end
    self.params = {100, 150, 200}
    self.ev = ListenToGameEvent("npc_spawned", Dynamic_Wrap(self, "OnUnitSpawned"), self)
end

function ability_npc_dota_rax_mele_shield:OnUnitSpawned(event)
    local unit = EntIndexToHScript(event.entindex)
    if self.params[self:GetLevel()] then
        Timers:CreateTimer(FrameTime(),function()            
            if unit:IsCreep() and (unit:GetTeamNumber() ~= DOTA_TEAM_NEUTRALS) and (not unit:IsControllableByAnyPlayer()) and (not unit:IsRangedAttacker()) then
                unit:AddNewModifier(self:GetCaster(), self, "modifier_ability_npc_dota_rax_mele_shield", {})
            end
        end)
    end
end

function ability_npc_dota_rax_mele_shield:OnOwnerDied()
    if not IsServer() then return end
    StopListeningToGameEvent(self.ev)
end

modifier_ability_npc_dota_rax_mele_shield = class({})
function modifier_ability_npc_dota_rax_mele_shield:IsHidden() return false end
function modifier_ability_npc_dota_rax_mele_shield:IsDebuff() return false end
function modifier_ability_npc_dota_rax_mele_shield:IsPurgable() return false end
function modifier_ability_npc_dota_rax_mele_shield:IsPurgeException() return false end
function modifier_ability_npc_dota_rax_mele_shield:IsStunDebuff() return false end
function modifier_ability_npc_dota_rax_mele_shield:RemoveOnDeath() return true end
function modifier_ability_npc_dota_rax_mele_shield:DestroyOnExpire() return true end

function modifier_ability_npc_dota_rax_mele_shield:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_ability_npc_dota_rax_mele_shield:OnCreated()
    self.params = {80, 105, 130}
    self.barrier_max = self:GetParent():GetHealth() * (self.params[self:GetAbility():GetLevel()] / 100)
    self.barrier_block = self:GetParent():GetHealth() * (self.params[self:GetAbility():GetLevel()] / 100)
    self:SetHasCustomTransmitterData(true)
    if IsServer() then return end
    local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_tailthum_2_2p_buff.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(pcf, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(pcf, 2, Vector(60, 60, 0))
    ParticleManager:SetParticleControl(pcf, 3, Vector(150,150,150))
    self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_ability_npc_dota_rax_mele_shield:AddCustomTransmitterData()
    return {
        barrier_max = self.barrier_max,
        barrier_block = self.barrier_block,
    }
end

function modifier_ability_npc_dota_rax_mele_shield:HandleCustomTransmitterData( data )
    self.barrier_max = data.barrier_max
    self.barrier_block = data.barrier_block
end

function modifier_ability_npc_dota_rax_mele_shield:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT
	}
end

function modifier_ability_npc_dota_rax_mele_shield:GetModifierIncomingDamageConstant(keys)
	if IsClient() then
		if keys.report_max then
			return self.barrier_max
		else
			return self.barrier_block
		end
	end

	if keys.target:GetTeamNumber() == keys.attacker:GetTeamNumber() then return end
	if keys and FlagExist(keys.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) then return end

	if keys.original_damage >= self.barrier_block then
		self:Destroy()
        return self.barrier_block * (-1)
	else
		self.barrier_block = self.barrier_block - keys.original_damage
        self:SendBuffRefreshToClients()
		return keys.original_damage * (-1)
	end
end

function FlagExist(flags, flag)
    return bit.band(flags, flag) == flag
end