LinkLuaModifier( "modifier_ability_npc_dota_tower_double", "abilities/ability_npc_dota_tower_double.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_tower_double = class({})

function ability_npc_dota_tower_double:OnUpgrade()
    self:GetCaster():StartGesture(ACT_DOTA_IDLE)
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_tower_double:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_tower_double"
end

modifier_ability_npc_dota_tower_double = class({})
function modifier_ability_npc_dota_tower_double:IsHidden() return true end
function modifier_ability_npc_dota_tower_double:IsDebuff() return false end
function modifier_ability_npc_dota_tower_double:IsPurgable() return false end
function modifier_ability_npc_dota_tower_double:IsPurgeException() return false end
function modifier_ability_npc_dota_tower_double:IsStunDebuff() return false end
function modifier_ability_npc_dota_tower_double:RemoveOnDeath() return false end
function modifier_ability_npc_dota_tower_double:DestroyOnExpire() return false end

function modifier_ability_npc_dota_tower_double:OnCreated()
    if not IsServer() then return end
end

function modifier_ability_npc_dota_tower_double:OnRefresh()
    if not IsServer() then return end
    self:GetParent():SetBaseDamageMin(88 + max(0,(self:GetAbility():GetLevel() - 1) * 82))
    self:GetParent():SetBaseDamageMax(92 + max(0,(self:GetAbility():GetLevel() - 1) * 82))
    self:GetParent():SetBaseMaxHealth(2500 + max(0,(self:GetAbility():GetLevel() - 1) * 700))
    self:GetParent():SetMaxHealth(2500 + max(0,(self:GetAbility():GetLevel() - 1) * 700))
    self:GetParent():SetHealth(2500 + max(0,(self:GetAbility():GetLevel() - 1) * 700))
    self:GetParent():SetPhysicalArmorBaseValue(16 + max(0,(self:GetAbility():GetLevel() - 1) * 4))
    if self:GetAbility():GetLevel() >= 2 then
        if not self:GetParent():HasAbility("backdoor_protection") then
            local abil = self:GetParent():AddAbility("backdoor_protection")
            abil:SetLevel(1)
        end
    end
end

function modifier_ability_npc_dota_tower_double:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK
    }
end

function modifier_ability_npc_dota_tower_double:OnAttack(keys)
	if keys.attacker == self:GetParent() and keys.target and keys.target:GetTeamNumber() ~= self:GetParent():GetTeamNumber() and not keys.no_attack_cooldown and not self:GetParent():PassivesDisabled() and self:GetAbility():IsTrained() then	
		-- local enemies = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self:GetParent():Script_GetAttackRange() + 100, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ATTACK_IMMUNE, FIND_ANY_ORDER, false)
		-- local target_number = 0
		-- for _, enemy in pairs(enemies) do
		-- 	if enemy ~= keys.target then
	
		-- 		self:GetParent():PerformAttack(enemy, false, true, true, true, true, false, false)

		-- 		target_number = target_number + 1
				
		-- 		if target_number >= 1 then
		-- 			break
		-- 		end
		-- 	end
		-- end
        Timers:CreateTimer(.1,function()
            self:GetParent():PerformAttack(keys.target, false, true, true, true, true, false, false)
        end)
	end
end
