LinkLuaModifier("modifier_meepo_r", "abilities/heroes/meeponegeroi/meepo_r.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_meepo_pudge_hoodwink", "abilities/heroes/meeponegeroi/meepo_r.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_meepo_pudge_custom", "abilities/heroes/meeponegeroi/meepo_r.lua", LUA_MODIFIER_MOTION_NONE  )
LinkLuaModifier("modifier_meepo_pudge_custom_debuff", "abilities/heroes/meeponegeroi/meepo_r.lua", LUA_MODIFIER_MOTION_HORIZONTAL  )
LinkLuaModifier("modifier_meepo_pudge_thinker", "abilities/heroes/meeponegeroi/meepo_r.lua", LUA_MODIFIER_MOTION_NONE  )
LinkLuaModifier("modifier_meepo_pudge_thinker_effect", "abilities/heroes/meeponegeroi/meepo_r.lua", LUA_MODIFIER_MOTION_NONE  )
LinkLuaModifier("modifier_meepo_zeus", "abilities/heroes/meeponegeroi/meepo_r.lua", LUA_MODIFIER_MOTION_BOTH )
LinkLuaModifier("modifier_meepo_zeus_vision", "abilities/heroes/meeponegeroi/meepo_r.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_meepo_zeus_fly_slow_aura", "abilities/heroes/meeponegeroi/meepo_r.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_meepo_zeus_fly_slow_aura_effect", "abilities/heroes/meeponegeroi/meepo_r.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_meepo_zeus_truesight", "abilities/heroes/meeponegeroi/meepo_r.lua", LUA_MODIFIER_MOTION_NONE)

local NEW_ABILITIES = {
    "meepo_zeus",
    "meepo_pudge",
    "meepo_treant",
    "meepo_techies"
}

_G.toggle_camera = true

if IsServer() then
    CustomGameEventManager:RegisterListener("meepo_r_select_ability", 
    function(_, keys)
        if not keys then return end
        local player_id = keys.PlayerID
        if player_id == nil then return end
        local player = PlayerResource:GetPlayer(player_id)
        if not player then return end
        local hero = player:GetAssignedHero()
        if not hero then return end
        local modifier = hero:FindModifierByName("modifier_meepo_r")
        if not modifier then return end
        local ability_name = keys.ability_name
        if not ability_name then return end
        modifier:GiveNewAbility(ability_name)
    end)
end

meepo_r = meepo_r or class({})

function meepo_r:Precache(context)
    local particle_list = {
        "particles/meeponegeroi/pudge_oneshot_delay.vpcf",
        "particles/meeponegeroi/pudge_timer.vpcf",
        "particles/meeponegeroi/pudge_fire_hook.vpcf",
        "particles/units/heroes/hero_pudge/pudge_meathook_impact.vpcf",
        "particles/units/heroes/hero_mars/mars_spear_burning_trail.vpcf",
        "particles/econ/items/zeus/arcana_chariot/zeus_arcana_chariot.vpcf",
        "particles/econ/items/zeus/lightning_weapon_fx/zues_immortal_lightning_weapon.vpcf",
        "particles/meeponegeroi/bolt_ground_wetherkill_groundcrack.vpcf",
        "particles/meeponegeroi/zeus_sky_jump_trail.vpcf",
        "particles/meeponegeroi/zeus_sky_jump_charge.vpcf",
        "particles/meeponegeroi/zeus_screen.vpcf",
        "particles/meeponegeroi/zuus_clouds.vpcf",
        "particles/meeponegeroi/amir4an_zeus_god_pre_cast_bolt_sky.vpcf",
        "particles/meeponegeroi/amir4an_zeus_god_pre_cast_bolt_ground.vpcf",
        "particles/meeponegeroi/amir4an_zeus_god_bolt_ground.vpcf",
        "particles/meeponegeroi/amir4an_zeus_god_bolt_lightning.vpcf",
        "particles/units/heroes/hero_shredder/shredder_flame_thrower_tree_afterburn.vpcf",
    }
    for _, particle_name in ipairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function meepo_r:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if caster:HasModifier("modifier_meepo_r") then 
        caster:RemoveModifierByName("modifier_meepo_r")
        local player = PlayerResource:GetPlayer(caster:GetPlayerOwnerID())
        if player then
            CustomGameEventManager:Send_ServerToPlayer(player, "meepo_r_close_panel", {})
        end
        self:EndCooldown()
        return
    end
    caster:AddNewModifier(caster, self, "modifier_meepo_r", {})
end

modifier_meepo_r = class({})
function modifier_meepo_r:IsHidden() return true end
function modifier_meepo_r:IsPurgable() return false end
function modifier_meepo_r:IsPurgeException() return false end
function modifier_meepo_r:RemoveOnDeath() return false end

function modifier_meepo_r:OnCreated()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.player_id = self.parent:GetPlayerOwnerID()
    self.New_Ability = nil
    local player = PlayerResource:GetPlayer(self.player_id)
    if not player then return end
    CustomGameEventManager:Send_ServerToPlayer(player, "meepo_r_panel", {abilities = NEW_ABILITIES})
    self:GetAbility():EndCooldown()
    self:GetAbility():StartCooldown(0.5)
end

function modifier_meepo_r:OnDestroy()
    if not IsServer() then return end
    self:GetAbility():SetActivated(true)
    self:GetAbility():UseResources(false, false, false, true)
end

function modifier_meepo_r:GiveNewAbility(new_ability_name)
    if not IsServer() then return end
    if not new_ability_name or new_ability_name == "" then return end
    local empty_ability = self.parent:FindAbilityByName("meepo_empty2")
    if not empty_ability then return end
    local new_ability = self.parent:FindAbilityByName(new_ability_name)
    if not new_ability then return end
    if self.New_Ability then
        local old_ability = self.parent:FindAbilityByName(self.New_Ability)
        if old_ability then 
            self.parent:SwapAbilities(old_ability:GetAbilityName(), empty_ability:GetAbilityName(), false, true)
        end
    end
    self.parent:SwapAbilities(empty_ability:GetAbilityName(), new_ability:GetAbilityName(), false, true)
    self.New_Ability = new_ability_name
    local player = PlayerResource:GetPlayer(self.player_id)
    if player then
        CustomGameEventManager:Send_ServerToPlayer(player, "meepo_r_close_panel", {})
    end
    self:GetAbility():SetActivated(false)
end

function modifier_meepo_r:RemoveNewAbility()
    if not IsServer() then return end
    if not self.New_Ability then return end
    local empty_ability = self.parent:FindAbilityByName("meepo_empty2")
    if not empty_ability then return end
    local current_ability = self.parent:FindAbilityByName(self.New_Ability)
    if not current_ability then
        self.New_Ability = nil
        return
    end
    self.parent:SwapAbilities(current_ability:GetAbilityName(), empty_ability:GetAbilityName(), false, true)
    self.New_Ability = nil
    self:Destroy()
end

meepo_zeus = meepo_zeus or class({})

function meepo_zeus:CastFilterResultLocation(vLocation)
    if self:GetCaster():HasModifier("modifier_meepo_zeus") then
        if (self:GetCaster():GetAbsOrigin() - vLocation):Length2D() < 400 then
            return UF_FAIL_CUSTOM
        end
    end
end

function meepo_zeus:GetCustomCastErrorLocation(vLocation)
    return "#dota_hud_error_cannot_cast_too_near"
end

function meepo_zeus:GetBehavior()
    if self:GetCaster():HasModifier("modifier_meepo_zeus") then
        return DOTA_ABILITY_BEHAVIOR_AOE + DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_NOT_LEARNABLE + 137438953472
    end
    return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_NOT_LEARNABLE
end

function meepo_zeus:GetCooldown(iLevel)
    if self:GetCaster():HasModifier("modifier_meepo_zeus") then
        return self:GetSpecialValueFor("bolt_cooldown")
    end
    return self.BaseClass.GetCooldown(self, iLevel)
end

function meepo_zeus:GetManaCost(iLevel)
    if self:GetCaster():HasModifier("modifier_meepo_zeus") then
        return self:GetSpecialValueFor("bolt_manacost")
    end
    return self.BaseClass.GetManaCost(self, iLevel)
