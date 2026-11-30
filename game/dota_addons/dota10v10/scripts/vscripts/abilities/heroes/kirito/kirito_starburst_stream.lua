LinkLuaModifier("modifier_kirito_starburst_stream", "abilities/heroes/kirito/kirito_starburst_stream.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_starburst_stream_slash", "abilities/heroes/kirito/kirito_starburst_stream.lua", LUA_MODIFIER_MOTION_NONE)

kirito_starburst_stream = class({})

function kirito_starburst_stream:Precache(context)
    particle_list = {
        "particles/kirito/p/kirito_slashes_blue.vpcf",
        "particles/kirito/p/kirito_slashes_gold.vpcf",
    }
    for _, particle in ipairs(particle_list) do 
        PrecacheResource("particle", particle, context)
    end
end

function kirito_starburst_stream:GetCooldown(level)
    return self.BaseClass.GetCooldown(self, level) + self:GetCaster():FindTalentValue("special_bonus_unique_kirito_6")
end

function kirito_starburst_stream:GetIntrinsicModifierName()
    return "modifier_kirito_starburst_stream"
end

function kirito_starburst_stream:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if not target then return end
    if target:IsMagicImmune() then return end
    caster:AddNewModifier(caster, self, "modifier_kirito_starburst_stream_slash", {target_entindex = target:entindex()})
    if caster:HasModifier("modifier_kirito_falcon_rush") then
        local clone = CreateUnitByName("kirito_clone", caster:GetAbsOrigin(), false, nil, nil, caster:GetTeamNumber())
        if clone then
            clone:AddNewModifier(caster, self, "modifier_kirito_starburst_stream_slash", {target_entindex = target:entindex()})
        end
    end
    EmitSoundOn("kirito_rage", caster)
end

modifier_kirito_starburst_stream_slash = class({})
function modifier_kirito_starburst_stream_slash:IsHidden() return true end
function modifier_kirito_starburst_stream_slash:IsPurgable() return false end

