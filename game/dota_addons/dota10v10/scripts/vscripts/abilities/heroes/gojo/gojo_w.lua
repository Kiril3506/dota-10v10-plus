
LinkLuaModifier("modifier_gojo_projectile_thinker", "abilities/heroes/gojo/gojo_w.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_gojo_projectile_thinker_aura", "abilities/heroes/gojo/gojo_w.lua", LUA_MODIFIER_MOTION_HORIZONTAL)

goju_blue_orb = goju_blue_orb or class({})

function goju_blue_orb:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function goju_blue_orb:OnSpellStart()
    if not IsServer() then return end
    local hCaster = self:GetCaster()
    local hProjectile = self:CreateBlueOrb()
    local hModifier = hProjectile:FindModifierByName( "modifier_gojo_projectile_thinker" )
    if not hProjectile:IsNull() and not hModifier:IsNull() then
        local hSubAbility = hCaster:AddAbility( "goju_blue_orb_redirect" )
        if not hSubAbility:IsNull() then
            hSubAbility:SetLevel( 1 )
            hCaster:SwapAbilities( self:GetAbilityName(), "goju_blue_orb_redirect", false, true)
            self.hModifier = hModifier
            self.hSubAbility = hSubAbility
            hSubAbility.hModifier = hModifier
            hSubAbility.hMainAbility = self
            hModifier.hSubAbility = hSubAbility
        end
    end
end

function goju_blue_orb:CreateBlueOrb()
    local hCaster = self:GetCaster()
    local f__Radius = self:GetSpecialValueFor("radius")
    local i__Speed = self:GetSpecialValueFor("movespeed")
    local f__Distance = self:GetSpecialValueFor("distance")
    self.vForward = hCaster:GetForwardVector()
    local hExplosion = {   
        duration = self:GetSpecialValueFor("duration"),
        --Target = nil,
        iMoveSpeed = i__Speed,
        --flExpireTime = 0,
        fDistance = f__Distance,
        EffectName = "particles/gojo/blue/blue_projectile_test.vpcf",
        Ability = self:GetAbilityIndex(),
        Source = hCaster:entindex(),
        bProvidesVis = nil,
        iVisionRad = 0,
        iVisionTeam = 0,
        fLaunchDelay = 0,
        bHitMultiple = true,
        fProjDamage = 0,
        bDestroy = false,
        bIsBlueOrb = true,
        fRadius = f__Radius,
        bIsRedOrb = false
    }
                        
    local hProjectile = Goju_Create_Projectile(self, hCaster, hExplosion)
    EmitSoundOn("Gojo.bluenormal", hCaster)
    EmitSoundOn("Gojo.Loop.blue_fly", hProjectile)
    
    return hProjectile
end

function goju_blue_orb:OnUnStolen()
    if self.hModifier and not self.hModifier:IsNull() then
        self:GetCaster():SwapAbilities( self:GetAbilityName(), self.hSubAbility:GetAbilityName(), true, false)   
    end
end

goju_blue_orb_redirect = goju_blue_orb_redirect or class({})

