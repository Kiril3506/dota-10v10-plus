LinkLuaModifier( "modifier_ability_npc_dota_rax_range_damage", "abilities/ability_npc_dota_rax_range_damage.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_rax_range_damage = class({})

function ability_npc_dota_rax_range_damage:Spawn()
    if not IsServer() then return end
    self.params = {15, 28, 41}
    ListenToGameEvent("npc_spawned", Dynamic_Wrap(self, "OnUnitSpawned"), self)
end

function ability_npc_dota_rax_range_damage:OnUnitSpawned(event)
    local unit = EntIndexToHScript(event.entindex)
    if self.params[self:GetLevel()] then
        if unit:IsCreep() and unit:GetTeamNumber() ~= DOTA_TEAM_NEUTRALS and not unit:IsControllableByAnyPlayer() and unit:IsRangedAttacker() then
            unit:AddNewModifier(self:GetCaster(), self, "modifier_ability_npc_dota_rax_range_damage", {})
        end
    end
end

modifier_ability_npc_dota_rax_range_damage = class({})
function modifier_ability_npc_dota_rax_range_damage:IsHidden() return false end
function modifier_ability_npc_dota_rax_range_damage:IsDebuff() return false end
function modifier_ability_npc_dota_rax_range_damage:IsPurgable() return false end
function modifier_ability_npc_dota_rax_range_damage:IsPurgeException() return false end
function modifier_ability_npc_dota_rax_range_damage:IsStunDebuff() return false end
function modifier_ability_npc_dota_rax_range_damage:RemoveOnDeath() return true end
function modifier_ability_npc_dota_rax_range_damage:DestroyOnExpire() return true end

function modifier_ability_npc_dota_rax_range_damage:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_ability_npc_dota_rax_range_damage:OnCreated()
    self.params = {15, 30, 45}
end

function modifier_ability_npc_dota_rax_range_damage:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
	}
end

function modifier_ability_npc_dota_rax_range_damage:GetModifierPreAttack_BonusDamage(keys)
    return self.params[self:GetAbility():GetLevel()]
end