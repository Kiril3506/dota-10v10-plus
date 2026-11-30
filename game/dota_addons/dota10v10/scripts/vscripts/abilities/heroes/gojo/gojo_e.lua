LinkLuaModifier("modifier_goju_infinite_void","abilities/heroes/gojo/gojo_e.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_goju_infinity_motion","abilities/heroes/gojo/gojo_e.lua", LUA_MODIFIER_MOTION_BOTH)

goju_infinite_void = goju_infinite_void or class({})

function goju_infinite_void:GetAOERadius()
    return self:GetCaster():HasModifier("modifier_goju_infinite_void") and self:GetSpecialValueFor("blink_distance") or 0
end

function goju_infinite_void:GetBehavior()
    return self:GetCaster():HasModifier("modifier_goju_infinite_void") and DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_UNIT_TARGET or self.BaseClass.GetBehavior(self)
end

function goju_infinite_void:GetAbilityTextureName()
    return self:GetCaster():HasModifier("modifier_goju_infinite_void") and "gojo/gojo_infinity2" or self.BaseClass.GetAbilityTextureName(self)
end

function goju_infinite_void:OnSpellStart()
    local hCaster = self:GetCaster()
    local hPoint = self:GetCursorPosition()
    local hTarget = self:GetCursorTarget()
    
    if not hCaster:HasModifier("modifier_goju_infinite_void") then
        local fDuration = self:GetSpecialValueFor("duration")
        local hModifier = hCaster:AddNewModifier(hCaster, self, "modifier_goju_infinite_void", { duration = fDuration })
        
        if hCaster:HasModifier("modifier_item_six_eyes_active") then
            EmitSoundOn("Gojo.hehehe", hCaster)
            EmitSoundOn("Gojo.aura_sound", hCaster)
            Timers:CreateTimer(0.25, function()
                if hModifier and hCaster:HasModifier("modifier_goju_infinite_void") and not hCaster:IsNull() then
                    EmitSoundOn("Gojo.aura_sound", hCaster)
                    return 0.25
                end
                StopSoundOn("Gojo.aura_sound", hCaster)
            end)
        end
    else
        self:Blink(hCaster, hPoint, hTarget)
    end
end