function goju_blue_orb_redirect:OnSpellStart()
    if not self.hModifier:IsNull() then
        local hCaster = self:GetCaster()
        local hTarget = self:GetCursorPosition()
        local hParent = self.hModifier.parent
        local vDirection = GetDirection(hTarget, hParent)
        local nTeamNumber = hParent:GetTeamNumber()
        
        hParent:SetForwardVector(vDirection)
        local vLocation = math.min(GetDistance(hTarget, hParent), self.hMainAbility:GetSpecialValueFor("distance")) * vDirection + hParent:GetOrigin()
        self.hModifier.iBlueCurrentState = STATE_IS_MOVING
        self.hModifier.Target = vLocation
        self.hModifier.bIsRedirected = true
        
        local nArrowIndicatorFX = ParticleManager:CreateParticleForTeam("particles/gojo/indicator_main.vpcf", PATTACH_WORLDORIGIN, nil, nTeamNumber)
        ParticleManager:SetParticleControl(nArrowIndicatorFX, 0, vLocation)
        ParticleManager:ReleaseParticleIndex(nArrowIndicatorFX)
                                  
        if hCaster:HasModifier("modifier_item_six_eyes_active") then
            local nWindImpactFX = ParticleManager:CreateParticle("particles/gojo/blue/blue_projectile_redirect_main.vpcf", PATTACH_WORLDORIGIN, nil)
            ParticleManager:SetParticleControl(nWindImpactFX, 0, hParent:GetOrigin())
            ParticleManager:SetParticleControl(nWindImpactFX, 1, vLocation)
            ParticleManager:ReleaseParticleIndex(nWindImpactFX)
                                  
            hCaster:EmitSound("Gojo.thatso")
            hCaster:EmitSound("Gojo.blue_redirect")
            
            local nCounter = 1
            Timers:CreateTimer(0, function()
                local hEnemies = FindUnitsInLine( 
                    hCaster:GetTeamNumber(), --team 
                    hParent:GetOrigin(), --startPos, 
                    vLocation, --endPos
                    nil, --cacheUnit 
                    200, --width 
                    DOTA_UNIT_TARGET_TEAM_ENEMY, --teamFilter: DOTA_UNIT_TARGET_TEAM 
                    DOTA_UNIT_TARGET_ALL, --typeFilter: DOTA_UNIT_TARGET_TYPE
                    0 --flagFilter: DOTA_UNIT_TARGET_FLAGS 
                ) 
                                                  
                for _, hEnemy in pairs(hEnemies) do
                    if not hEnemy:IsNull() and hEnemy ~= hCaster then
                        local hDamageTable = {  
                            victim = hEnemy,
                            attacker = hCaster,
                            damage = 100,
                            damage_type = DAMAGE_TYPE_MAGICAL,
                            ability = self,
                            damage_flags = 0
                        }
                        ApplyDamage(hDamageTable)
                        hEnemy:AddNewModifier(hCaster, self, "modifier_stunned", {duration = 0.5})
                    end                        
                end
                nCounter = nCounter + 1
                return nCounter == 2 and 0.5 or nil
            end)
        end
    end
    
    Goju_Swap_Blue(self:GetCaster(), self.hMainAbility, self)
end

modifier_gojo_projectile_thinker = modifier_gojo_projectile_thinker or class({})

local STATE_IS_IDLING = 1
local STATE_IS_MOVING = 2
local STATE_IS_ROTATING = 3
local STATE_IS_EXPLODING = 4
local __hGojoProjectiles = {}