end

function meepo_zeus:GetAOERadius()
    if self:GetCaster():HasModifier("modifier_meepo_zeus") then
        return self:GetSpecialValueFor("fly_bolt_aoe")
    end
    return 0
end

function meepo_zeus:OnAbilityPhaseStart()
    if not IsServer() then return end
    if self:GetCaster():HasModifier("modifier_meepo_zeus") then
        self:GetCaster():StartGesture(ACT_DOTA_ATTACK)
        return
    end
    if _G.toggle_camera then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID()), "LeapCamera", {})
    end
    self:GetCaster():EmitSound("precast_fly")
    self:GetCaster():StartGesture(ACT_DOTA_CAST_CHAOS_METEOR_ORB)
    self.pcf = ParticleManager:CreateParticle("particles/meeponegeroi/zeus_sky_jump_charge.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
    if _G.chariot_pcf then
        ParticleManager:DestroyParticle(_G.chariot_pcf, true)
        ParticleManager:ReleaseParticleIndex(_G.chariot_pcf)
        _G.chariot_pcf = nil
    end
end

function meepo_zeus:OnAbilityPhaseInterrupted()
    if self:GetCaster():HasModifier("modifier_meepo_zeus") then
        self:GetCaster():FadeGesture(ACT_DOTA_ATTACK)
        return
    end
    self:GetCaster():FadeGesture(ACT_DOTA_CAST_CHAOS_METEOR_ORB)
    self:GetCaster():StopSound("precast_fly")
    self:GetCaster():RemoveModifierByName("modifier_meepo_zeus_transform")
    ParticleManager:DestroyParticle(self.pcf, true)
    if _G.chariot_pcf then
        ParticleManager:DestroyParticle(_G.chariot_pcf, true)
        _G.chariot_pcf = nil
    end
end

function meepo_zeus:GetCastPoint()
    if self:GetCaster():HasModifier("modifier_meepo_zeus") then
        return 0.3
    end
    return self:GetSpecialValueFor("transform_time")
end

function meepo_zeus:GetAbilityTextureName()
    if self:GetCaster():HasModifier("modifier_meepo_zeus") then
        return "zuus_lightning_bolt_immortal"
    end
    return "meeponegeroi/meepo_zeus"
end

function meepo_zeus:OnSpellStart()
    local mod = self:GetCaster():FindModifierByName("modifier_meepo_zeus")
    if mod then
        self:CastBolt()
        return 
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_meepo_zeus", {duration = self:GetSpecialValueFor("duration")})
    _G.chariot_pcf = ParticleManager:CreateParticle("particles/econ/items/zeus/arcana_chariot/zeus_arcana_chariot.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
end

function meepo_zeus:GetCastAnimation()
    return ACT_DOTA_CAST_TORNADO
end

function meepo_zeus:CastBolt()
    local target = self:GetCursorTarget()
    local fly_bolt_aoe = self:GetSpecialValueFor("fly_bolt_aoe")
    local position = self:GetCursorPosition()
    local visual_bolt_start = Vector(position.x + RandomInt(-500, 500), position.y + RandomInt(-500, 500), 2000)
    
    local pcf1 = ParticleManager:CreateParticle("particles/meeponegeroi/amir4an_zeus_god_pre_cast_bolt_sky.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pcf1, 0, visual_bolt_start)
    ParticleManager:SetParticleControl(pcf1, 1, visual_bolt_start)
    ParticleManager:SetParticleControl(pcf1, 26, Vector(200,0,0))

    local pcf = ParticleManager:CreateParticle("particles/meeponegeroi/amir4an_zeus_god_pre_cast_bolt_ground.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pcf, 0, position)
    ParticleManager:SetParticleControl(pcf, 2, Vector(fly_bolt_aoe,0,0))
    ParticleManager:SetParticleControl(pcf, 27, Vector(0,131,255))
    
    if (position - self:GetCaster():GetAbsOrigin()):Length() > 1000 then
        local th = CreateModifierThinker(self:GetCaster(), self, "modifier_invulnerable", {duration = 2}, self:GetCaster():GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
        th:SetAbsOrigin(self:GetCaster():GetAbsOrigin())
        EmitSoundOnEntityForPlayer("fly_secondspell", th, self:GetCaster():GetPlayerID())
    end

    CreateModifierThinker(self:GetCaster(), self, "modifier_meepo_zeus_fly_slow_aura", {duration = 2}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false) 

    local thinker = CreateModifierThinker(self:GetCaster(), self, "modifier_meepo_zeus_truesight", {duration = self:GetSpecialValueFor("sight_duration")}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false) 
    thinker:EmitSound("fly_secondspell")
    Timers:CreateTimer(2,function()
        local targets = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), position, nil, fly_bolt_aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, FIND_CLOSEST, true) 
        ParticleManager:DestroyParticle(pcf, false)
        ParticleManager:ReleaseParticleIndex(pcf)
        local pcf = ParticleManager:CreateParticle("particles/meeponegeroi/amir4an_zeus_god_bolt_ground.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(pcf, 0, position)
        ParticleManager:SetParticleControl(pcf, 2, Vector(fly_bolt_aoe,0,0))
        ParticleManager:SetParticleAlwaysSimulate(pcf)
        ParticleManager:ReleaseParticleIndex(pcf)
        Timers:CreateTimer(0.2,function()
            local trees = GridNav:GetAllTreesAroundPoint(position, fly_bolt_aoe, false)
            for _,tree in pairs(trees) do
                local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_shredder/shredder_flame_thrower_tree_afterburn.vpcf", PATTACH_WORLDORIGIN, nil)
                ParticleManager:SetParticleControl(pcf, 0, tree:GetAbsOrigin())
                ParticleManager:ReleaseParticleIndex(pcf)
                Timers:CreateTimer(8,function()
                    tree:CutDown(DOTA_TEAM_GOODGUYS)
                    tree:CutDown(DOTA_TEAM_BADGUYS)
                end)
            end
            
            local particle = ParticleManager:CreateParticle("particles/meeponegeroi/amir4an_zeus_god_bolt_lightning.vpcf", PATTACH_WORLDORIGIN, target)
            ParticleManager:SetParticleControl(particle, 1, visual_bolt_start)
            ParticleManager:SetParticleControl(particle, 0, position)
            ParticleManager:SetParticleControl(particle, 26, Vector(25,0,0))
            ParticleManager:ReleaseParticleIndex(particle)
            for _,unit in pairs(targets) do
                unit:AddNewModifier(self:GetCaster(), self, "modifier_stunned", {duration = self:GetSpecialValueFor("ministun_duration") * (1 - unit:GetStatusResistance())})
                ApplyDamage({
                    victim = unit,
                    attacker = self:GetCaster(),
                    damage = self:GetSpecialValueFor("bolt_damage") + unit:GetMaxHealth() * self:GetSpecialValueFor("bolt_damage_pct") / 100,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    damage_flags = DOTA_DAMAGE_FLAG_NONE,
                    ability = self
                })
            end
            ParticleManager:DestroyParticle(pcf1, false)
            local thinker = CreateModifierThinker(self:GetCaster(), self, "modifier_meepo_zeus_truesight", {duration = self:GetSpecialValueFor("sight_duration")}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false) 
        end)
    end)
end

modifier_meepo_zeus_truesight = modifier_meepo_zeus_truesight or class({})
function modifier_meepo_zeus_truesight:IsPurgable() return false end
function modifier_meepo_zeus_truesight:IsPurgeException() return false end
function modifier_meepo_zeus_truesight:RemoveOnDeath() return true end
function modifier_meepo_zeus_truesight:IsHidden() return true end

function modifier_meepo_zeus_truesight:OnCreated(data)
    if not IsServer() then return end
    self.range = data.range or self:GetAbility():GetSpecialValueFor("fly_bolt_aoe")
    AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), data.range or self:GetAbility():GetSpecialValueFor("fly_bolt_aoe"), self:GetDuration(), false)
end

function modifier_meepo_zeus_truesight:CheckState()
    return{
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
end

function modifier_meepo_zeus_truesight:IsAura() return true end
function modifier_meepo_zeus_truesight:GetAuraDuration() return FrameTime() end
function modifier_meepo_zeus_truesight:GetAuraRadius() return self.range end
function modifier_meepo_zeus_truesight:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES end
function modifier_meepo_zeus_truesight:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_meepo_zeus_truesight:GetAuraSearchType() return DOTA_UNIT_TARGET_ALL  end
function modifier_meepo_zeus_truesight:GetModifierAura() return "modifier_truesight" end
function modifier_meepo_zeus_truesight:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    UTIL_Remove(parent)
end

modifier_meepo_zeus_fly_slow_aura = class({})
function modifier_meepo_zeus_fly_slow_aura:IsHidden() return true end
function modifier_meepo_zeus_fly_slow_aura:IsDebuff() return false end
function modifier_meepo_zeus_fly_slow_aura:IsPurgable() return false end
function modifier_meepo_zeus_fly_slow_aura:IsPurgeException() return false end
function modifier_meepo_zeus_fly_slow_aura:IsStunDebuff() return false end
function modifier_meepo_zeus_fly_slow_aura:RemoveOnDeath() return true end
function modifier_meepo_zeus_fly_slow_aura:DestroyOnExpire() return true end
function modifier_meepo_zeus_fly_slow_aura:IsAura() return true end
function modifier_meepo_zeus_fly_slow_aura:GetModifierAura() return "modifier_meepo_zeus_fly_slow_aura_effect" end
function modifier_meepo_zeus_fly_slow_aura:GetAuraRadius() return self:GetAbility():GetSpecialValueFor("fly_bolt_aoe") end
function modifier_meepo_zeus_fly_slow_aura:GetAuraDuration() return 0 end
function modifier_meepo_zeus_fly_slow_aura:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_meepo_zeus_fly_slow_aura:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_meepo_zeus_fly_slow_aura:GetAuraSearchFlags() return 0 end

modifier_meepo_zeus_fly_slow_aura_effect = class({})
function modifier_meepo_zeus_fly_slow_aura_effect:IsHidden() return false end
function modifier_meepo_zeus_fly_slow_aura_effect:IsDebuff() return true end
function modifier_meepo_zeus_fly_slow_aura_effect:IsPurgable() return false end
function modifier_meepo_zeus_fly_slow_aura_effect:IsPurgeException() return false end
function modifier_meepo_zeus_fly_slow_aura_effect:IsStunDebuff() return false end
function modifier_meepo_zeus_fly_slow_aura_effect:RemoveOnDeath() return true end
function modifier_meepo_zeus_fly_slow_aura_effect:DestroyOnExpire() return true end

function modifier_meepo_zeus_fly_slow_aura_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_meepo_zeus_fly_slow_aura_effect:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("bolt_delay_slow")
end

modifier_meepo_zeus = class({})
function modifier_meepo_zeus:IsHidden() return false end
function modifier_meepo_zeus:IsDebuff() return false end
function modifier_meepo_zeus:IsPurgable() return false end
function modifier_meepo_zeus:IsPurgeException() return false end
function modifier_meepo_zeus:IsStunDebuff() return false end
function modifier_meepo_zeus:RemoveOnDeath() return true end
function modifier_meepo_zeus:DestroyOnExpire() return true end

function modifier_meepo_zeus:UpdateParticle(position)
    if self.ground_particle then
        ParticleManager:DestroyParticle(self.ground_particle, false)
        ParticleManager:ReleaseParticleIndex(self.ground_particle)
    end
    self.ground_particle = ParticleManager:CreateParticle("particles/meeponegeroi/bolt_ground_wetherkill_groundcrack.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(self.ground_particle, 0, position)
    ParticleManager:SetParticleControl(self.ground_particle, 1, position)
    ParticleManager:SetParticleControl(self.ground_particle, 2, Vector(0,0,0))
end

function modifier_meepo_zeus:OnCreated()
    self.fly_time = 1.5
    self.fog_reweal_delay = 0.5
    
    self.duration_thinker = 0

    self.fly_to_sky = false

    self.turn_rate = 120
    self:StartIntervalThink(0.01)
    
    self.target_vision_range = 5000
    if IsClient() then
        Convars:SetInt("r_farz", 10000)
    end
    if not IsServer() then return end
    self.target_hero_high = 2700

    self.current_angle = self:GetParent():GetAnglesAsVector().y
    self.target_angle = self.current_angle
    self.ground_high_start = GetGroundHeight(self:GetCaster():GetAbsOrigin(), self:GetParent())
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_5)
    self:GetCaster():Stop()
    self:GetAbility():EndCooldown()
    self:GetAbility():StartCooldown(1.5)

    local position = self:GetParent():GetAbsOrigin()
    local particle = ParticleManager:CreateParticle("particles/meeponegeroi/zeus_sky_jump_trail.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), true)
    self:AddParticle(particle, false, false, -1, false, false)
    ParticleManager:DestroyParticle(self:GetAbility().pcf, false)

    if _G.toggle_camera then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID()), "ToggleCameraFollow", {anim_time = self.fly_time, ground_high = GetGroundHeight(self:GetCaster():GetAbsOrigin(), self:GetCaster())})
        self:GetCaster():StartGestureWithPlaybackRate(ACT_DOTA_FLAIL,1 / 2)
        Timers:CreateTimer(0.53 * 2,function()
            self:GetCaster():FadeGesture(ACT_DOTA_FLAIL)
            self:GetCaster():StartGestureWithPlaybackRate(ACT_DOTA_SPAWN,0.8)
        end)
    end
    if not self:ApplyHorizontalMotionController() then
        if _G.toggle_camera then
            CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID()), "ToggleCameraFollow", {anim_time = 1.5, ground_high = GetGroundHeight(self:GetCaster():GetAbsOrigin(), self:GetCaster())})
        end
        self:Destroy()
        return
    end
    if not self:ApplyVerticalMotionController() then
        if _G.toggle_camera then
            CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID()), "ToggleCameraFollow", {anim_time = 1.5, ground_high = GetGroundHeight(self:GetCaster():GetAbsOrigin(), self:GetCaster())})
        end
        self:Destroy()
        return
    end
    self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_meepo_zeus_vision", {duration = self:GetDuration()})