function modifier_kirito_starburst_stream_slash:OnCreated(kv)
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.slash_radius = self:GetAbility():GetSpecialValueFor("slash_radius")
    self.dash_speed = self:GetAbility():GetSpecialValueFor("dash_speed")
    self.dash_length = self:GetAbility():GetSpecialValueFor("dash_length")
    self.bonus_slashes = math.ceil(self.parent:GetAttacksPerSecond(false)) or 0
    self.slash_count = self:GetAbility():GetSpecialValueFor("slash_count") + self.bonus_slashes
    print(self.bonus_slashes)
    self.target = EntIndexToHScript(kv.target_entindex or -1)
    self.isClone = self.parent:GetUnitName() == "kirito_clone"
    self:PerformSlash()
    self:StartIntervalThink(FrameTime())

    self.anim = RandomInt(1, 2)

    self.swing_fx = ParticleManager:CreateParticle("particles/kirito/p/kirito_slashes_blue.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(self.swing_fx, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(self.swing_fx, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(self.swing_fx, false, false, -1, false, false)
    self.swing2_fx = ParticleManager:CreateParticle("particles/kirito/p/kirito_slashes_gold.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(self.swing2_fx, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack2", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(self.swing2_fx, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack2", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(self.swing2_fx, false, false, -1, false, false)
end

function modifier_kirito_starburst_stream_slash:OnIntervalThink()
    if not IsServer() then return end
    if not self.target or self.target:IsNull() or not self.target:IsAlive() then self:Destroy() return end
    GridNav:DestroyTreesAroundPoint(self.parent:GetAbsOrigin(), self.slash_radius, false)
    if self.is_dashing then
        self.travelled = (self.travelled or 0) + self.dash_speed * FrameTime()
        local t = math.min(self.travelled / self.dash_distance, 1)
        local pos = self.dash_start + (self.dash_end - self.dash_start) * t
        self.parent:SetAbsOrigin(pos)
        if self.travelled >= self.dash_distance then
            self.parent:SetAbsOrigin(self.dash_end)
            self.slash_count = self.slash_count - 1
            self:PerformSlash()
            if self.anim == 1 then
                self:GetParent():StartGestureWithPlaybackRate(ACT_DOTA_ATTACK, self:GetParent():GetDisplayAttackSpeed() / 100)
            elseif self.anim == 2 then
                self:GetParent():StartGestureWithPlaybackRate(ACT_DOTA_ATTACK2, self:GetParent():GetDisplayAttackSpeed() / 100)
            end
            self.anim = RandomInt(1, 2)
            print("йоу слеш")
            return
        end
    end
end

function modifier_kirito_starburst_stream_slash:OnDestroy()
	if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    parent:RemoveGesture(ACT_DOTA_ATTACK)
    parent:FadeGesture(ACT_DOTA_ATTACK)
    FindClearSpaceForUnit(parent, parent:GetAbsOrigin(), true)
    parent:StopSound("kirito_rage")
    if self.isClone then
        UTIL_Remove(parent)
    end
end

function modifier_kirito_starburst_stream_slash:PerformSlash()
    if self.slash_count <= 0 then self:Destroy() return end
    local caster = self.parent
    local target = self.target
    local ability = self.ability
    local target_pos = target:GetAbsOrigin()
    self.is_dashing = false
    self.travelled = 0
    local start_point = target:GetAbsOrigin()+RandomVector(self.dash_length/2)
    local dir = (target:GetAbsOrigin() - start_point):Normalized()
    local end_point = start_point + dir * self.dash_length
    self.is_dashing = true
    self.dash_start = start_point
    self.dash_end = end_point
    self.dash_distance = (self.dash_end - self.dash_start):Length2D()
    local length = (target:GetAbsOrigin() - start_point):Length2D()
    caster:SetAbsOrigin(start_point)
    if self.dash_distance < 1 or length >= 1200 then
        self.is_dashing = false
        self:Destroy()
        return
    end
    caster:SetForwardVector(dir)
    caster:StartGesture(ACT_DOTA_ATTACK)
    EmitSoundOn("kirito_slash", target)
    self:ApplySlash()
end

function modifier_kirito_starburst_stream_slash:ApplySlash()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    local enemies = FindUnitsInLine(caster:GetTeamNumber(), self.dash_start, self.dash_end, nil, self.slash_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_NO_INVIS)
    for _, enemy in ipairs(enemies) do
        if self.isClone then
            local attack_damage_pct = (caster:GetAverageTrueAttackDamage(nil) / 100) * self:GetAbility():GetSpecialValueFor("attack_damage_clone")
            local damageTable = {
                victim = self.target,
                attacker = caster,
                damage = attack_damage_pct,
                damage_type = DAMAGE_TYPE_PHYSICAL,
                ability = ability
            }
            ApplyDamage(damageTable)
            caster:PerformAttack(enemy, true, true, true, false, false, true, false)
        else
            caster:PerformAttack(enemy, true, true, true, false, false, false, false)
        end
    end
end

function modifier_kirito_starburst_stream_slash:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_MUTED] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
    }
end

function modifier_kirito_starburst_stream_slash:DeclareFunctions()
    return {MODIFIER_PROPERTY_DISABLE_TURNING}
end

function modifier_kirito_starburst_stream_slash:GetModifierDisableTurning()
    return 1
end

modifier_kirito_starburst_stream = class({})
function modifier_kirito_starburst_stream:IsHidden() return true end
function modifier_kirito_starburst_stream:IsPurgable() return false end
function modifier_kirito_starburst_stream:RemoveOnDeath() return false end

function modifier_kirito_starburst_stream:OnCreated()
    if IsServer() then
        self.bonus_slashes = math.ceil(self:GetParent():GetAttacksPerSecond(false)) or 0
        self:SetHasCustomTransmitterData(true)
        self:StartIntervalThink(FrameTime())
    end
end

function modifier_kirito_starburst_stream:OnRefresh()
	if IsServer() then 
        self.bonus_slashes = math.ceil(self:GetParent():GetAttacksPerSecond(false)) or 0
        self:SendBuffRefreshToClients()
	end
end

function modifier_kirito_starburst_stream:OnIntervalThink()
    if not IsServer() then return end
    self:OnRefresh()
end

function modifier_kirito_starburst_stream:AddCustomTransmitterData()
    return {
        bonus_slashes = self.bonus_slashes
    }
end

function modifier_kirito_starburst_stream:HandleCustomTransmitterData(data)
    self.bonus_slashes = data.bonus_slashes
end

function modifier_kirito_starburst_stream:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE,
	}
	return funcs
end

function modifier_kirito_starburst_stream:GetModifierOverrideAbilitySpecial(data)
    if data.ability and data.ability:GetAbilityName() == "kirito_starburst_stream" then
        if data.ability_special_value == "bonus_slashes_tooltip" then
            return 1
        end
    end
end

function modifier_kirito_starburst_stream:GetModifierOverrideAbilitySpecialValue(data)
    if data.ability:GetCaster() ~= self:GetParent() then return end
    if data.ability and data.ability:GetName() == "kirito_starburst_stream" then
        if data.ability_special_value == "bonus_slashes_tooltip" then
            return self.bonus_slashes
        end
    end
end