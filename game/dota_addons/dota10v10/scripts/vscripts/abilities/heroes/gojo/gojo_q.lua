LinkLuaModifier("modifier_goju_red_orb_stun","abilities/heroes/gojo/gojo_q.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_goju_red_indicator","abilities/heroes/gojo/gojo_q.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_goju_vision","abilities/heroes/gojo/gojo_q.lua", LUA_MODIFIER_MOTION_NONE)

goju_red_orb = goju_red_orb or class({})

function goju_red_orb:Precache(context)
    particle_list = {
        "particles/gojo/blue/blue_purple_combined_main.vpcf",
        "particles/gojo/blue/blue_purple_combined_exp.vpcf",
        "particles/gojo/red/red_combined.vpcf",
        "particles/gojo/red/red_combined_channeled.vpcf",
        "particles/gojo/hollow_purple/hollow_purple_main.vpcf",
        "particles/gojo/red/red_orb_projectile_test_linear.vpcf",
        "particles/gojo/blue/blue_projectile_test.vpcf",
        "particles/gojo/indicator_main.vpcf",
        "particles/gojo/blue/blue_projectile_redirect_main.vpcf",
        "particles/items_fx/blink_dagger_start.vpcf",
        "particles/items_fx/blink_dagger_end.vpcf",
        "particles/units/heroes/hero_marci/marci_unleash_attack.vpcf",
        "particles/gojo/gojo_aura.vpcf",
        "particles/gojo/infinite_void/gojo_infinite_void_refract.vpcf",
        "particles/gojo/red/red_projectile_main.vpcf",
        "particles/gojo/domain_expansion_partial/test.test.vpcf",
        "particles/gojo/dimension/six_eyes_buff_hands.vpcf",
        "particles/gojo/domain_expansion_cast.vpcf",
        "particles/econ/events/newbloom_2015/shivas_guard_impact_nian2015.vpcf",
        "particles/gojo/domain_expansion_main.vpcf",
        "particles/test/custom/range_finder_cone_no_panorama/range_finder_cone_hollow_purple.vpcf",
        "particles/gojo/hollow_purple_combine_balls_main.vpcf",
        "particles/gojo/hollow_purple_nuke_combine_main.vpcf",
        "particles/gojo/kick/kick1_arc.vpcf",
        "particles/gojo/kick/gogeta_punch_impact.vpcf",
        "particles/gojo/kick/gojo_shockwave.vpcf",
        "particles/gojo/kick/gojo_shockwave2.vpcf",
        "particles/gojo/kick/gojo_land_punch_stomp2.vpcf",
        "particles/gojo/kick/gojo_land_punch_stomp.vpcf",
        "particles/gojo/dimension/six_eyes_buff.vpcf",
    }
    for _, particle in ipairs(particle_list) do 
        PrecacheResource("particle", particle, context)
    end
end

function goju_red_orb:GetChannelTime()
    if not self.bAlt_Cast then
        return 0
    end
    return self.BaseClass.GetChannelTime(self)
end

function goju_red_orb:OnSpellStart()
    if not IsServer() then return end                   
    local hCaster = self:GetCaster()
    self.bAlt_Cast = false
    if self:GetAltCastState() then
        self.bAlt_Cast = true
        self.Effect = Goju_Create_Explosion_Channeled(self, hCaster, true)
        EmitSoundOn("Gojo.red_channeled", hCaster)
        hCaster:StartGesture(ACT_DOTA_CAST_ABILITY_1)
        hCaster:AddNewModifier(hCaster, self, "modifier_goju_red_indicator", {duration = self:GetChannelTime()})
        return
    end
    local vCursorLoc = self:GetCursorPosition()
    local f__Radius = self:GetSpecialValueFor("orb_radius")
    local i__Speed = self:GetSpecialValueFor("orb_speed")
    local f__Distance = self:GetSpecialValueFor("distance")
    
    self.iTARGET_TEAM = self:GetAbilityTargetTeam()
    self.iTARGET_TYPE = self:GetAbilityTargetType()
    self.iTARGET_FLAGS = self:GetAbilityTargetFlags()
    
    self.f__ProjDmg = self:GetSpecialValueFor("orb_damage")
    self.f__ProjTickDmg = self.f__ProjDmg / ( (f__Distance / i__Speed) / FrameTime() )
    self.vForward = GetDirection(vCursorLoc, hCaster) or hCaster:GetForwardVector()
    
    self.iTicksTest = 0
    
    local hExplosion = {   
        Ability = self,
        EffectName = "particles/gojo/red/red_orb_projectile_test_linear.vpcf",
        vSpawnOrigin = hCaster:GetOrigin() + self.vForward * 25,
        fDistance = f__Distance,
        fStartRadius = f__Radius,
        fEndRadius = f__Radius,
        Source = hCaster,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        iUnitTargetTeam = self.iTARGET_TEAM,
        iUnitTargetFlags = self.iTARGET_FLAGS,
        iUnitTargetType = self.iTARGET_TYPE,
        --fExpireTime = GameRules:GetGameTime() + 30,
        --bDeleteOnHit = false,
        vVelocity = self.vForward * i__Speed,
        bProvidesVision = true,
        iVisionRadius = f__Radius,
        iVisionTeamNumber = hCaster:GetTeamNumber(),
        --ExtraData = { fProjDmg = f__ProjDmg }
    }
    EmitSoundOn("Gojo.redball" .. RandomInt(1, 2), hCaster)
    ProjectileManager:CreateLinearProjectile(hExplosion)