end

function modifier_meepo_zeus:UpdateHorizontalMotion(me, dt)
    self:TurnLogic( dt )
    if not self.FlyToPosition then
        return
    end
    local position = self:GetParent():GetAbsOrigin()
    local direction = (self.FlyToPosition - position):Normalized()
    local relative_position = self.start_position + self.FlyLengh * (1 - EaseInCubic(0, 1, self:GetRemainingTime() / self.fly_time))
    local targt_high = EaseInCubic(0, self.target_hero_high, self:GetRemainingTime() / self.fly_time)
    self:GetParent():SetAbsOrigin(relative_position)
end

function modifier_meepo_zeus:UpdateVerticalMotion(me, dt)
    local pos = self:GetParent():GetAbsOrigin()
    if self.FlyToPosition then
        pos_z = EaseOutCubic(self.ground_high_end, self.target_hero_high, (self:GetRemainingTime() / self.fly_time))
        pos.z = pos_z
        self:GetParent():SetAbsOrigin(pos)
        return
    end
    local pos_z
    if (self:GetElapsedTime() / self.fly_time) < 1 then
        pos_z = EaseOutCubic(self.ground_high_start, self.target_hero_high, (self:GetElapsedTime() / self.fly_time))
    end
    if pos_z then
        pos.z = pos_z
        self:GetParent():SetAbsOrigin(pos)
    else
        self.fly_to_sky = true
    end
end