function goju_infinite_void:Blink(hCaster, hPoint, hTarget)
    local fBlinkDistance = self:GetSpecialValueFor("blink_distance")
    local attacks_duration = self:GetSpecialValueFor("attacks_duration")
    local vDirection = GetDirection(hPoint, hCaster)
    fBlinkDistance = math.min(GetDistance(hPoint, hCaster), fBlinkDistance)
    vDirection = hCaster:GetOrigin() + vDirection * fBlinkDistance
    self.attacks_count = self:GetSpecialValueFor("attacks_count")
    
    local iParticle = ParticleManager:CreateParticle("particles/items_fx/blink_dagger_start.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(iParticle, 0, hCaster:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(iParticle)
    
    if hTarget and GetDistance(hTarget, hCaster) <= fBlinkDistance then
        Timers:CreateTimer(0, function()
            if self.attacks_count > 0 then
                self.attacks_count = self.attacks_count - 1
                self:Hit(hCaster, hTarget)
                return 0.35
            else
                if not hTarget:IsMagicImmune() then
                    hTarget:AddNewModifier(hCaster, self, "modifier_stunned", {duration = self:GetSpecialValueFor("stun_duration")})
                end
            end
        end)
    else
        FindClearSpaceForUnit( hCaster, vDirection, true )
    end
    ProjectileManager:ProjectileDodge(hCaster)

    local nParticle = ParticleManager:CreateParticle("particles/items_fx/blink_dagger_end.vpcf", PATTACH_ABSORIGIN, hCaster)
    ParticleManager:ReleaseParticleIndex(nParticle)
    
    EmitSoundOn("Gojo.blink", hCaster)
end

function goju_infinite_void:Hit(hCaster, hTarget)
    if hCaster and hCaster:IsAlive() and hTarget:IsAlive() then
        local anim_Table = {
            ACT_DOTA_CAST_ALACRITY,
            ACT_DOTA_CAST_ALACRITY_ORB,
            ACT_DOTA_CAST_ABILITY_5,
            ACT_DOTA_CAST_ABILITY_7,
            ACT_DOTA_CAST_CHAOS_METEOR,
        }
        local vDirection = GetDirection(hTarget, hCaster)
        local vTargetLoc = hTarget:GetOrigin()
        local fBoundingR = ( hCaster:BoundingRadius2D() + hTarget:BoundingRadius2D()) -- Need this Diameter or FindClearSpaceForUnit will not position properly
        vTargetLoc = vTargetLoc - vDirection * fBoundingR
        
        if self.attacks_count > 1 then
            hCaster:SetOrigin(vTargetLoc)
        else
            FindClearSpaceForUnit( hCaster, vTargetLoc, true )
        end
        
        if GetDistance(hTarget, hCaster) <= fBoundingR * 1.1 then -- Add extra distance in cases where FindClearSpaceForUnit does not position close enough
            hCaster:FaceTowards(hTarget:GetOrigin())
            hCaster:StartGestureWithPlaybackRate(anim_Table[RandomInt(1, #anim_Table)], 1.5)
            hTarget:RemoveModifierByName("modifier_goju_infinity_motion")
            hTarget:AddNewModifier(hCaster, self, "modifier_goju_infinity_motion", { duration = 0.25})
            
            local ParticleExp = "particles/gojo/kick/kick1_arc.vpcf"
            local GinFx = ParticleManager:CreateParticle(ParticleExp, PATTACH_ABSORIGIN_FOLLOW, hCaster)
            ParticleManager:ReleaseParticleIndex(GinFx)
            EmitSoundOn("Gojo.hit1", hTarget)
        end
    end
end

modifier_goju_infinite_void = modifier_goju_infinite_void or class ({})
function modifier_goju_infinite_void:IsHidden() return false end
function modifier_goju_infinite_void:IsPurgeable() return true end
function modifier_goju_infinite_void:IsPurgeException() return true end
function modifier_goju_infinite_void:RemoveOnDeath() return true end

function modifier_goju_infinite_void:DeclareFunctions()
    local tFunc = {
        MODIFIER_PROPERTY_DODGE_PROJECTILE,
        MODIFIER_PROPERTY_AVOID_DAMAGE_AFTER_REDUCTIONS,
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE,
        --MODIFIER_EVENT_ON_ORDER,
    }
    return tFunc
end

function modifier_goju_infinite_void:GetModifierDodgeProjectile()
    return self.bIsOwner and 1
end

function modifier_goju_infinite_void:GetModifierIgnoreMovespeedLimit(keys)
    if self.bIsOwner and self.parent:HasModifier("modifier_item_six_eyes_active") then
        return 1
    end
end

function modifier_goju_infinite_void:GetModifierMoveSpeed_Absolute(keys)
    if self.bIsOwner and self.parent:HasModifier("modifier_item_six_eyes_active") then
        return self:GetAbility():GetSpecialValueFor("six_eyes_movespeed")
    end
end

function modifier_goju_infinite_void:OnCreated(hTable)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.bIsOwner = self.caster == self.parent
    self.fRadius = self.ability:GetSpecialValueFor("radius")
    self.vOriginP = self.parent:GetOrigin()

    if not self.bIsOwner then
        self:StartIntervalThink(0.01)
    else
        if self.parent:HasModifier("modifier_item_six_eyes_active") then
            local nGojoAuraFX = ParticleManager:CreateParticle("particles/gojo/gojo_aura.vpcf", PATTACH_CUSTOMORIGIN, self.parent)
            ParticleManager:SetParticleControlEnt(nGojoAuraFX, 0, self.parent, PATTACH_POINT_FOLLOW, "attach_hitloc", self.parent:GetAbsOrigin() + Vector(0, 0, 500), true)
            self:AddParticle(nGojoAuraFX, false, false, -1, false, false)
        else
            local nGojoAuraFX = ParticleManager:CreateParticle("particles/gojo/infinite_void/gojo_infinite_void_refract.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
            self:AddParticle(nGojoAuraFX, false, false, -1, false, false)
        end
        self.iDmgTreshold = self.ability:GetSpecialValueFor("damage_treshold")
        self.ability:EndCooldown()
    end
end

function modifier_goju_infinite_void:OnIntervalThink()
    if not IsServer() then return end
    if self.parent:IsNull() then return end
    self.fDistance  = GetDistance(self.caster, self.parent)
    self.vDirection = GetDirection(self.caster, self.parent)
    if self:CanMove() then self.vOriginP = self.parent:GetOrigin() return end
    self:BlockOrPushEnemy()
end

function modifier_goju_infinite_void:CanMove()
    local vFacingDirection = self.parent:GetForwardVector():Normalized()
       
    if self.parent:HasModifier("modifier_goju_infinity_motion") then
        return true
    end
    
    if self.caster:HasModifier("modifier_item_six_eyes_active") then
        return false
    end
    
    local hModifier = self.parent:FindModifierByName("modifier_knockback")
    if hModifier then
        if hModifier:GetCaster() == self.caster then
            return true
        end
    end
    
    self.parent:InterruptMotionControllers(true)
    
    if self.fDistance <= self.fRadius + 100 and self.vDirection:Dot(vFacingDirection) <= 0 and self.parent:IsMoving() and not self.parent:IsCurrentlyHorizontalMotionControlled() then
        --and not self.parent:IsCurrentlyVerticalMotionControlled() then 
        return true
    end     
    return false
end

function modifier_goju_infinite_void:BlockOrPushEnemy()
    local vCurPos = self.parent:GetOrigin()
    local vGroundPos = GetGroundPosition(vCurPos, self.parent)
    local fSpeed = (self.caster:GetIdealSpeed() + 500) * 0.01
    local vNextPos = vCurPos - self.vDirection * fSpeed
    local bSixEyes = self.caster:HasModifier("modifier_item_six_eyes_active")
    local fDistance = bSixEyes and 200 or 100
                       
    if bSixEyes then
        local vForward = self.caster:GetForwardVector()
        if self.vDirection:Dot(vForward) <= 0 then
            vNextPos = vCurPos + vForward * fSpeed
        end
    end
    
    if self.fDistance <= fDistance then
        vCurPos.z = vGroundPos.z
        self.parent:SetOrigin(vNextPos)
        self.vOriginP = vNextPos
        
        if bSixEyes and ( not GridNav:IsTraversable(self.vOriginP) or GridNav:IsBlocked(self.vOriginP) ) then
            if not self.__fDmgInterval then self.__fDmgInterval = 0.25 end
            
            self.__fDmgInterval = self.__fDmgInterval + 0.01
            
            if self.__fDmgInterval >= 0.25 then
                local hDamageTable = {  
                    victim = self.parent,
                    attacker = self.caster,
                    damage = self.ability:GetSpecialValueFor("aura_crash_damage"),
                    damage_type = DAMAGE_TYPE_PHYSICAL,
                    ability = self.ability,
                    damage_flags = 0
                }
                ApplyDamage(hDamageTable)

                EmitSoundOn("Gojo.aura_crush", self.parent)
                self.__fDmgInterval = 0
            end
            self.parent:SetOrigin(vCurPos)
        end
    else
        self.parent:SetOrigin(self.vOriginP)
    end     
end

function modifier_goju_infinite_void:GetModifierAvoidDamageAfterReductions(keys)
    if not IsServer() then return end
    if keys.attacker and keys.target and keys.target == self.parent and self.bIsOwner then
        if keys.damage < self.iDmgTreshold then
            return 1
        end
    end
end

function modifier_goju_infinite_void:OnDestroy()
    if not IsServer() then return end
    local hModifier = self.parent:FindModifierByName("modifier_knockback")
    if not self.bIsOwner then
        if not self.parent:HasModifier("modifier_goju_infinity_motion") and not hModifier then
            FindClearSpaceForUnit( self.parent, self.parent:GetAbsOrigin(), true )
        end
        return
    end
    
    if self.ability and self.ability:IsFullyCastable() then
        self.ability:StartCooldown(self.ability:GetCooldown(-1) * self.caster:GetCooldownReduction())
    end
end

function modifier_goju_infinite_void:IsAura() return self.bIsOwner end
function modifier_goju_infinite_void:GetModifierAura() return "modifier_goju_infinite_void" end
function modifier_goju_infinite_void:GetAuraRadius() return self.fRadius end
function modifier_goju_infinite_void:GetAuraDuration() return 0.01 end
function modifier_goju_infinite_void:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_goju_infinite_void:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_goju_infinite_void:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_NONE end


--[[function modifier_goju_infinite_void:OnOrder(keys)
    if self.bIsOwner then return end

    if keys.unit and keys.unit == self.parent and keys.unit:IsRealHero() and not keys.unit:IsBuilding() then
        local fDistance  = GetDistance(keys.unit, self.caster)
        local vDirection = GetDirection(keys.unit, self.caster)
        local vFacingDirection = self.parent:GetForwardVector():Normalized()
        
        if (keys.order_type == DOTA_UNIT_ORDER_ATTACK_MOVE) 
            or (keys.order_type == DOTA_UNIT_ORDER_MOVE_TO_POSITION)
            or (keys.order_type == DOTA_UNIT_ORDER_ATTACK_TARGET )
            or (keys.order_type == DOTA_UNIT_ORDER_CAST_POSITION )
            or (keys.order_type == DOTA_UNIT_ORDER_CAST_TARGET ) 
            or (keys.order_type == DOTA_UNIT_ORDER_MOVE_TO_DIRECTION ) then
            if fDistance <= 250 and vDirection:Dot(vFacingDirection) <= 0 then
                --keys.unit:Stop()
                keys.unit:AddNewModifier(self.parent, self.ability, "modifier_stunned", {duration = 1.0})
                print("TEST HMMMMM")
            end            
        end
    end
end]]--

modifier_goju_infinity_motion = modifier_goju_infinity_motion or class({})
function modifier_goju_infinity_motion:IsHidden() return false end
function modifier_goju_infinity_motion:IsPurgeable() return false end
function modifier_goju_infinity_motion:RemoveOnDeath() return true end

function modifier_goju_infinity_motion:CheckState()
    return {
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_MUTED] = true,
    }
end

function modifier_goju_infinity_motion:OnCreated(hTable)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.push_distance = self.ability:GetSpecialValueFor("push_distance")
    self.push_duration = self.ability:GetSpecialValueFor("push_duration")
    self.chain_radius = self.ability:GetSpecialValueFor("chain_radius")
    self.damage = self.caster:GetAverageTrueAttackDamage(nil) + self.ability:GetSpecialValueFor("bonus_damage")
    self.direction = GetDirection(self.parent, self.caster)

    if self.direction:Length2D() <= 0.01 then
        self.direction = self.caster:GetForwardVector()
        self.direction.z = 0
        self.direction = self.direction:Normalized()
    end

    self.start_position = self.parent:GetAbsOrigin()
    self.end_position = self.start_position + self.direction * self.push_distance
    self.speed = self.push_distance / math.max(self.push_duration, 0.01)

    self.chain_applied = false

    if self:ApplyHorizontalMotionController() == false
        or self:ApplyVerticalMotionController() == false then
        self:Destroy()
        return
    end

    local damage_Table = {
        victim = self.parent,
        attacker = self.caster,
        damage = self.damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self.ability
    }
    ApplyDamage(damage_Table)
    self.caster:PerformAttack(self.parent, true, true, true, true, false, true, true)

    self:ApplyChain()
end

function modifier_goju_infinity_motion:ApplyChain()
    if self.chain_applied then
        return
    end

    self.chain_applied = true

    if not self.chain_radius or self.chain_radius <= 0 then
        return
    end

    local enemies = FindUnitsInRadius(
        self.caster:GetTeamNumber(),
        self.parent:GetAbsOrigin(),
        nil,
        self.chain_radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_CLOSEST,
        false
    )

    for _, enemy in pairs(enemies) do
        if enemy and not enemy:IsNull() and enemy:IsAlive() and enemy ~= self.parent and enemy ~= self.caster and not enemy:HasModifier("modifier_goju_infinity_motion") then
            enemy:AddNewModifier(self.caster, self.ability, "modifier_goju_infinity_motion", {duration = self.push_duration})
        end
    end
end

function modifier_goju_infinity_motion:UpdateHorizontalMotion(me, dt)
    if not IsServer() then return end
    if not me or me:IsNull() then return end

    local current_position = me:GetAbsOrigin()
    local remaining = self.end_position - current_position
    local distance = remaining:Length2D()

    if distance <= 5 then
        me:SetAbsOrigin(self.end_position)
        return
    end

    local move_distance = self.speed * dt

    if move_distance >= distance then
        me:SetAbsOrigin(self.end_position)
    else
        local direction = remaining:Normalized()
        local new_position = current_position + direction * move_distance

        new_position.z = GetGroundPosition(new_position, me).z

        me:SetAbsOrigin(new_position)
    end
end

function modifier_goju_infinity_motion:UpdateVerticalMotion(me, dt)
    if not IsServer() then return end

    local pos = me:GetAbsOrigin()
    pos.z = GetGroundPosition(pos, me).z

    me:SetAbsOrigin(pos)
end

function modifier_goju_infinity_motion:OnHorizontalMotionInterrupted()
    if IsServer() then
        self:Destroy()
    end
end

function modifier_goju_infinity_motion:OnVerticalMotionInterrupted()
    if IsServer() then
        self:Destroy()
    end
end

function modifier_goju_infinity_motion:OnDestroy()
    if not IsServer() then return end
    if self.parent and not self.parent:IsNull() then
        self.parent:InterruptMotionControllers(true)
        FindClearSpaceForUnit( self.parent, self.parent:GetAbsOrigin(), true)  
    end
end