end

function goju_red_orb:OnChannelFinish(bInterrupted)
    if not IsServer() then return end
    if self.bAlt_Cast then
        ParticleManager:DestroyParticle( self.Effect, false )
        ParticleManager:ReleaseParticleIndex( self.Effect )
        StopSoundOn("Gojo.red_channeled", self:GetCaster())
        self:GetCaster():RemoveGesture(ACT_DOTA_CAST_ABILITY_1)
        self:GetCaster():RemoveModifierByName("modifier_goju_red_indicator")
        
        local fChannelStartTime = ( GameRules:GetGameTime() - self:GetChannelStartTime() ) / self:GetChannelTime()
        self:CreateRed(fChannelStartTime)
    end
end

function goju_red_orb:OnProjectileThinkHandle(iProjectile)
    if self.bAlt_Cast then return end
    if not self:IsNull() and ProjectileManager:IsValidProjectile(iProjectile) then
        local hCaster = self:GetCaster()
        local vLocation = ProjectileManager:GetLinearProjectileLocation(iProjectile)
        local vGround = GetGroundPosition(vLocation, hCaster)
        local fRadius = ProjectileManager:GetLinearProjectileRadius(iProjectile)
        local Blue = hCaster:FindAbilityByName("goju_blue_orb")
        GridNav:DestroyTreesAroundPoint(vLocation, fRadius, false)
        local units = Entities:FindAllByClassnameWithin( "npc_dota_thinker", vGround, Blue:GetSpecialValueFor("radius") )
        for _, unit in pairs(units) do
            if unit:GetUnitName() == "npc_dota_thinker" and unit:HasModifier("modifier_gojo_projectile_thinker") then
                    local hModifier = unit:FindModifierByName("modifier_gojo_projectile_thinker")
                    if hModifier then
                        hModifier.iBlueCurrentState = STATE_IS_EXPLODING
                        hModifier.bIsExploding = true
                        --hModifier:DoATickOfDamage(self.f__ProjDmg)
                        return ProjectileManager:DestroyLinearProjectile(iProjectile)
                    end
                break
            end
        end
        local hEnemies = FindUnitsInRadius( 
           hCaster:GetTeamNumber(),  -- int, your team number
           vLocation,  -- point, center point
           nil,  -- handle, cacheUnit. (not known)
           fRadius,  -- float, radius. or use FIND_UNITS_EVERYWHERE
           self.iTARGET_TEAM,  -- int, team filter
           self.iTARGET_TYPE,  -- int, type filter
           self.iTARGET_FLAGS,  -- int, flag filter
           FIND_ANY_ORDER,  -- int, order filter
           false  -- bool, can grow cache
        )
        local hDamageTable = {victim = nil, attacker = hCaster, damage = self.f__ProjTickDmg, damage_type = self:GetAbilityDamageType(), ability = self}     
        for _, hTarget in pairs(hEnemies) do
            if not hTarget:IsNull() and not hTarget:HasModifier("modifier_gojo_projectile_thinker_aura") then
                hTarget:AddNewModifier(hTarget, self, "modifier_stunned", { duration = 0.03 })
                if GridNav:IsTraversable(vGround) then
                    hTarget:SetOrigin(vGround)
                else
                    FindClearSpaceForUnit(hTarget, vGround, true)
                end
                hDamageTable.victim = hTarget
                self.iTicksTest = self.iTicksTest + 1
                ApplyDamage(hDamageTable)
            end
        end
    end
end

function goju_red_orb:OnProjectileThink(vLocation)
    if self.bAlt_Cast then
        GridNav:DestroyTreesAroundPoint(vLocation, 500, false)
    end
end

function goju_red_orb:OnProjectileHit_ExtraData(hTarget, vLocation, hTable)
    if self.bAlt_Cast then
        if hTarget and not self:IsNull() then
            local hCaster = self:GetCaster()
            local fRealDmg = self:GetSpecialValueFor("explosion_damage")
            local iLevelMul = self:GetSpecialValueFor("explosion_level_mult")

            local hDamageTable = {  
                victim = hTarget,
                attacker = hCaster,
                damage = GetLerped(fRealDmg, fRealDmg + (hCaster:GetLevel() * iLevelMul), hTable.fChannelStartTime),
                damage_type = self:GetAbilityDamageType(),
                ability = self,
                damage_flags = 0
            }

            local hKnockBackTable = {
                should_stun = 1,
                knockback_duration = GetLerped(0.2, 1.4, hTable.fChannelStartTime),
                duration = GetLerped(0.2, 1.4, hTable.fChannelStartTime),
                knockback_distance = GetLerped(200, 800, hTable.fChannelStartTime),
                knockback_height = GetLerped(200, 800, hTable.fChannelStartTime),
                center_x = vLocation.x,
                center_y = vLocation.y,
                center_z = vLocation.z
            }        

            hTarget:RemoveModifierByName("modifier_knockback")
            hTarget:AddNewModifier(hCaster, self, "modifier_knockback", hKnockBackTable)
            ApplyDamage(hDamageTable)
        end
    end
