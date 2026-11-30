LinkLuaModifier("modifier_invoker_soul_blast_lua", "abilities/invoker/invoker_soul_blast_lua/invoker_soul_blast_lua.lua", LUA_MODIFIER_MOTION_NONE)

invoker_soul_blast_lua = class({})

function invoker_soul_blast_lua:CastFilterResultTarget(target)
	if target:IsMagicImmune() then
		return UF_FAIL_MAGIC_IMMUNE_ENEMY
	end
	return UF_SUCCESS
end

function invoker_soul_blast_lua:GetCastRange(location, target)
	local caster = self:GetCaster()
	local wex = caster:FindAbilityByName("invoker_wex_lua")
	local wex_level = wex and wex:GetLevel() or 1
	return self:GetLevelSpecialValueFor("AbilityCastRange", wex_level - 1)
end

function invoker_soul_blast_lua:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	if not target then return end
	-- Проверка на Linken's Sphere (но по описанию не должна блокироваться, если надо — раскомментировать)
	-- if target:TriggerSpellAbsorb(self) then return end

	local wex = caster:FindAbilityByName("invoker_wex_lua")
	local quas = caster:FindAbilityByName("invoker_quas_lua")
	local exort = caster:FindAbilityByName("invoker_exort_lua")
	local wex_level = wex and wex:GetLevel() or 1
	local quas_level = quas and quas:GetLevel() or 1
	local exort_level = exort and exort:GetLevel() or 1

	local damage = self:GetLevelSpecialValueFor("damage", exort_level - 1)
	local heal = self:GetLevelSpecialValueFor("heal", quas_level - 1)

	if target:GetTeamNumber() ~= caster:GetTeamNumber() then
		-- Враг: урон и хил кастеру
		local damageTable = {
			victim = target,
			attacker = caster,
			ability = self,
			damage = damage,
			damage_type = DAMAGE_TYPE_PURE
		}
		ApplyDamage(damageTable)
		if heal > 0 then
			caster:Heal(heal, self)
			local particle = ParticleManager:CreateParticle("particles/items3_fx/octarine_core_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
			ParticleManager:ReleaseParticleIndex(particle)
		end
	else
		-- Союзник или сам себя: только хил цели
		if heal > 0 then
			target:Heal(heal, self)
			local particle = ParticleManager:CreateParticle("particles/items3_fx/octarine_core_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
			ParticleManager:ReleaseParticleIndex(particle)
		end
	end

	-- Эффект на цели
	local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_necrolyte/necrolyte_pulse_enemy_explosion.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
	ParticleManager:ReleaseParticleIndex(particle)
	target:EmitSound("Hero_Necrolyte.ReapersScythe.Cast")
end