function modifier_meepo_zeus:OnIntervalThink()
    self.duration_thinker = self.duration_thinker + 0.01
    if IsClient() then
        if self.duration_thinker > self.fog_reweal_delay then
            local t = self.fly_time - self.fog_reweal_delay
            if self.duration_thinker < (self.fly_time + self.fog_reweal_delay) then
                local target_fog_high = EaseOutCubic(1000, 5000, self.duration_thinker - self.fog_reweal_delay)
                Convars:SetInt("dota_fog_offset", target_fog_high)
            elseif self:GetRemainingTime() < self.fly_time then
                local target_fog_high = EaseOutCubic(1000, 5000, self:GetRemainingTime() / self.fly_time)
                Convars:SetInt("dota_fog_offset", target_fog_high)
            end
        end
    end
    if self.FlyToPosition then
        return
    end
    
    if IsServer() then
        if not self.FlyToPosition then
            if self:GetRemainingTime() < (self.fly_time + 0.1) then
                local caster = self:GetCaster()
                self:SetTargetFlyToPosition(self:GetCaster():GetAbsOrigin())
                if _G.toggle_camera then
                    CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(caster:GetPlayerOwnerID()), "ToggleCameraFollow", {anim_time = self.fly_time})
                end
                caster:StartGestureWithPlaybackRate(ACT_DOTA_FLAIL,1 / 2)
                Timers:CreateTimer(0.53 * 2,function()
                    caster:FadeGesture(ACT_DOTA_FLAIL)
                    caster:StartGestureWithPlaybackRate(ACT_DOTA_SPAWN,0.8)
                end)
            end
        end
        if self.duration_thinker < self.fly_time then
            self:GetCaster():SetModelScale(EaseOutCubic(1, 2, self.duration_thinker))
        elseif self:GetRemainingTime() < self.fly_time then
            self:GetCaster():SetModelScale(EaseOutCubic(1, 2, self:GetRemainingTime() / self.fly_time))
            ParticleManager:SetParticleControl(self.ground_particle, 2, Vector(self:GetRemainingTime() / self.fly_time,0,0))
        end
        return
    end
end

function modifier_meepo_zeus:OnDestroy()
    if IsClient() then
        Convars:SetInt("dota_fog_offset", 1000)
        Convars:SetInt("r_farz", 6000)
    end
    if not IsServer() then return end
    self:GetCaster():SetModelScale(1.2)
    self:GetAbility():UseResources(false, false, false, true)
    if self.ground_particle then
        ParticleManager:DestroyParticle(self.ground_particle, false)
    end
    if _G.chariot_pcf then
        ParticleManager:DestroyParticle(_G.chariot_pcf, true)
        _G.chariot_pcf = nil
    end
    FindClearSpaceForUnit(self:GetCaster(), self:GetCaster():GetAbsOrigin(), false)
    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_meepo_r")
    if mod and not mod:IsNull() then 
        mod:RemoveNewAbility()
    end
end

function modifier_meepo_zeus:SetTargetFlyToPosition(position)
    if self.FlyToPosition then
        return
    end
    if not position then
        local position = self:GetCaster():GetAbsOrigin()
        self:UpdateParticle(position)
        self.FlyToPosition = position
        self.start_position = self:GetCaster():GetAbsOrigin()
        self.FlyLengh = (position - self:GetCaster():GetAbsOrigin())
        self:SetDuration(self.fly_time, true)
        self:GetParent():RemoveModifierByName("modifier_meepo_zeus_vision")
        self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_meepo_zeus_vision", {duration = self:GetRemainingTime()})
        self.ground_high_end = GetGroundHeight(position, self:GetParent())
        self.ground_high_start = GetGroundHeight(self:GetCaster():GetAbsOrigin(), self:GetParent())
        self.fly_to_sky = true
        return
    end
    self.start_position = self:GetCaster():GetAbsOrigin()
    self.fly_time = 1.5
    self.FlyToPosition = position
    self.FlyLengh = (position - self:GetCaster():GetAbsOrigin())
    self:SetDuration(self.fly_time, true)
    self:GetParent():RemoveModifierByName("modifier_meepo_zeus_vision")
    self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_meepo_zeus_vision", {duration = self:GetRemainingTime()})
    self.fly_to_sky = true
    self.ground_high_end = GetGroundHeight(position, self:GetParent())
    
    self.ground_high_start = GetGroundHeight(self:GetCaster():GetAbsOrigin(), self:GetParent())

    self:UpdateParticle(position)
end

function modifier_meepo_zeus:SetDirection( location )
    local dir = ((location-self:GetParent():GetOrigin())*Vector(1,1,0)):Normalized()
    self.target_angle = VectorToAngles( dir ).y
    self.face_target = false
end

function modifier_meepo_zeus:TurnLogic( dt )
    if self.face_target then return end
    if not self.fly_to_sky then return end
    local angle_diff = AngleDiff( self.current_angle, self.target_angle )
    local turn_speed = self.turn_rate*dt
    local sign = -1
    if angle_diff<0 then sign = 1 end
    if math.abs( angle_diff )<1.1*turn_speed then
        self.current_angle = self.target_angle
        self.face_target = true
    else
        self.current_angle = self.current_angle + sign*turn_speed
    end
    local angles = self:GetParent():GetAnglesAsVector()
    self:GetParent():SetLocalAngles( angles.x, self.current_angle, angles.z )
end

function modifier_meepo_zeus:CheckState()
    return {
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_MUTED] = true,
        [MODIFIER_STATE_FORCED_FLYING_VISION] = true,
        
        [MODIFIER_STATE_COMMAND_RESTRICTED] = self.FlyToPosition or not self.fly_to_sky or nil,
    }
end

function modifier_meepo_zeus:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_CAST_RANGE_BONUS,
        -- MODIFIER_PROPERTY_VISUAL_Z_DELTA,
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
        MODIFIER_PROPERTY_DISABLE_TURNING,
        MODIFIER_EVENT_ON_ORDER,
    }
end

function modifier_meepo_zeus:OnOrder( data )
    if data.unit~=self:GetParent() then return end
    if data.order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION or data.order_type==DOTA_UNIT_ORDER_MOVE_TO_DIRECTION then
        self:SetDirection( data.new_pos )
    elseif data.order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET or data.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET then
        self:SetDirection( data.target:GetOrigin() )
    elseif data.order_type==DOTA_UNIT_ORDER_CAST_POSITION then
        self:SetDirection( data.new_pos )
    end 
end

function modifier_meepo_zeus:GetModifierDisableTurning()
    return 1
end

function modifier_meepo_zeus:GetModifierCastRangeBonus()
    return 8000
end

function modifier_meepo_zeus:GetActivityTranslationModifiers()
    return "lightning"
end

modifier_meepo_zeus_vision = class({})
function modifier_meepo_zeus_vision:IsHidden() return true end
function modifier_meepo_zeus_vision:IsDebuff() return false end
function modifier_meepo_zeus_vision:IsPurgable() return false end
function modifier_meepo_zeus_vision:IsPurgeException() return false end
function modifier_meepo_zeus_vision:IsStunDebuff() return false end
function modifier_meepo_zeus_vision:RemoveOnDeath() return true end
function modifier_meepo_zeus_vision:DestroyOnExpire() return true end

function modifier_meepo_zeus_vision:OnCreated()
    self.fly_time = self:GetDuration() == 30 and 1.5 or self:GetDuration()
    self.target_vision_range = 5000
end

function modifier_meepo_zeus_vision:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_BONUS_DAY_VISION,
        MODIFIER_PROPERTY_BONUS_NIGHT_VISION
    }
end

function modifier_meepo_zeus_vision:GetBonusDayVision()
    local start = 0
    if self:GetRemainingTime() < self.fly_time then
        return min(EaseOutCubic(start, self.target_vision_range, self:GetRemainingTime()), self.target_vision_range)
    elseif self:GetElapsedTime() < self.fly_time then
        return min(EaseOutCubic(start, self.target_vision_range, self:GetElapsedTime()), self.target_vision_range)
    end
    return self.target_vision_range
end

function modifier_meepo_zeus_vision:GetBonusNightVision()
    local start = 0
    if self:GetRemainingTime() < self.fly_time then
        return min(EaseOutCubic(start, self.target_vision_range, self:GetRemainingTime()), self.target_vision_range)
    elseif self:GetElapsedTime() < self.fly_time then
        return min(EaseOutCubic(start, self.target_vision_range, self:GetElapsedTime()), self.target_vision_range)
    end
    return self.target_vision_range + start
end

meepo_pudge = meepo_pudge or class({})
meepo_pudge.hooks = {}

