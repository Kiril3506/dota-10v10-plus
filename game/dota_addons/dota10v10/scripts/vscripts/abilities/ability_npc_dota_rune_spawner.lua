LinkLuaModifier( "modifier_ability_npc_dota_rune_spawner", "abilities/ability_npc_dota_rune_spawner.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_rune_spawner = class({})

function ability_npc_dota_rune_spawner:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_rune_spawner:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_rune_spawner"
end

modifier_ability_npc_dota_rune_spawner = class({})
function modifier_ability_npc_dota_rune_spawner:IsHidden() return true end
function modifier_ability_npc_dota_rune_spawner:IsDebuff() return false end
function modifier_ability_npc_dota_rune_spawner:IsPurgable() return false end
function modifier_ability_npc_dota_rune_spawner:IsPurgeException() return false end
function modifier_ability_npc_dota_rune_spawner:IsStunDebuff() return false end
function modifier_ability_npc_dota_rune_spawner:RemoveOnDeath() return false end
function modifier_ability_npc_dota_rune_spawner:DestroyOnExpire() return false end

function modifier_ability_npc_dota_rune_spawner:OnCreated()
    if not IsServer() then return end
    self.spawn_time = {1.5*60, 1.5*60, 1.5*60}
    if IsInToolsMode() then
        self.spawn_time = {5, 5, 5}
    end
    self:StartIntervalThink(self.spawn_time[self:GetAbility():GetLevel()])
end

function modifier_ability_npc_dota_rune_spawner:OnRefresh()
    if not IsServer() then return end
    self:StartIntervalThink(self.spawn_time[self:GetAbility():GetLevel()])
end

function modifier_ability_npc_dota_rune_spawner:OnIntervalThink()
    CreateRune(self:GetParent():GetAbsOrigin(), DOTA_RUNE_BOUNTY)
end

function modifier_ability_npc_dota_rune_spawner:CheckState()
    return {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_UNTARGETABLE] = true,
    }
end