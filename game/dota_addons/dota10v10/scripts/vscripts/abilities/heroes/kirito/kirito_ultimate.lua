LinkLuaModifier("modifier_kirito_ultimate_damage", "abilities/heroes/kirito/kirito_ultimate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_ultimate_shield", "abilities/heroes/kirito/kirito_ultimate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_ultimate_count", "abilities/heroes/kirito/kirito_ultimate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_ultimate_debuff", "abilities/heroes/kirito/kirito_ultimate", LUA_MODIFIER_MOTION_NONE)

kirito_ultimate = class({})

function kirito_ultimate:Precache(context)
    PrecacheResource("particle", "", context)
    PrecacheResource("particle", "", context)
    PrecacheResource("particle", "", context)
end

function kirito_ultimate:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function kirito_ultimate:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function kirito_ultimate:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function kirito_ultimate:GetIntrinsicModifierName()
    return "modifier_kirito_ultimate_damage"
end

function kirito_ultimate:OnAbilityPhaseStart()
    if not IsServer() then return end
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_4)
    --self:GetCaster():EmitSound("")
end

function kirito_ultimate:OnSpellStart()
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.shield_duration = self:GetSpecialValueFor("shield_duration")
    self.caster:AddNewModifier(self.caster, self, "modifier_kirito_ultimate_shield", { duration = self.shield_duration})
end

modifier_kirito_ultimate_damage = class({})

function modifier_kirito_ultimate_damage:IsHidden() return true end
function modifier_kirito_ultimate_damage:IsPurgable() return false end

function modifier_kirito_ultimate_damage:OnCreated()
    if not IsServer() then return end
    self.damage_time = self:GetAbility():GetSpecialValueFor("damage_time")
    self:GetAbility():SetActivated(false)
    self:StartIntervalThink(FrameTime())
end

function modifier_kirito_ultimate_damage:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
    }
end

function modifier_kirito_ultimate_damage:OnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    self.last_damage_time = GameRules:GetGameTime()
end

function modifier_kirito_ultimate_damage:OnIntervalThink()
    if not self:GetAbility() then return end
    self:GetAbility():SetActivated(false)

    if self.last_damage_time then
        if GameRules:GetGameTime() - self.last_damage_time < self.damage_time then
            self:GetAbility():SetActivated(true)
        end
    end
end

modifier_kirito_ultimate_shield = class({})

function modifier_kirito_ultimate_shield:IsHidden() return false end
function modifier_kirito_ultimate_shield:IsPurgable() return true end

function modifier_kirito_ultimate_shield:OnCreated( kv )
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.barrier = self:GetAbility():GetSpecialValueFor("barrier_health")
    self.swords_duration = self:GetAbility():GetSpecialValueFor("swords_duration")
    if not IsServer() then return end
    self.isBreak = true
    self.max_shield = self.barrier
    self.current_shield = self.barrier
    self:SetHasCustomTransmitterData( true )
end

function modifier_kirito_ultimate_shield:OnRefresh( kv )
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.barrier = self:GetAbility():GetSpecialValueFor("barrier_health")
    if not IsServer() then return end
    self.isBreak = true
    self.max_shield = self.barrier
    self.current_shield = self.barrier
    self:SendBuffRefreshToClients()
end

function modifier_kirito_ultimate_shield:OnDestroy()
    if not IsServer() then return end
    if self.isBreak then
        self.parent:AddNewModifier(self.parent, self:GetAbility(), "modifier_kirito_ultimate_count", {duration = self.swords_duration})
    end
end

function modifier_kirito_ultimate_shield:AddCustomTransmitterData()
    local data = 
    {
        max_shield = self.max_shield,
        current_shield = self.current_shield
    }
    return data
end

function modifier_kirito_ultimate_shield:HandleCustomTransmitterData( data )
    self.max_shield = data.max_shield
    self.current_shield = data.current_shield
end

function modifier_kirito_ultimate_shield:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
    }
    return funcs
end

function modifier_kirito_ultimate_shield:GetModifierIncomingDamageConstant( params )
    if not IsServer() then
        if params.report_max then
            return self.max_shield
        else
            return self.current_shield
        end
    end
    if params.damage >= self.current_shield then
        self.isBreak = false
        self:Destroy()
        return -self.current_shield
    else
        self.current_shield = self.current_shield-params.damage
        self:SendBuffRefreshToClients()
        return -params.damage
    end
end

modifier_kirito_ultimate_count = class({})

function modifier_kirito_ultimate_count:IsHidden() return true end
function modifier_kirito_ultimate_count:IsPurgable() return false end
function modifier_kirito_ultimate_count:IsPurgeException() return false end