function meepo_pudge:GetBehavior()
    if self:GetCaster():HasModifier("modifier_meepo_pudge_hoodwink") then
        return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IMMEDIATE + 137438953472
    end
    return self.BaseClass.GetBehavior(self)
end

function meepo_pudge:OnSpellStart()
    if not IsServer() then return end
    local point = self:GetCursorPosition()
    local duration = self:GetSpecialValueFor( "duration" )
    if self:GetCaster():HasModifier("modifier_meepo_pudge_hoodwink") then 
        local mod = self:GetCaster():FindModifierByName("modifier_meepo_pudge_hoodwink")
        if mod then 
            mod:Destroy()
        end
        return
    end
    self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_meepo_pudge_hoodwink", {duration = duration, x = point.x, y = point.y})
    self:EndCooldown()
    self:StartCooldown(1)
end

modifier_meepo_pudge_hoodwink = class({})
function modifier_meepo_pudge_hoodwink:IsHidden() return true end
function modifier_meepo_pudge_hoodwink:IsPurgable() return false end
function modifier_meepo_pudge_hoodwink:OnCreated( kv )
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.team = self.parent:GetTeamNumber()
    self.charge = self:GetAbility():GetSpecialValueFor( "max_charge_time" )
    self.damage = self:GetAbility():GetSpecialValueFor( "max_damage" )
    self.turn_rate = 120
    self.interval = 0.03
    self.projectile_range = self:GetAbility():GetSpecialValueFor( "hook_distance" ) + self:GetCaster():GetCastRangeBonus()
    self.projectile_width = self:GetAbility():GetSpecialValueFor("hook_width")
    if not IsServer() then return end
    self:StartIntervalThink(self.interval)
    local vec = Vector( kv.x, kv.y, 0 )
    self:SetDirection( vec )
    self.current_dir = self.target_dir
    self.face_target = true
    self.parent:SetForwardVector( self.current_dir )
    self.max_charge = false
    self.turn_speed = self.interval*self.turn_rate
    local effect_cast = ParticleManager:CreateParticle( "particles/meeponegeroi/pudge_oneshot_delay.vpcf", PATTACH_POINT_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControl( effect_cast, 0, self:GetParent():GetOrigin() )
    ParticleManager:SetParticleControlEnt( effect_cast, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
    self:AddParticle( effect_cast, false, false, -1, false, false )
    self.parent:EmitSound("Hero_Axe.JungleWeapon.Dunk")
    local Player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerID())
    --CustomGameEventManager:Send_ServerToPlayer(Player, "open_pudge_skill", {time = self.charge, full_time = self:GetDuration()} )
    self:GetCaster():StartGestureWithPlaybackRate(ACT_DOTA_OVERRIDE_ABILITY_1, 0.05)
end

function modifier_meepo_pudge_hoodwink:OnDestroy()
    if not IsServer() then return end
    local Player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerID())
    --CustomGameEventManager:Send_ServerToPlayer(Player, "close_pudge_skill", {} )
    if self:GetParent():IsIllusion() and not self:GetParent():IsAlive() then
        StopSoundOn("Hero_Hoodwink.Sharpshooter.Channel",self.parent)
        return 
    end
    self:GetParent():FadeGesture(ACT_DOTA_OVERRIDE_ABILITY_1)
    self:GetParent():StartGestureWithPlaybackRate(ACT_DOTA_OVERRIDE_ABILITY_1, 3)
    local direction = self.current_dir
    StopSoundOn("Hero_Axe.JungleWeapon.Dunk",self.parent)
    self:Shoot()
end

function modifier_meepo_pudge_hoodwink:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_ORDER,
        MODIFIER_PROPERTY_DISABLE_TURNING,
        MODIFIER_PROPERTY_MOVESPEED_LIMIT,
    }
end

function modifier_meepo_pudge_hoodwink:OnOrder( params )
    if params.unit~=self:GetParent() then return end
    if params.order_type == DOTA_UNIT_ORDER_STOP or params.order_type == DOTA_UNIT_ORDER_HOLD_POSITION or params.order_type == DOTA_UNIT_ORDER_CONTINUE then
        if self:GetAbility():IsFullyCastable() then
            self:Destroy()
            self:GetParent():Stop()
        end
        return
    end
    if params.order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION or
        params.order_type==DOTA_UNIT_ORDER_MOVE_TO_DIRECTION
    then
        self:SetDirection( params.new_pos )
    elseif 
        params.order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET or
        params.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET
    then
        self:SetDirection( params.target:GetOrigin() )
    end
end

function modifier_meepo_pudge_hoodwink:IllusionScepterDirection( target )
    self:SetDirection(target:GetOrigin())
end

function modifier_meepo_pudge_hoodwink:GetModifierMoveSpeed_Limit()
    return 0.1
end

function modifier_meepo_pudge_hoodwink:GetModifierTurnRate_Percentage()
    return -self.turn_rate
end

function modifier_meepo_pudge_hoodwink:GetModifierDisableTurning()
    return 1
end

function modifier_meepo_pudge_hoodwink:CheckState()
    return
    { 
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_MUTED] = true,
    }
end

function modifier_meepo_pudge_hoodwink:SetDirection( vec )
    if vec.x == self:GetCaster():GetAbsOrigin().x and vec.y == self:GetCaster():GetAbsOrigin().y then 
        vec = self:GetCaster():GetAbsOrigin() + 100*self:GetCaster():GetForwardVector()
    end
    self.target_dir = ((vec-self.parent:GetOrigin())*Vector(1,1,0)):Normalized()
    self.face_target = false
end

function modifier_meepo_pudge_hoodwink:TurnLogic()
    if self.face_target then return end
    local current_angle = VectorToAngles( self.current_dir ).y
    local target_angle = VectorToAngles( self.target_dir ).y
    local angle_diff = AngleDiff( current_angle, target_angle )
    local sign = -1
    if angle_diff<0 then sign = 1 end
    if math.abs( angle_diff )<1.1*self.turn_speed then
        self.current_dir = self.target_dir
        self.face_target = true
    else
        self.current_dir = RotatePosition( Vector(0,0,0), QAngle(0, sign*self.turn_speed, 0), self.current_dir )
    end
    local a = self.parent:IsCurrentlyHorizontalMotionControlled()
    local b = self.parent:IsCurrentlyVerticalMotionControlled()
    if not (a or b) then
        self.parent:SetForwardVector( self.current_dir )
    end
end

function modifier_meepo_pudge_hoodwink:UpdateStack()
    local pct = math.min(1, (math.min( self:GetElapsedTime(), self.charge )/self.charge))
    pct = math.floor( pct*100 )
    self:SetStackCount( pct )
end

function modifier_meepo_pudge_hoodwink:UpdateEffect()
    local startpos = self.parent:GetAbsOrigin()
    local endpos = startpos + self.current_dir * self.projectile_range
    ParticleManager:SetParticleControl( self.effect_cast, 0, startpos )
    ParticleManager:SetParticleControl( self.effect_cast, 1, endpos )
end

