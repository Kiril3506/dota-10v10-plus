goju_hollow_purple_test = goju_hollow_purple_test or class({})

function goju_hollow_purple_test:OnAbilityPhaseStart()
    self.fSpeed = self.fSpeed or self:GetSpecialValueFor("movespeed")
    self.vSpawnLocation = self:GetCaster():GetAbsOrigin() + GetDirection(self:GetCaster():GetCursorPosition(), self:GetCaster():GetAbsOrigin()) * 300

    self.nHollowBallsFX = ParticleManager:CreateParticle("particles/gojo/hollow_purple_combine_balls_main.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(self.nHollowBallsFX, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:SetParticleControl(self.nHollowBallsFX, 25, self.vSpawnLocation + Vector(0, 0, 300))
    self.nHollowPurpleFX = ParticleManager:CreateParticle("particles/gojo/hollow_purple_nuke_combine_main.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControlTransform(self.nHollowPurpleFX, 0, self.vSpawnLocation, self:GetCaster():GetAngles())
    ParticleManager:SetParticleControl(self.nHollowPurpleFX, 6, Vector(self.fSpeed, 0, 0))
                           
    EmitSoundOn("Gojo.hollow_purple_launch_test", self:GetCaster())
    return true
end

function goju_hollow_purple_test:OnSpellStart()
    if not IsServer() then return end
    local hCaster = self:GetCaster()
    local vDirection = hCaster:GetForwardVector()
    local vVelocity = vDirection * self.fSpeed
    local fRadius = self:GetSpecialValueFor("radius")
    local fDistance = self:GetSpecialValueFor("distance")
    
    local hExplosion =  {   
        Ability = self,
        EffectName = "",
        vSpawnOrigin = self.vSpawnLocation,
        fDistance = fDistance,
        fStartRadius = fRadius,
        fEndRadius = fRadius,
        Source = hCaster,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        iUnitTargetTeam = self:GetAbilityTargetTeam(),
        iUnitTargetFlags = self:GetAbilityTargetFlags(),
        iUnitTargetType = self:GetAbilityTargetType(),
        --fExpireTime = GameRules:GetGameTime() + 30,
        --bDeleteOnHit = false,
        vVelocity = vVelocity,
        bProvidesVision = true,
        iVisionRadius = fRadius,
        iVisionTeamNumber = hCaster:GetTeamNumber(),
        ExtraData = { nHollowPurpleVFX = self.nHollowPurpleFX }
    }

    local goju_domain_expansion = hCaster:FindAbilityByName("goju_domain_expansion")
    if goju_domain_expansion then 
        goju_domain_expansion:StartCooldown(self:GetCooldown(-1) * hCaster:GetCooldownReduction())
    end
                        
    if self.nHollowBallsFX then
        ParticleManager:DestroyParticle(self.nHollowBallsFX, true)
        ParticleManager:ReleaseParticleIndex(self.nHollowBallsFX)
    end
    ProjectileManager:CreateLinearProjectile(hExplosion)
    ParticleManager:SetParticleControl(self.nHollowPurpleFX, 1, vVelocity * 4)
end

function goju_hollow_purple_test:OnAbilityPhaseInterrupted()
    if self.nHollowBallsFX then
        ParticleManager:DestroyParticle(self.nHollowBallsFX, true)
        ParticleManager:ReleaseParticleIndex(self.nHollowBallsFX)
    end
    if self.nHollowPurpleFX then
        ParticleManager:DestroyParticle(self.nHollowPurpleFX, false)
        ParticleManager:ReleaseParticleIndex(self.nHollowPurpleFX)
    end
    StopSoundOn("Gojo.hollow_purple_launch_test", self:GetCaster())
end

function goju_hollow_purple_test:OnProjectileThink(vLocation)
    GridNav:DestroyTreesAroundPoint(vLocation, 300, false)
end

function goju_hollow_purple_test:OnProjectileHit_ExtraData(hTarget, vLocation, hTable)
    if hTarget and not self:IsNull() then
        if hTarget:IsNull() then
            if hTable.nHollowPurpleVFX then
                ParticleManager:DestroyParticle(hTable.nHollowPurpleVFX, false)
                ParticleManager:ReleaseParticleIndex(hTable.nHollowPurpleVFX)
            end
            return
        end
        local hCaster = self:GetCaster()
        local fDamage = self:GetSpecialValueFor("damage")
        local hDamageTable = {  
            victim = hTarget,
            attacker = hCaster,
            damage = fDamage,
            damage_type = self:GetAbilityDamageType(),
            ability = self,
            damage_flags = 0
        }
                                
        local hKnockBackTable = {
            should_stun = 0,
            knockback_duration = 1,
            duration = 1,
            knockback_distance = 200,
            knockback_height = 200,
            center_x = vLocation.x,
            center_y = vLocation.y,
            center_z = vLocation.z
        }
                                
        hTarget:RemoveModifierByName("modifier_knockback")
        hTarget:AddNewModifier(hCaster, self, "modifier_knockback", hKnockBackTable)
        ApplyDamage(hDamageTable)
    end
end

