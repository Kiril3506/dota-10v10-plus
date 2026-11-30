LinkLuaModifier( "modifier_ability_npc_dota_tower_splash", "abilities/ability_npc_dota_tower_splash.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_tower_splash = class({})

function ability_npc_dota_tower_splash:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_tower_splash:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_tower_splash"
end

modifier_ability_npc_dota_tower_splash = class({})
function modifier_ability_npc_dota_tower_splash:IsHidden() return true end
function modifier_ability_npc_dota_tower_splash:IsDebuff() return false end
function modifier_ability_npc_dota_tower_splash:IsPurgable() return false end
function modifier_ability_npc_dota_tower_splash:IsPurgeException() return false end
function modifier_ability_npc_dota_tower_splash:IsStunDebuff() return false end
function modifier_ability_npc_dota_tower_splash:RemoveOnDeath() return false end
function modifier_ability_npc_dota_tower_splash:DestroyOnExpire() return false end

function modifier_ability_npc_dota_tower_splash:OnCreated()
    if not IsServer() then return end
    if self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        self:GetParent():SetRangedProjectileName("particles/econ/world/towers/rock_golem/radiant_rock_golem_attack.vpcf")
    else
        self:GetParent():SetRangedProjectileName("particles/econ/world/towers/rock_golem/dire_rock_golem_attack.vpcf")
    end
    self:StartIntervalThink(FrameTime())
end

function modifier_ability_npc_dota_tower_splash:OnIntervalThink()
    if not self:GetParent():IsAttacking() then
        self:GetParent():RemoveGesture(ACT_DOTA_CUSTOM_TOWER_ATTACK)
        self:GetCaster():StartGesture(ACT_DOTA_CUSTOM_TOWER_IDLE)
    else
        self:GetParent():RemoveGesture(ACT_DOTA_CUSTOM_TOWER_IDLE)
        self:GetCaster():StartGestureWithFadeAndPlaybackRate(ACT_DOTA_CUSTOM_TOWER_ATTACK, 0.1, 0.1, 0.15)
        -- local direction = (self:GetParent():GetAttackTarget():GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Normalized()
        -- local a = VectorToAngles(direction)
        -- self:GetParent():SetAngles(a.x, a.y, a.z)
        -- self:GetParent():SetForwardVector()
    end
end

function modifier_ability_npc_dota_tower_splash:OnRefresh()
    if not IsServer() then return end
    self:GetParent():SetBaseDamageMin(220 + max(0,(self:GetAbility():GetLevel() - 1) * 205))
    self:GetParent():SetBaseDamageMax(230 + max(0,(self:GetAbility():GetLevel() - 1) * 205))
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

function modifier_ability_npc_dota_tower_splash:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_ability_npc_dota_tower_splash:OnAttackLanded(keys)
	if keys.attacker == self:GetParent() then

        local radius = 300
        local caster_damage = keys.attacker:GetBaseDamageMin()

        local damage_table = {
            attacker = keys.attacker,
            damage = caster_damage,
            damage_type = DAMAGE_TYPE_PHYSICAL,
            damage_flags = 0,
        }

        local enemies = FindUnitsInRadius(DOTA_UNIT_TARGET_TEAM_ENEMY, keys.target:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_ALL, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
        for _,enemy in pairs(enemies) do
            if enemy ~= keys.target then
                damage_table.victim = enemy
                ApplyDamage(damage_table)
            end
        end
        
        EmitSoundOn("Hero_Jakiro.LiquidFire", keys.attacker)
    end
end