function modifier_gojo_projectile_thinker:CheckState()
    local func = {
      [MODIFIER_STATE_INVULNERABLE] = true,
      [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
    return func
end

function modifier_gojo_projectile_thinker:OnCreated(hTable)
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.caster = self:GetCaster()
    self.fGameTime = GameRules:GetGameTime()
    self.Target = nil
    self.iMoveSpeed = hTable.iMoveSpeed
    self.fDistance = hTable.fDistance
    self.EffectName = hTable.EffectName
    self.Ability = self.caster:GetAbilityByIndex(hTable.Ability)
    self.Source = EntIndexToHScript(hTable.Source)
    self.bProvidesVis = hTable.bProvidesVis -- Should the projectile provide vision ?
    self.iVisionRad = hTable.iVisionRad
    self.iVisionTeam = hTable.iVisionTeam -- For team?
    self.fLaunchDelay = hTable.fLaunchDelay
    self.bHitMultiple = hTable.bHitMultiple > 0 -- Should the projectile hit the target multiple times or just once ?
    self.tAlreadyHit = self.tAlreadyHit or {}
    self.fProjDamage = hTable.fProjDamage
    self.bDestroy = hTable.bDestroy > 0 -- Destroy when reached desired location ?
    self.fRadius = hTable.fRadius
    self.fFrameTime = FrameTime()
    
    self.iParticle = ParticleManager:CreateParticle(self.EffectName, PATTACH_ABSORIGIN_FOLLOW, self.parent)
    ParticleManager:SetParticleShouldCheckFoW(self.iParticle, false)
    self:AddParticle(self.iParticle, false, false, -1, false, false)
    
    self.bIsBlueOrb = hTable.bIsBlueOrb > 0
    self.iBlueOrbTargetsCopy = self.iBlueOrbTargetsCopy or 0
    self.iBlueOrbTargets = self.iBlueOrbTargets or 0
    self.iBlueCurrentState = 0
    self.angle = self.angle or 0
    self.bBlueRotateOnce = false
    self.bIsExploding = false
    self.fExplosionTimer = self.fExplosionTimer or 0
    self.hSubAbility = self.hSubAbility or nil
    self.bIsRedirected = false
    
    self.bIsRedOrb = hTable.bIsRedOrb > 0
    
    if self.bIsBlueOrb and self.parent and not self.parent:IsRealHero() then
        __hGojoProjectiles[self.parent:entindex()] = self.parent
        print("[BLUE] registered:", self.parent:entindex())
    end
    
    if self.bIsBlueOrb and self.bIsRedOrb then self:Destroy() print("Dev is noob") return end
    
    self.parent:SetHullRadius(self.fRadius)
    self.parent:SetDayTimeVisionRange(700)
    self.parent:SetNightTimeVisionRange(700)
    
    self.hKnockBackTable = {
        should_stun = 1,
        knockback_duration = 1,
        duration = 1,
        knockback_distance = 200,
        knockback_height = 200,
        center_x = nil,
        center_y = nil,
        center_z = nil
    }
    
    self:StartIntervalThink(0.01) -- Frame Time is too slow and makes the movement laggy
end
function modifier_gojo_projectile_thinker:OnIntervalThink()
    if not IsServer() then return end
    if self.fLaunchDelay > 0 and GameRules:GetGameTime() < self.fGameTime + self.fLaunchDelay then
        local vSpawnL = GetGroundPosWithOffset(self.caster, 300, 120)
        self.parent:SetOrigin(vSpawnL)
    else
        if self:BlueIsExploding() then
            if self.fExplosionTimer <= 0 then
                local iExplosionReduce = 1
                self.fExplosionTimer = self.iBlueOrbTargetsCopy >= self.Ability:GetSpecialValueFor("targets_for_mult") and 1.9 or 0.4
                self.fExplosionTimer2 = GameRules:GetGameTime() + self.fExplosionTimer
                self:ExplosionEffects()
                self:SetDuration(self:GetRemainingTime()+1.9, true)
                return
            else
                if GameRules:GetGameTime() < self.fExplosionTimer2 then
                    return
                end
            end
        end
        
        local tMoveValues = self:MoveAndCalculateStats()
        if tMoveValues == nil then return end
        --self.hBlueOrbTargets = {}
        self.iBlueOrbTargetsCopy = self.iBlueOrbTargets
        self.iBlueOrbTargets = 0
        if GridNavPathIsTraversable(self, tMoveValues.vCurPos, 100) == false and not self:BlueIsExploding() then
            self:Destroy()
            return
        end
        
        AddFOWViewer(self.caster:GetTeamNumber(), tMoveValues.vCurPos, 700, 0.01, true)
        GridNav:DestroyTreesAroundPoint(tMoveValues.vCurPos, tMoveValues.fRadiusCopy, false)

        local enemies = FindUnitsInRadius( 
           self.caster:GetTeamNumber(),  -- int, your team number
           self.parent:GetOrigin(),  -- point, center point
           nil,  -- handle, cacheUnit. (not known)
           tMoveValues.fRadiusCopy,  -- float, radius. or use FIND_UNITS_EVERYWHERE
           self.Ability:GetAbilityTargetTeam(),  -- int, team filter
           self.Ability:GetAbilityTargetType(),  -- int, type filter
           self.Ability:GetAbilityTargetFlags(),  -- int, flag filter
           FIND_ANY_ORDER,  -- int, order filter
           false  -- bool, can grow cache
        )
        
        for _, hTarget in pairs(enemies) do
            if hTarget and not self.tAlreadyHit[tostring(hTarget:entindex())] then
                local damage = {
                    victim = hTarget,
                    attacker = self.Source,
                    damage = tMoveValues.fDamageCopy,
                    damage_type = self.Ability:GetAbilityDamageType(),
                    ability = self.Ability
                }

                if self:BlueIsExploding() or (not self.bIsBlueOrb and not self.bIsRedOrb) then
                    self.hKnockBackTable.center_x = tMoveValues.vCurPos.x
                    self.hKnockBackTable.center_y = tMoveValues.vCurPos.y
                    self.hKnockBackTable.center_z = tMoveValues.vCurPos.z                    
                    hTarget:AddNewModifier(self.parent, self.Ability, "modifier_knockback", self.hKnockBackTable)                        
                end 
                
                if damage.damage > 0 then
                    ApplyDamage(damage)
                end
                
                if not self.bHitMultiple and not self.tAlreadyHit[tostring(hTarget:entindex())] then
                    self.tAlreadyHit[tostring(hTarget:entindex())] = true
                end

                if self.bIsBlueOrb then
                    self.iBlueOrbTargets = self.iBlueOrbTargets + 1
                end  
            end
        end

        if self:BlueIsExploding() then
            self:ExplosionEffects(2)       
            return self:Destroy()
        end

        self:OnBlueOrbLogic(tMoveValues.vCurPos, tMoveValues.vNextPos)
                    
    end
end

function modifier_gojo_projectile_thinker:OnBlueOrbLogic(vCurPos, vNextPos)
    if self.bIsBlueOrb and self.iBlueCurrentState ~= STATE_IS_EXPLODING or not self.bIsExploding then
        
        if not self.bBlueRotateOnce and self.iBlueOrbTargets > 0 then
            self.iBlueCurrentState = STATE_IS_ROTATING
            self.bBlueRotateOnce = true
        elseif self.bBlueRotateOnce and self.iBlueCurrentState == STATE_IS_MOVING and self.iBlueOrbTargets > self.iBlueOrbTargetsCopy then
            self.iBlueCurrentState = STATE_IS_ROTATING
        end

        if self.iBlueCurrentState == STATE_IS_IDLING then
            self.Target = vCurPos
            if not self.fIdleExpireTimer then
                self.fIdleExpireTimer = self.iBlueOrbTargets <= 0 and GameRules:GetGameTime() + 3.0 or GameRules:GetGameTime() + 1.0
            end
            if self.fIdleExpireTimer then
                if GameRules:GetGameTime() > self.fIdleExpireTimer then self:Destroy() return end
            end
        else
            self.fIdleExpireTimer = nil
        end
            
        if self.iBlueCurrentState == STATE_IS_MOVING then
            if self.angle > 0 then self.angle = 0 end
            if vNextPos == vCurPos then self.iBlueCurrentState = STATE_IS_IDLING end
        end

        if self.iBlueCurrentState == STATE_IS_ROTATING then
            local vCenter = self.parent:GetOrigin()  -- Center of rotation
            local iRadius = 400 -- Radius of rotation
            local fCircum = (2 * math.pi * iRadius) -- Circumference of the Circle
            local fSpeed = 360 * self.iMoveSpeed / fCircum --45  -- Speed of angular incrementation
            local iDeltaAngle = 1  -- Delta Angle for smoother rotation

            self.angle = self.angle + iDeltaAngle * fSpeed * 0.01

            if self.angle >= 360 then
                self.iBlueCurrentState = STATE_IS_IDLING
                self.angle = 0
                print("Blue Orb Full Revolution")
            end
                    
            local vRadians = math.rad(self.angle)
            local VecX = vCenter.x + iRadius * math.cos(vRadians)
            local VecY = vCenter.y + iRadius * math.sin(vRadians)

            self.Target = Vector(VecX, VecY, vCenter.z) --Rotated Position
        end
    else
        self.Target = vCurPos
        self.bIsExploding = true
    end        
end

function modifier_gojo_projectile_thinker:MoveAndCalculateStats()
    if not self.Target then
        local vForward = self.Ability.vForward or self.caster:GetForwardVector()
        self.Target = self.caster:GetOrigin() + vForward * self.fDistance 
    end
            
    local vCurPos = GetGroundPosWithOffset(self.parent, 0, 120)
    local vDirection = GetDirection(self.Target, vCurPos)
    local fDistance = GetDistance(self.Target, vCurPos)
    local fUnitsPerDt = self.iMoveSpeed * 0.01
    local vNextPos = vCurPos + vDirection * fUnitsPerDt
    vNextPos = fDistance <= 100 and vCurPos or vNextPos
                  
    if vNextPos == vCurPos and self.bDestroy then 
        self:StartIntervalThink(-1) 
        self:Destroy() 
        return nil
    elseif vNextPos == vCurPos and not self.bDestroy then
        if self.iBlueCurrentState == 0 then
            self.iBlueCurrentState = STATE_IS_IDLING
        end
    end
                            
    self.parent:SetOrigin(vNextPos)
                   
    local fRadiusCopy = self:BlueIsExploding() and self.fRadius + 500 or self.fRadius                 
    local fDamageCopy = self:BlueIsExploding() and self.Ability:GetSpecialValueFor("explosion_damage") or self.fProjDamage                
    fDamageCopy = self.fExplosionTimer >= 1.5 and fDamageCopy * self.Ability:GetSpecialValueFor("explosion_mult") or fDamageCopy            
    local tValues = { vCurPos = vCurPos, vNextPos = vNextPos, fRadiusCopy = fRadiusCopy, fDamageCopy = fDamageCopy,}          
    
    return tValues
end

function modifier_gojo_projectile_thinker:BlueIsExploding()
    return self.iBlueCurrentState == STATE_IS_EXPLODING or self.bIsExploding
end

function modifier_gojo_projectile_thinker:ExplosionEffects(iNum)
    iNum = iNum or 1
    if iNum == 1 then
        if self.fExplosionTimer >= 1.5 then 
            self.iExplosionParticle = ParticleManager:CreateParticle("particles/gojo/blue/blue_purple_combined_main.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
            self:AddParticle(self.iExplosionParticle, false, false, -1, false, false)
            EmitSoundOn("Gojo.purple_full", self.parent) 
        end
    else
        local iExplosion = ParticleManager:CreateParticle("particles/gojo/blue/blue_purple_combined_exp.vpcf", PATTACH_WORLDORIGIN, self.caster)
        ParticleManager:SetParticleControl(iExplosion, 0, self.parent:GetOrigin())
        ParticleManager:SetParticleControl(iExplosion, 3, self.parent:GetOrigin())        
        self:AddParticle(iExplosion, false, false, -1, false, false)
                
        if self.fExplosionTimer < 1.5 then
            EmitSoundOn("Gojo.purple_snap", self.parent)
        end  
    end
    ParticleManager:SetParticleControl(self.iParticle, 8, Vector(1, 0, 0))
end

function modifier_gojo_projectile_thinker:DoATickOfDamage(fDamage)
    fDamage = fDamage or 1
    
    local enemies = FindUnitsInRadius( 
        self.caster:GetTeamNumber(),  -- int, your team number
       self.parent:GetOrigin(),  -- point, center point
       nil,  -- handle, cacheUnit. (not known)
       self.fRadius,  -- float, radius. or use FIND_UNITS_EVERYWHERE
       self.Ability:GetAbilityTargetTeam(),  -- int, team filter
       self.Ability:GetAbilityTargetType(),  -- int, type filter
       self.Ability:GetAbilityTargetFlags(),  -- int, flag filter
       FIND_ANY_ORDER,  -- int, order filter
       false  -- bool, can grow cache
    )
    
    for _, hTarget in pairs(enemies) do
        if hTarget then
            local damage = {
                victim = hTarget,
                attacker = self.Source,
                damage = fDamage,
                damage_type = self.Ability:GetAbilityDamageType(),
                ability = self.Ability
            }
            
            if damage.damage > 0 then
                ApplyDamage(damage)
            end
        end
    end
end

function modifier_gojo_projectile_thinker:OnDestroy()
    if not IsServer() then return end
    if self.bIsBlueOrb and not self:BlueIsExploding() then
        EmitSoundOn("Gojo.blue_expire", self.parent)
    end
    if not self.parent:IsNull() and not self.parent:IsRealHero() then
        self:StartIntervalThink(-1)
        __hGojoProjectiles[tostring(self.parent:entindex())] = nil
        StopSoundOn("Gojo.Looping.blue_fly", self.parent)
        UTIL_Remove(self.parent)
    end
    if not self.bIsRedirected and not self.hSubAbility:IsNull() then
        Goju_Swap_Blue(self.caster, self.Ability, self.hSubAbility)
    end
end

function modifier_gojo_projectile_thinker:IsAura() return true end
function modifier_gojo_projectile_thinker:GetModifierAura() return "modifier_gojo_projectile_thinker_aura" end
function modifier_gojo_projectile_thinker:GetAuraRadius() return self.fRadius + 10 end
function modifier_gojo_projectile_thinker:GetAuraDuration() return 0.03 end
function modifier_gojo_projectile_thinker:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_gojo_projectile_thinker:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_gojo_projectile_thinker:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_NONE end

modifier_gojo_projectile_thinker_aura = modifier_gojo_projectile_thinker_aura or class ({})
function modifier_gojo_projectile_thinker_aura:GetPriority() return MODIFIER_PRIORITY_HIGH end
function modifier_gojo_projectile_thinker_aura:CheckState()
    local func = {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_PROVIDES_VISION] = true,
    }
    return func
end

function modifier_gojo_projectile_thinker_aura:OnCreated()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.caster = self:GetAuraOwner()
    self.ability = self:GetAbility()
    if self:ApplyHorizontalMotionController() == false then 
        self:Destroy()
    end
    if self.ability:GetAbilityName() == "goju_blue_orb" then
        self.fInterval = self.ability:GetSpecialValueFor("dmgps_interval")
        self.fDamage = self.ability:GetSpecialValueFor("damage_per_second")
        self.hDamageTable = {
            victim = self.parent, 
            attacker = self.caster, 
            damage = self.fDamage, 
            damage_type  = self.ability:GetAbilityDamageType(), 
            ability = self.ability, 
            damage_flags = 0
        }
        self:StartIntervalThink(self.fInterval)
    end
end

function modifier_gojo_projectile_thinker_aura:UpdateHorizontalMotion(me, dt)
    if not self.parent:IsNull() and not self.caster:IsNull() then
        self:PullRotate(me, dt) 
    else
        self:Destroy()
    end                                   
end

function modifier_gojo_projectile_thinker_aura:PullRotate(me, dt)
    if not IsServer() then return end
    local vCenterLoc = self.caster:GetAbsOrigin()
    local vDirection = GetDirection(self.parent, vCenterLoc)
    local fDistance = GetDistance(self.parent, vCenterLoc)
    
    if fDistance > 255 or fDistance < 100 then
        fDistance = 150
    end

    local fPullSpeed = (fDistance / 10) * RandomInt(15, 25) * dt
    local fRotateSpeed = RandomInt(10, 20) * dt
    local fDistanceReduce = fDistance - fPullSpeed
    local fDegree = math.atan2( vDirection.y, vDirection.x )
    vDirection = Vector( math.cos(fDegree + fRotateSpeed), math.sin(fDegree + fRotateSpeed), 0 )
    local vNextLoc = GetGroundPosition( (vCenterLoc + vDirection * fDistanceReduce ), self.parent )

    self.parent:SetOrigin( vNextLoc )
end

function modifier_gojo_projectile_thinker_aura:OnIntervalThink()
    if not self.parent:IsNull() and not self.caster:IsNull() and self.parent:IsAlive() then
        ApplyDamage(self.hDamageTable)
    end
end

function modifier_gojo_projectile_thinker_aura:OnHorizontalMotionInterrupted()
    if IsServer() then return end
    self:Destroy()
end

function Goju_Create_Projectile(hSelf, hCaster, hTable)
    if IsServer() and not hSelf:IsNull() and not hCaster:IsNull() then
        hTable = hTable or {}
        local tValues = {
            --Target = nil,
            iMoveSpeed = 25,
            --flExpireTime = nil, -- Pointless just give duration to the modifier
            fDistance = 1000,
            EffectName = "",
            Ability = hSelf:GetAbilityIndex(),
            Source = nil,
            bProvidesVis = false,
            iVisionRad = 0,
            iVisionTeam = 0,
            fLaunchDelay = 0,
            bHitMultiple = false,
            fProjDamage = 0,
            bDestroy = false,
            bIsBlueOrb = false,
            fRadius = 25,
            bIsRedOrb = false,
            iAttachment = DOTA_PROJECTILE_ATTACH_ATTACK1,
        }
        for key, value in pairs(tValues) do
            hTable[key] = hTable[key] or value
        end
        local vSpawnL  = GetGroundPosWithOffset(hCaster, 300, 120)
        local hTarget  = CreateModifierThinker(hCaster, hSelf, "modifier_gojo_projectile_thinker", hTable, vSpawnL, hCaster:GetTeamNumber(), false)      
        return hTarget
    end
end

function GetGroundPosWithOffset(hCaster, fForwardVectorOffset, fHeightOffset)
    if IsServer() and hCaster then
        local vSpawnL = hCaster:GetAbsOrigin()
        fForwardVectorOffset = fForwardVectorOffset or 0
        fHeightOffset = fHeightOffset or 0
        vSpawnL = vSpawnL + hCaster:GetForwardVector() * fForwardVectorOffset
        vSpawnL = GetGroundPosition(vSpawnL, hCaster)
        vSpawnL.z = vSpawnL.z + fHeightOffset
    
        return vSpawnL
    end
    return nil    
end

function Goju_Swap_Blue(hCaster, hMainAbility, hSubAbility)
    if IsServer() and hCaster then
        if hMainAbility and (not hMainAbility:IsNull()) and (not hSubAbility:IsNull()) then
            -- Check if main ability is hidden
            local bIsActive = hMainAbility:IsActivated()
            -- For Domain Expansion check
            hMainAbility.hModifier = nil

            hCaster:SwapAbilities(hMainAbility:GetAbilityName(), hSubAbility:GetAbilityName(), bIsActive, false)       
        end
        hCaster:RemoveAbilityByHandle( hSubAbility )
    end
end

function GridNavPathIsTraversable(self, vPos, iPointsNotTraversable)
    if not self:IsNull() and self.parent then
        local hParent         = self.parent
        local vPosition       = vPos or hParent:GetOrigin()
        iPointsNotTraversable = iPointsNotTraversable or 10
        self.iPointsTraverse  = self.iPointsTraverse or 0
        
        local vLeft  = RotateVector2D(GetDirection(vPosition, hParent), 90, true)
        local vRight = -vLeft
        
        local fOffset = 500
        local vLeftCheck  = vPosition + (vLeft * fOffset)
        local vRightCheck = vPosition + (vRight * fOffset)
        
        local nTeamNumber = hParent:GetTeamNumber()

        local function IsPositionBlocked(vCheckPos)
            return not GridNav:IsTraversable(vCheckPos) or GridNav:IsBlocked(vCheckPos)
        end

        local bBlocked = IsPositionBlocked(vPosition) and IsPositionBlocked(vLeftCheck) and IsPositionBlocked(vRightCheck)
        
        if bBlocked then
            if self.__vTraversePosition ~= nil and self.__vTraversePosition == vPosition then return true end
            self.__vTraversePosition = vPosition
            self.iPointsTraverse = self.iPointsTraverse + 1
        else
            self.iPointsTraverse = 0
        end
        
        if self.iPointsTraverse >= iPointsNotTraversable then
            self.iPointsTraverse = 0
            return false
        end

        return true
    end
end

function GetScalingAnimationRate(fAnimeIdeal, fAnimeCurrent)
    local fAnimRateIdeal   = fAnimeIdeal
    local fAnimRateCurrent = fAnimeCurrent or fAnimeIdeal
    local fPlayBackRateSet = fAnimRateIdeal / fAnimRateCurrent
    return fPlayBackRateSet
end