end

function goju_red_orb:CreateRed(fChannelStartTime, bUpgraded)
    local hCaster = self:GetCaster()
    local f__Distance = self:GetSpecialValueFor("distance")
    local min_Radius = self:GetSpecialValueFor("explosion_min_radius")
    local max_Radius = self:GetSpecialValueFor("explosion_max_radius")
    local i__Speed = self:GetSpecialValueFor("explosion_speed")
    local vForward = hCaster:GetForwardVector()
    vForward.z = 0
    fChannelStartTime = fChannelStartTime or 1.0
        
    local hExplosion =  {   
        Ability = self,
        EffectName = "particles/gojo/red/red_projectile_main2.vpcf", --"particles/heroes/anime_hero_gojo/red/red_projectile_main.vpcf",
        vSpawnOrigin = hCaster:GetAbsOrigin(),
        fDistance = GetLerped(400, f__Distance, fChannelStartTime),
        fStartRadius = min_Radius,
        fEndRadius = max_Radius,
        Source = hCaster,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        iUnitTargetTeam = self:GetAbilityTargetTeam(),
        iUnitTargetFlags = self:GetAbilityTargetFlags(),
        iUnitTargetType = self:GetAbilityTargetType(),
        --fExpireTime         = GameRules:GetGameTime() + 30,
        --bDeleteOnHit        = false,
        vVelocity = vForward * i__Speed,
        bProvidesVision = true,
        iVisionRadius = max_Radius,
        iVisionTeamNumber = hCaster:GetTeamNumber(),
        ExtraData = {fChannelStartTime = fChannelStartTime}
    }
    local iProjectile = ProjectileManager:CreateLinearProjectile(hExplosion)

    EmitSoundOn("Gojo.red_launched", hCaster)
    return iProjectile 
end

modifier_goju_red_orb_stun = modifier_goju_red_orb_stun or class ({})
function modifier_goju_red_orb_stun:IsHidden() return false end
function modifier_goju_red_orb_stun:IsPurgeable() return false end
function modifier_goju_red_orb_stun:RemoveOnDeath() return true end
function modifier_goju_red_orb_stun:CheckState()
    local state = { 
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_MUTED] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
    }
    return state
end

modifier_goju_vision = modifier_goju_vision or class({})
function modifier_goju_vision:IsHidden() return false end
function modifier_goju_vision:IsDebuff() return false end
function modifier_goju_vision:IsStunDebuff() return false end
function modifier_goju_vision:IsPurgable() return false end
function modifier_goju_vision:CheckState() return {[MODIFIER_STATE_PROVIDES_VISION] = true,} end

modifier_goju_red_indicator = modifier_goju_red_indicator or class({})
function modifier_goju_red_indicator:IsHidden() return false end
function modifier_goju_red_indicator:IsPurgable() return false end
function modifier_goju_red_indicator:IsDebuff() return false end

-- Function for Gojo's Channeled Red Explosion effects
function Goju_Create_Explosion_Channeled(hSelf, hParent, bIsNotModifier)
    local iRed_Combined =  ParticleManager:CreateParticle("particles/gojo/red/red_combined_channeled.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, hParent)
    ParticleManager:SetParticleControl(iRed_Combined, 0, hParent:GetAbsOrigin()) -- Red Spiral positions
    ParticleManager:SetParticleControlEnt(iRed_Combined, 21, hParent, PATTACH_POINT_FOLLOW, "attach_attack2", Vector(0,0,0), true)
    if bIsNotModifier then else hSelf:AddParticle(iRed_Combined, false, false, -1, false, false) end                                                             
    return iRed_Combined
end

-- Function for adding Gojo's Red Explosion effects, using all vector control points for maximum efficiency
function Goju_Create_Explosion(hSelf, hParent, bIsNotModifier)
    local iRed_Combined =  ParticleManager:CreateParticle("particles/heroes/anime_hero_gojo/red/red_combined.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, hParent)
    ParticleManager:SetParticleControl(iRed_Combined, 0, hParent:GetAbsOrigin()) -- Red Spiral positions
    ----------IDEAL VALUES--------------------------------------(5.4, 5.6, 10.8)
    ParticleManager:SetParticleControl(iRed_Combined, 22, Vector(6.6, 8.0, 10.8)) -- Start Times: X.Red Big Ball, Y.Ground Smoke + White Trails, Z.White Flash
    ParticleManager:SetParticleControlEnt(iRed_Combined, 21, hParent, PATTACH_POINT_FOLLOW, "attach_attack2", Vector(0,0,0), true)
    if bIsNotModifier then else hSelf:AddParticle(iRed_Combined, false, false, -1, false, false) end                                                               
    return iRed_Combined
end