function modifier_meepo_pudge_hoodwink:OnIntervalThink()
    if not IsServer() then
        self:UpdateStack()
        return
    end
    self:UpdateStack()
    local Player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerID())
    --CustomGameEventManager:Send_ServerToPlayer(Player, "animate_progress_pudge", {percent = self:GetStackCount(), time = self:GetElapsedTime(), full_time = self:GetDuration()} )
    self:TurnLogic()
    local startpos = self.parent:GetOrigin()
    local visions = self.projectile_range/self.projectile_width
    local delta = self.parent:GetForwardVector() * self.projectile_width
    if not self.charged and self:GetElapsedTime()>self.charge then
        self.charged = true
        self.parent:EmitSound("Hero_Hoodwink.Sharpshooter.MaxCharge")
    end
    local remaining = self:GetRemainingTime()
    local seconds = math.ceil( remaining )
    local isHalf = (seconds-remaining)>0.5
    if isHalf then seconds = seconds-1 end
    if self.half~=isHalf then
        self.half = isHalf
        local mid = 1
        if isHalf then mid = 8 end
        local len = 2
        if seconds<1 then len = 1 if not isHalf then return end end
        local effect_cast = ParticleManager:CreateParticle( "particles/meeponegeroi/pudge_timer.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent() )
        ParticleManager:SetParticleControl( effect_cast, 1, Vector( 1, seconds, mid ) )
        ParticleManager:SetParticleControl( effect_cast, 2, Vector( len, 0, 0 ) )
    end
end

function modifier_meepo_pudge_hoodwink:Shoot(new_pct)
    if not IsServer() then return end
    local direction = self.current_dir
    local pct
    if new_pct == nil then 
        pct = math.min(1, (math.min( self:GetElapsedTime(), self.charge )/self.charge))
    else 
        pct = new_pct
    end
    self:GetAbility():StartHook(pct)
end

function meepo_pudge:StartHook(pct)
    for id, hook in pairs(self.hooks) do
        if hook ~= nil then
            if self.hooks[id].hVictim and not self.hooks[id].hVictim:IsNull() then
                self.hooks[id].hVictim:RemoveModifierByName("modifier_meepo_pudge_custom_debuff")
                if self.hooks[id].hVictim and self.hooks[id].hVictim:GetUnitName() == "npc_dota_pudge_target_hook" then 
                    UTIL_Remove(self.hooks[id].hVictim)
                end

                 if self.hooks[id].thinker then 
                    UTIL_Remove(self.hooks[id].thinker)
                end
            end
            ProjectileManager:DestroyLinearProjectile(id)
        end
    end
    self.hooks = {}
    local caster_position = self:GetCaster():GetOrigin()
    local point = self:GetCaster():GetAbsOrigin() +  self:GetCaster():GetForwardVector() * 5
    local direction = CalculateDirection(point, caster_position)
    self:UseHook(direction, pct)
    if self:GetCaster() and self:GetCaster():IsHero() then
        local hHook = self:GetCaster():GetTogglableWearable( DOTA_LOADOUT_TYPE_WEAPON )
        if hHook ~= nil then
            hHook:AddEffects( EF_NODRAW )
        end
    end
end

function meepo_pudge:UseHook( direction, pct )
    self.hook_damage = pct
    self.hook_speed = self:GetSpecialValueFor( "hook_speed" )
    self.hook_width = self:GetSpecialValueFor( "hook_width" )
    self.hook_distance = self:GetSpecialValueFor( "hook_distance" ) + self:GetCaster():GetCastRangeBonus()
    self.hook_followthrough_constant = 0.65
    self.vision_radius = self:GetSpecialValueFor( "vision_radius" )  
    self.vision_duration = self:GetSpecialValueFor( "vision_duration" )  
    local caster_location = self:GetCaster():GetOrigin()
    local flFollowthroughDuration = ( self.hook_distance / self.hook_speed * self.hook_followthrough_constant )
    self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_meepo_pudge_custom", { duration = flFollowthroughDuration } )
    self.vHookOffset = Vector( 0, 0, 96 )
    local vHookTarget = (caster_location + (direction * self.hook_distance)) + self.vHookOffset
    local vKillswitch = Vector( ( ( self.hook_distance / self.hook_speed ) * 2 ), 0, 0 )

    local hook_particle = ParticleManager:CreateParticle( "particles/meeponegeroi/pudge_fire_hook.vpcf", PATTACH_CUSTOMORIGIN, nil )
    ParticleManager:SetParticleAlwaysSimulate( hook_particle )
    ParticleManager:SetParticleControlEnt( hook_particle, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_weapon_chain_rt", self:GetCaster():GetOrigin() + self.vHookOffset, true )
    ParticleManager:SetParticleControl( hook_particle, 1, vHookTarget )
    ParticleManager:SetParticleControl( hook_particle, 2, Vector( self.hook_speed, self.hook_distance, self.hook_width ) )
    ParticleManager:SetParticleControl( hook_particle, 3, vKillswitch )
    ParticleManager:SetParticleControl( hook_particle, 4, Vector( 1, 0, 0 ) )
    ParticleManager:SetParticleControl( hook_particle, 5, Vector( 0, 0, 0 ) )
    ParticleManager:SetParticleControlEnt( hook_particle, 7, self:GetCaster(), PATTACH_CUSTOMORIGIN, nil, self:GetCaster():GetOrigin(), true )

    local thinker = CreateModifierThinker( self:GetCaster(), self, "modifier_invulnerable", {}, self:GetCaster():GetOrigin(), self:GetCaster():GetTeamNumber(), false )
    local info = 
    {
        Ability = self,
        vSpawnOrigin = self:GetCaster():GetOrigin(),
        vVelocity = direction * self.hook_speed,
        fDistance = self.hook_distance,
        fStartRadius = self.hook_width ,
        fEndRadius = self.hook_width ,
        Source = self:GetCaster(),
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_BOTH,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,

    }

    local projectileIndex = ProjectileManager:CreateLinearProjectile( info )

    self.hooks[projectileIndex] = {}
    self.hooks[projectileIndex].particleIndex = hook_particle
    self.hooks[projectileIndex].hook_speed = self.hook_speed
    self.hooks[projectileIndex].hook_width = self.hook_width
    self.hooks[projectileIndex].bRetracting = false
    self.hooks[projectileIndex].hVictim = nil
    self.hooks[projectileIndex].bDiedInHook = false
    self.hooks[projectileIndex].direction = caster_location * (direction * self.hook_distance)
    self.hooks[projectileIndex].start_position = caster_location
    self.hooks[projectileIndex].origin = caster_location
    self.hooks[projectileIndex].distance = 0
    self.hooks[projectileIndex].proj_location = nil
    self.hooks[projectileIndex].thinker = thinker
    self.hooks[projectileIndex].thinker:EmitSound("Hero_Pudge.AttackHookExtend")
    local mod = self:GetCaster():FindModifierByName("modifier_meepo_r")
    if mod and not mod:IsNull() then 
        mod:RemoveNewAbility()
    end
end


function meepo_pudge:OnProjectileHitHandle( target, position, projectileIndex )
    if not IsServer() then return end
    local caster = self:GetCaster()
    if target == caster then return false end
    if not self.hooks[projectileIndex].thinker or  self.hooks[projectileIndex].thinker:IsNull() then return end
    if self.hooks[projectileIndex] == nil then return true end
    if self.hooks[projectileIndex].bRetracting == false then
        if target ~= nil and ( not ( target:IsCreep() or target:IsConsideredHero() ) ) then
            return false
        end
        if target and target:GetUnitName() == "npc_dota_bounty_hunter_gold_bag" then return false end
        local bTargetPulled = false
        if target ~= nil then
            local modifier_meepo_pudge_custom_cooldown_talent = self:GetCaster():FindModifierByName("modifier_meepo_pudge_custom_cooldown_talent")
            if modifier_meepo_pudge_custom_cooldown_talent then
                modifier_meepo_pudge_custom_cooldown_talent:SetStackCount(1)
            end
            if target:HasModifier("modifier_meepo_pudge_custom_debuff") then 
                return false
            end
            self.hooks[projectileIndex].thinker:StopSound("Hero_Pudge.AttackHookExtend")
            if self:GetCaster():HasModifier("modifier_meepo_pudge_custom") then 
                self:GetCaster():RemoveModifierByName("modifier_meepo_pudge_custom")
            end
            target:EmitSound("Hero_Pudge.AttackHookImpact")
            local distance = (target:GetAbsOrigin() - self.hooks[projectileIndex].start_position )
            distance.z = 0
            local direction = distance:Normalized()
            distance = distance:Length2D()
            local flFollowthroughDuration = ( distance / self:GetSpecialValueFor("hook_speed") ) + 0.1
            target:AddNewModifier( self:GetCaster(), self, "modifier_meepo_pudge_custom_debuff", {duration = flFollowthroughDuration} )
 
            if target:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
                local damage = self.hook_damage
                local damage_table = {  victim = target, attacker = self:GetCaster(), damage = target:GetMaxHealth() * damage, damage_type = DAMAGE_TYPE_PURE, ability = self, damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION }
                ApplyDamage( damage_table )
                local modifier_pudge_hook_cooldown = self:GetCaster():FindModifierByName("modifier_pudge_hook_cooldown")
                if modifier_pudge_hook_cooldown and target:IsRealHero() then
                    modifier_pudge_hook_cooldown:HookHit()
                end
                if not target:IsAlive() then 
                    self.hooks[projectileIndex].bDiedInHook = true 
                end
                if not target:IsMagicImmune() then target:Interrupt() end
                local nFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_pudge/pudge_meathook_impact.vpcf", PATTACH_CUSTOMORIGIN, target )
                ParticleManager:SetParticleControlEnt( nFXIndex, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetOrigin(), true )
                ParticleManager:ReleaseParticleIndex( nFXIndex )
            end
            AddFOWViewer( self:GetCaster():GetTeamNumber(), target:GetOrigin(), self.vision_radius, self.vision_duration, false )
            if target:GetUnitName() ~= "boss_1_pve" and target:GetUnitName() ~= "boss_2_pve" and target:GetUnitName() ~= "boss_3_pve" and target:GetUnitName() ~= "boss_4_pve" and target:GetUnitName() ~= "boss_5_pve" and target:GetUnitName() ~= "boss_6_pve" and target:GetUnitName() ~= "boss_3" and target:GetUnitName() ~= "boss_5" then
                self.hooks[projectileIndex].hVictim = target
                bTargetPulled = true
            end
        end
        if self.hooks[projectileIndex].hVictim == nil then
            local dummy = CreateUnitByName("npc_dota_pudge_target_hook", position, false, nil, nil, self:GetCaster():GetTeamNumber())
            if dummy then
                dummy:AddNewModifier(self:GetCaster(), self, "modifier_meepo_pudge_thinker", {})
                self.hooks[projectileIndex].hVictim = dummy
                target = dummy
            end
        end
        local vHookPos = self.hooks[projectileIndex].direction
        local flPad = self:GetCaster():GetPaddedCollisionRadius()
        if target ~= nil then
            vHookPos = target:GetOrigin()
            flPad = flPad + target:GetPaddedCollisionRadius()
        end
        local vVelocity = self.hooks[projectileIndex].start_position - vHookPos
        vVelocity.z = 0.0
        local flDistance = vVelocity:Length2D() - flPad
        vVelocity = vVelocity:Normalized() * self.hook_speed
        if bTargetPulled then
            ParticleManager:SetParticleControlEnt( self.hooks[projectileIndex].particleIndex, 0, self:GetCaster(), PATTACH_ABSORIGIN, "attach_weapon_chain_rt", self.hooks[projectileIndex].start_position + self.vHookOffset, true )
            ParticleManager:SetParticleControl( self.hooks[projectileIndex].particleIndex, 0, self.hooks[projectileIndex].start_position + self.vHookOffset )
            ParticleManager:SetParticleControlEnt( self.hooks[projectileIndex].particleIndex, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetOrigin() + self.vHookOffset, true )
            ParticleManager:SetParticleControl( self.hooks[projectileIndex].particleIndex, 4, Vector( 0, 0, 0 ) )
            ParticleManager:SetParticleControl( self.hooks[projectileIndex].particleIndex, 5, Vector( 1, 0, 0 ) )
        else
            ParticleManager:SetParticleControlEnt( self.hooks[projectileIndex].particleIndex, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_weapon_chain_rt", self:GetCaster():GetOrigin() + self.vHookOffset, true);
        end

        self.hooks[projectileIndex].thinker:EmitSound("Hero_Pudge.AttackHookRetract")

        if self:GetCaster():IsAlive() then
            self:GetCaster():RemoveGesture( ACT_DOTA_OVERRIDE_ABILITY_1 );
            self:GetCaster():StartGesture( ACT_DOTA_CHANNEL_ABILITY_1 );
        end

        self.hooks[projectileIndex].bRetracting = true

        local info = 
        {
            Ability = self,
            vSpawnOrigin = vHookPos,
            vVelocity = vVelocity,
            fDistance = flDistance,
            Source = self:GetCaster(),
        }

        local back_proj = ProjectileManager:CreateLinearProjectile( info )
        self.hooks[back_proj] = {}
        self.hooks[back_proj].hook_speed = self.hooks[projectileIndex].hook_speed
        self.hooks[back_proj].hook_width = self.hooks[projectileIndex].hook_width
        self.hooks[back_proj].particleIndex = self.hooks[projectileIndex].particleIndex
        self.hooks[back_proj].bRetracting =  self.hooks[projectileIndex].bRetracting
        self.hooks[back_proj].hVictim = self.hooks[projectileIndex].hVictim
        self.hooks[back_proj].bDiedInHook = self.hooks[projectileIndex].bDiedInHook
        self.hooks[back_proj].direction = self.hooks[projectileIndex].direction
        self.hooks[back_proj].start_position = self.hooks[projectileIndex].start_position
        self.hooks[back_proj].thinker = self.hooks[projectileIndex].thinker 
        self.hooks[back_proj].origin = vHookPos
        self.hooks[back_proj].distance = 0
        self.hooks[back_proj].proj_location = position
        self.hooks[projectileIndex] = nil
    else
        if self:GetCaster() and self:GetCaster():IsHero() then
            local hHook = self:GetCaster():GetTogglableWearable( DOTA_LOADOUT_TYPE_WEAPON )
            if hHook ~= nil then
                hHook:RemoveEffects( EF_NODRAW )
            end
        end

        if self.hooks[projectileIndex].hVictim ~= nil and not self.hooks[projectileIndex].hVictim:IsNull() then
            local vFinalHookPos = position
            self.hooks[projectileIndex].hVictim:InterruptMotionControllers( true )
            self.hooks[projectileIndex].thinker:StopSound("Hero_Pudge.AttackHookRetract")
            self.hooks[projectileIndex].hVictim:RemoveModifierByName( "modifier_meepo_pudge_custom_debuff" )
            local vVictimPosCheck = self.hooks[projectileIndex].hVictim:GetOrigin() - vFinalHookPos 
            local flPad = self:GetCaster():GetPaddedCollisionRadius() + self.hooks[projectileIndex].hVictim:GetPaddedCollisionRadius()
            if vVictimPosCheck:Length2D() > flPad then
                local check_dir = (self.hooks[projectileIndex].start_position - self.hooks[projectileIndex].hVictim:GetAbsOrigin()):Normalized()
                local origin = self.hooks[projectileIndex].start_position + (check_dir * 75)
                origin.z = 0
                FindClearSpaceForUnit( self.hooks[projectileIndex].hVictim, origin, false )
                local angel =(self.hooks[projectileIndex].start_position - self.hooks[projectileIndex].hVictim:GetAbsOrigin())
                angel.z = 0.0
                angel = angel:Normalized()
                self.hooks[projectileIndex].hVictim:SetForwardVector(angel)
            end
        end

        if hVictim then
            if not self.hooks[projectileIndex].hVictim:IsNull() and self.hooks[projectileIndex].hVictim:GetUnitName() == "npc_dota_pudge_target_hook" then 
                UTIL_Remove(self.hooks[projectileIndex].hVictim)
            end
        end

        self.hooks[projectileIndex].thinker:StopSound("Hero_Pudge.AttackHookRetract")
        self.hooks[projectileIndex].thinker:StopSound("Hero_Pudge.AttackHookExtend")
        UTIL_Remove(self.hooks[projectileIndex].thinker)
        self.hooks[projectileIndex].hVictim = nil
        ParticleManager:DestroyParticle( self.hooks[projectileIndex].particleIndex, true )
        self:GetCaster():EmitSound("Hero_Pudge.AttackHookRetractStop")
    end

    return true
end

function meepo_pudge:OnProjectileThinkHandle( projectileIndex )
    if not IsServer() then return end
    if self.hooks[projectileIndex] then
        if not self.hooks[projectileIndex].thinker or self.hooks[projectileIndex].thinker:IsNull() then return end
        local position = ProjectileManager:GetLinearProjectileLocation( projectileIndex )
        self.hooks[projectileIndex].thinker:SetAbsOrigin(position)
        if self.hooks[projectileIndex].bRetracting then
            local caster = self:GetCaster()
            local speed = self.hooks[projectileIndex].hook_speed or 0
            local width = self.hooks[projectileIndex].hook_width or 0
            local position = ProjectileManager:GetLinearProjectileLocation( projectileIndex )
            self.hooks[projectileIndex].thinker:SetAbsOrigin(position)
            if self.hooks[projectileIndex].hVictim then
                local check_dir_2 = (self.hooks[projectileIndex].start_position - self.hooks[projectileIndex].hVictim:GetAbsOrigin()):Normalized()
                self.hooks[projectileIndex].hVictim:SetOrigin(GetGroundPosition(position, self.hooks[projectileIndex].hVictim))
                self.hooks[projectileIndex].hVictim:SetForwardVector(check_dir_2)
                local vFinalHookPos = self.hooks[projectileIndex].start_position 
                local vVictimPosCheck = vFinalHookPos - self.hooks[projectileIndex].hVictim:GetOrigin() 
                local flPad = self:GetCaster():GetPaddedCollisionRadius() + self.hooks[projectileIndex].hVictim:GetPaddedCollisionRadius()
                if vVictimPosCheck:Length2D() < flPad then
                    local check_dir = (self.hooks[projectileIndex].start_position - self.hooks[projectileIndex].hVictim:GetAbsOrigin()):Normalized()
                    local origin = self.hooks[projectileIndex].start_position + (check_dir * 150)
                    origin.z = 0
                    FindClearSpaceForUnit( self.hooks[projectileIndex].hVictim, origin, false )
                    local angel = (self.hooks[projectileIndex].start_position - self.hooks[projectileIndex].hVictim:GetAbsOrigin())
                    angel.z = 0.0
                    angel = angel:Normalized()
                    self.hooks[projectileIndex].hVictim:SetForwardVector(angel)
                    self.hooks[projectileIndex].hVictim:InterruptMotionControllers( true )
                    self.hooks[projectileIndex].hVictim:RemoveModifierByName( "modifier_meepo_pudge_custom_debuff" )
                    if self.hooks[projectileIndex].hVictim:GetUnitName() == "npc_dota_pudge_target_hook" then
                        UTIL_Remove(self.hooks[projectileIndex].hVictim)
                    end
                end
            end
            ParticleManager:SetParticleControl(self.hooks[projectileIndex].particleIndex, 1, self:GetCaster():GetAbsOrigin())
        else
            local distance = (self.hooks[projectileIndex].origin - position):Length2D()
            local direction = (position - self.hooks[projectileIndex].origin):Normalized()
            self.hooks[projectileIndex].origin = position
            self.hooks[projectileIndex].distance = self.hooks[projectileIndex].distance + distance
            if self.hooks[projectileIndex].distance >= 150 then 
                self.hooks[projectileIndex].distance = 0
                CreateModifierThinker(self:GetCaster(), self, "modifier_meepo_pudge_thinker_effect", {duration = 5, x = direction.x, y = direction.y}, position, self:GetCaster():GetTeamNumber(), false)
            end
        end
    end
end

function meepo_pudge:OnOwnerDied()
    self:GetCaster():RemoveGesture( ACT_DOTA_OVERRIDE_ABILITY_1 );
    self:GetCaster():RemoveGesture( ACT_DOTA_CHANNEL_ABILITY_1 );
end

modifier_meepo_pudge_custom = class({})
function modifier_meepo_pudge_custom:IsHidden() return true end
function modifier_meepo_pudge_custom:IsPurgable() return false end
function modifier_meepo_pudge_custom:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
    }
end

modifier_meepo_pudge_custom_debuff = class({})
function modifier_meepo_pudge_custom_debuff:IsDebuff() return true end
function modifier_meepo_pudge_custom_debuff:IsPurgable() return false end
function modifier_meepo_pudge_custom_debuff:RemoveOnDeath() return false end

function modifier_meepo_pudge_custom_debuff:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), false)
    local angel = (self:GetCaster():GetAbsOrigin() - self:GetParent():GetAbsOrigin())
    angel.z = 0.0
    angel = angel:Normalized()
    self:GetParent():SetForwardVector(angel)
    local caster = self:GetCaster()