function modifier_kirito_ultimate_count:OnCreated()
    if not IsServer() then return end
    local numSwords = self:GetAbility():GetSpecialValueFor("swords_count")
    self.numSwords = numSwords
    self.pfx = ParticleManager:CreateParticle( "particles/units/heroes/hero_phoenix/phoenix_fire_spirits.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControl(self.pfx, 1, Vector(numSwords, 0, 0 ) )
    ParticleManager:SetParticleControl(self.pfx, 6, Vector(numSwords, 0, 0 ) )
    for i=1, numSwords do
        ParticleManager:SetParticleControl( self.pfx, 8+i, Vector( 1, 0, 0 ) )
    end
    self:AddParticle( self.pfx, false, false, -1, false, false )
    self:SetStackCount(numSwords) 
    self:GetParent():SwapAbilities( "kirito_ultimate", "kirito_ultimate_launch", false, true )
end

function modifier_kirito_ultimate_count:OnDestroy()
    if not IsServer() then return end
    self:GetParent():SwapAbilities( "kirito_ultimate_launch", "kirito_ultimate", false, true )
end

kirito_ultimate_launch = class({})

function kirito_ultimate_launch:GetAOERadius() 
    return self:GetCaster():FindAbilityByName("kirito_ultimate"):GetSpecialValueFor("radius") 
end

function kirito_ultimate_launch:GetCastAnimation()
    return ACT_DOTA_OVERRIDE_ABILITY_6
end

function kirito_ultimate_launch:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    self.kirito_ultimate = caster:FindAbilityByName("kirito_ultimate")
    if not self.kirito_ultimate then return end
    local modifier_kirito_ultimate_count = caster:FindModifierByName("modifier_kirito_ultimate_count")
    if not modifier_kirito_ultimate_count then return end
    local sword_speed = self.kirito_ultimate:GetSpecialValueFor("sword_speed")
    caster:StartGesture(ACT_DOTA_OVERRIDE_ABILITY_2)
    EmitSoundOn("Hero_Phoenix.FireSpirits.Launch", caster)
    for i=1, modifier_kirito_ultimate_count.numSwords do
        Timers:CreateTimer(0.15 * i, function()
            modifier_kirito_ultimate_count:DecrementStackCount()
            local currentStack = modifier_kirito_ultimate_count:GetStackCount()
            local pfx = modifier_kirito_ultimate_count.pfx
            ParticleManager:SetParticleControl(pfx, 1, Vector( currentStack, 0, 0 ) )
            ParticleManager:SetParticleControl(pfx, 6, Vector(currentStack, 0, 0 ) )
            for i=1, modifier_kirito_ultimate_count.numSwords do
                local radius = 0
                if i <= currentStack then
                    radius = 1
                end
                ParticleManager:SetParticleControl( pfx, 8 + i, Vector( radius, 0, 0 ) )
            end
            local thinker = CreateModifierThinker(self:GetCaster(), self, "modifier_invulnerable", {}, point, self:GetCaster():GetTeamNumber(), false)

            local vStartPos = self:GetCaster():GetAttachmentOrigin( self:GetCaster():ScriptLookupAttachment( "attach_hitloc" ) )
            local direction = (point - vStartPos):Normalized()
        
            local nFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_phoenix/phoenix_fire_spirit_launch.vpcf", PATTACH_CUSTOMORIGIN, nil )
            ParticleManager:SetParticleControl( nFXIndex, 0, vStartPos );
            ParticleManager:SetParticleControl( nFXIndex, 1, direction * sword_speed );
        
            local info =
            {
                Target = thinker,
                Source = caster,
                Ability = self,
                EffectName = "",
                iMoveSpeed = sword_speed,
                vSourceLoc = direction,
                bDrawsOnMinimap = false,
                bDodgeable = false,
                bIsAttack = false,
                bVisibleToEnemies = true,
                bReplaceExisting = false,
                flExpireTime = GameRules:GetGameTime() + 10,
                bProvidesVision = false,
                iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
                ExtraData = {particle = nFXIndex}
            }
            ProjectileManager:CreateTrackingProjectile(info)
            if currentStack < 1 then
                modifier_kirito_ultimate_count:Destroy()
            end
        end)
    end
end

function kirito_ultimate_launch:OnProjectileHit_ExtraData(hTarget, vLocation, data)
    if not IsServer() then return end
    local caster = self:GetCaster()
    local location = vLocation
    if hTarget then
        location = hTarget:GetAbsOrigin()
    end
    local radius = self.kirito_ultimate:GetSpecialValueFor("radius")
    local damage = caster:GetAverageTrueAttackDamage(nil) * self.kirito_ultimate:GetSpecialValueFor("damage_perc") / 100
    local chance = self.kirito_ultimate:GetSpecialValueFor("mark_chance")

    ParticleManager:DestroyParticle(data.particle, true )

    local pfx_explosion = ParticleManager:CreateParticle("particles/units/heroes/hero_phoenix/phoenix_fire_spirit_ground.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pfx_explosion, 0, location)
    ParticleManager:SetParticleControl(pfx_explosion, 1, Vector( radius, radius, radius ) );
    ParticleManager:ReleaseParticleIndex(pfx_explosion)

    EmitSoundOnLocationWithCaster(location, "Hero_Phoenix.ProjectileImpact", self:GetCaster())
    EmitSoundOnLocationWithCaster(location, "Hero_Phoenix.FireSpirits.Target", self:GetCaster())
    AddFOWViewer(self:GetCaster():GetTeamNumber(), location, radius, 1, true)
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), location, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        local kirito_mark = caster:FindAbilityByName("kirito_mark")
        local damageTable = {
        victim = unit,
        attacker = caster,
        damage = damage,
        damage_type = DAMAGE_TYPE_PURE,
        damage_flags = DOTA_DAMAGE_FLAG_NONE,
        ability = self
        }
        ApplyDamage(damageTable)
        if kirito_mark and kirito_mark:GetLevel() > 0 then
            if RollPercentage(chance) then
                kirito_mark:AddTargetMark(unit, true)
            end
        end
        EmitSoundOn( "Hero_Phoenix.FireSpirits.ProjectileHit", unit )
    end
    if hTarget then
        UTIL_Remove(hTarget)
    end
    return true
end