end

function modifier_meepo_pudge_custom_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
    }
end

function modifier_meepo_pudge_custom_debuff:GetOverrideAnimation( params )
    return ACT_DOTA_FLAIL
end

function modifier_meepo_pudge_custom_debuff:CheckState()
    if self:GetCaster() ~= nil and self:GetParent() ~= nil then
        if self:GetCaster():GetTeamNumber() ~= self:GetParent():GetTeamNumber() and ( not self:GetParent():IsMagicImmune() ) then
            return
            {
                [MODIFIER_STATE_STUNNED] = true,
            }
        end
    end
end

modifier_meepo_pudge_thinker_effect = class({})
function modifier_meepo_pudge_thinker_effect:IsHidden() return true end
function modifier_meepo_pudge_thinker_effect:IsPurgable() return false end
function modifier_meepo_pudge_thinker_effect:OnCreated(params)
    if not IsServer() then return end
    self.radius = 180
    self.duration = 5
    self.interval = 0.5
    self.duration_debuff= 2
    self.dir = Vector(params.x, params.y, 0)
    self.start_pos = self:GetParent():GetAbsOrigin() - self.dir*self.radius/2
    self.end_pos = self:GetParent():GetAbsOrigin() + self.dir*self.radius/2
    self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_mars/mars_spear_burning_trail.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent())
    ParticleManager:SetParticleControl(self.pfx, 0, self.start_pos)
    ParticleManager:SetParticleControl(self.pfx, 1, self.end_pos)
    ParticleManager:SetParticleControl(self.pfx, 2, Vector(self.duration, 0, 0))
    ParticleManager:SetParticleControl(self.pfx, 3, Vector(self.radius, 0, 0))
    self:AddParticle( self.pfx, false, false, -1, false, false ) 
    self:StartIntervalThink(self.interval)
end

modifier_meepo_pudge_thinker = class({})
function modifier_meepo_pudge_thinker:IsHidden() return true end
function modifier_meepo_pudge_thinker:IsPurgable() return false end
function modifier_meepo_pudge_thinker:RemoveOnDeath() return false end
function modifier_meepo_pudge_thinker:CheckState()
    return 
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
    }
end

function modifier_meepo_pudge_thinker:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_DISABLE_TURNING,
    }
end

function modifier_meepo_pudge_thinker:GetModifierDisableTurning()
    return 1
end


meepo_treant = meepo_treant or class({})

function meepo_treant:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_meepo_r")
    if mod and not mod:IsNull() then 
        mod:RemoveNewAbility()
    end
end

meepo_techies = meepo_techies or class({})

function meepo_techies:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_meepo_r")
    if mod and not mod:IsNull() then 
        mod:RemoveNewAbility()
    end
end

--meepo_alchemist = meepo_alchemist or class({})
--
--function meepo_alchemist:OnSpellStart()
--    if not IsServer() then return end
--    local caster = self:GetCaster()
--    local mod = caster:FindModifierByName("modifier_meepo_r")
--    if mod and not mod:IsNull() then 
--        mod:RemoveNewAbility()
--    end
--end

function RotateVector2D(vector, theta)
    local xp = vector.x*math.cos(theta)-vector.y*math.sin(theta)
    local yp = vector.x*math.sin(theta)+vector.y*math.cos(theta)
    return Vector(xp,yp,vector.z):Normalized()
end

function ToRadians(degrees)
    return degrees * math.pi / 180
end

function CalculateDirection(ent1, ent2)
    local pos1 = ent1
    local pos2 = ent2
    if ent1.GetAbsOrigin then pos1 = ent1:GetAbsOrigin() end
    if ent2.GetAbsOrigin then pos2 = ent2:GetAbsOrigin() end
    local direction = (pos1 - pos2)
    direction.z = 0
    return direction:Normalized()
end

function EaseInCubic(from, to, t)
    to = to - from
    return to * t * t * t + from
end

function EaseOutCubic(from, to, t)
    t = t - 1
    to = to - from
    return to * (t * t * t + 1) + from
end