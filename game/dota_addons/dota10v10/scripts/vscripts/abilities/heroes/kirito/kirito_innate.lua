LinkLuaModifier("modifier_kirito_innate", "abilities/heroes/kirito/kirito_innate.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_innate_target", "abilities/heroes/kirito/kirito_innate.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_innate_wraith_form", "abilities/heroes/kirito/kirito_innate.lua", LUA_MODIFIER_MOTION_NONE)

kirito_innate = class({})

function kirito_innate:GetIntrinsicModifierName()
    if self:GetCaster():IsIllusion() then return end
    return "modifier_kirito_innate"
end

modifier_kirito_innate = class({})

function modifier_kirito_innate:IsHidden() return true end
function modifier_kirito_innate:IsDebuff() return false end
function modifier_kirito_innate:IsPurgable() return false end

function modifier_kirito_innate:OnCreated()
    if not IsServer() then return end 
    self.isDeath = false

    local hero = self:GetParent()
    local function HideWearables()
        if not hero or hero:IsNull() then return end
        local children = hero:GetChildren()
        for _, child in pairs(children) do
            if child and not child:IsNull() and child:GetClassname() == "dota_item_wearable" then
                child:AddEffects(EF_NODRAW)
            end
        end
    end

    Timers:CreateTimer(0.03, function() HideWearables() end)
    Timers:CreateTimer(0.1, function() HideWearables() end)
    Timers:CreateTimer(0.5, function() HideWearables() end)
end

function modifier_kirito_innate:CheckState()
	local state = {
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
	}
	return state
end

function modifier_kirito_innate:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_PROPERTY_MIN_HEALTH,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
	}
	return funcs
end

function modifier_kirito_innate:OnAttack(params)
    if not IsServer() then return end
    if params.target == self:GetParent() then return end
    if params.attacker ~= self:GetParent() then return end
    local target = params.target
    local ent = target:entindex()
    self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_kirito_innate_target", {target = ent})
end

function modifier_kirito_innate:OnTakeDamage(params)
    if not IsServer() then return end
    if self:GetParent() ~= params.unit then return end
    if self:GetParent() == params.attacker then return end
    if self:GetParent():HasModifier("modifier_item_uebator_active") then
        return
    end
    if self:GetParent():HasModifier("modifier_item_aeon_disk_buff") then
        return
    end
    if not self:GetParent():HasModifier("modifier_item_uebator_cooldown") and self:GetParent():HasModifier("modifier_item_uebator") then
        return
    end
    for i = 0, 5 do 
        local item = self:GetParent():GetItemInSlot(i)
        if item then
            if item:GetName() == "item_aeon_disk" then
                if item:IsFullyCastable() then
                    return
                end
            end
        end        
    end
    local duration = self:GetAbility():GetSpecialValueFor("duration")
    if params.damage > 0 and self:GetParent():GetHealth() <= 1 and not self.isDeath then
        self.isDeath = true
        self:GetParent():SetHealth(1)
        self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_kirito_innate_wraith_form", {duration = duration, killer = params.attacker:entindex()})
    end          
end

function modifier_kirito_innate:GetMinHealth()
    if not self:GetParent():IsIllusion() and not self.isDeath then
        return 1
    end
end

modifier_kirito_innate_wraith_form = class({})

function modifier_kirito_innate_wraith_form:IsPurgable() return false end

function modifier_kirito_innate_wraith_form:OnCreated(data)
    if not IsServer() then return end
    self.killer = EntIndexToHScript(data.killer)
    if self.killer and not self.killer:IsHero() and self.killer:GetOwner() then
        self.killer = self.killer:GetOwner()
    end
    EmitSoundOn("kirito_innate", self:GetParent())
end

function modifier_kirito_innate_wraith_form:OnDestroy()
    if not IsServer() then return end
    self:GetParent():Kill(self:GetAbility(), self.killer)
    local mod = self:GetParent():FindModifierByName("modifier_kirito_innate")
    mod.isDeath = false
    self:GetParent():StopSound("kirito_innate")
end

function modifier_kirito_innate_wraith_form:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,        
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
        MODIFIER_PROPERTY_DISABLE_HEALING,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end

function modifier_kirito_innate_wraith_form:GetAbsoluteNoDamageMagical(params) return 1 end
function modifier_kirito_innate_wraith_form:GetAbsoluteNoDamagePhysical(params) return 1 end
function modifier_kirito_innate_wraith_form:GetAbsoluteNoDamagePure(params) return 1 end
function modifier_kirito_innate_wraith_form:GetDisableHealing() return 1 end

function modifier_kirito_innate_wraith_form:GetModifierAttackSpeedBonus_Constant() 
    return self:GetAbility():GetSpecialValueFor("bonus_as")
end

function modifier_kirito_innate_wraith_form:GetModifierMoveSpeedBonus_Percentage() 
    return self:GetAbility():GetSpecialValueFor("bonus_ms")
end

function modifier_kirito_innate_wraith_form:CheckState()
    return {[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true}
end

function modifier_kirito_innate_wraith_form:GetStatusEffectName()
    return "particles/kirito/p/kirito_cheater_ghost.vpcf"
end

modifier_kirito_innate_target = class({})

function modifier_kirito_innate_target:IsHidden() return true end
function modifier_kirito_innate_target:IsDebuff() return false end
function modifier_kirito_innate_target:IsPurgable() return false end

function modifier_kirito_innate_target:OnCreated( kv )
    if not IsServer() then return end
    self.anim = RandomInt(1, 2)
	self.target = EntIndexToHScript( kv.target )
    self._modLock = {
                        "modifier_kirito_spear",
                        "modifier_kirito_spear_stand",
                        "modifier_kirito_mark",
                    }
	self:StartIntervalThink(FrameTime())
end

function modifier_kirito_innate_target:OnRefresh( kv )
    if not IsServer() then return end
	self.target = EntIndexToHScript( kv.target )
end

function modifier_kirito_innate_target:OnOrder( params )
	if not IsServer() then return end
	if params.unit~=self:GetParent() then return end

	if params.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET and params.target==self.target then
		self.follow = true
	else
		self.follow = false
	end

	if params.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET and params.target~=self.target then
		self.attacking = false
	elseif params.order_type==DOTA_UNIT_ORDER_HOLD_POSITION then
		self.attacking = false
	elseif params.order_type==DOTA_UNIT_ORDER_CONTINUE then
		self.attacking = false
	elseif params.order_type==DOTA_UNIT_ORDER_STOP then
		self.attacking = false
	elseif params.order_type==DOTA_UNIT_ORDER_MOVE_TO_DIRECTION then
		self.attacking = false
    elseif params.order_type==DOTA_UNIT_ORDER_CAST_POSITION then
        self.attacking = false
	else
		self.attacking = true
	end
end

function modifier_kirito_innate_target:OnIntervalThink()
    if not self.target or self.target:IsNull() then self:StartIntervalThink(-1) return end
    for _, mod in ipairs(self._modLock) do
        if self:GetParent():HasModifier(mod) then 
            return
        end
    end
	local distance = (self.target:GetOrigin() - self:GetParent():GetOrigin()):Length2D()
    local forward = self.target:GetOrigin() - self:GetParent():GetOrigin()
    forward.z = 0
	forward = forward:Normalized()
	local range = self:GetParent():Script_GetAttackRange()
	self.inRange = distance <= range
    self.rotate = 0

    if self:GetParent():IsDisarmed() or self:GetParent():IsStunned() or self:GetParent():IsHexed() then return end

	if self.inRange and self.attacking and self.target:IsAlive() and not self.target:IsInvulnerable() then
        if not self:GetParent():IsCurrentlyHorizontalMotionControlled() and not self:GetParent():IsCurrentlyVerticalMotionControlled() then
		    self:GetParent():SetForwardVector(forward)
		    self:GetParent():FaceTowards(self.target:GetAbsOrigin())
	    end

        self.rotate = 1
        
		self:GetParent():PerformAttack(self.target, true, true, false, false, false, false, false)
        if self.anim == 1 then
            self:GetParent():StartGestureWithPlaybackRate(ACT_DOTA_ATTACK, self:GetParent():GetDisplayAttackSpeed() / 100)
        elseif self.anim == 2 then
            self:GetParent():StartGestureWithPlaybackRate(ACT_DOTA_ATTACK2, self:GetParent():GetDisplayAttackSpeed() / 100)
        end
        self.anim = RandomInt(1, 2)

        if self.follow and not self:GetParent():IsAttacking() then
            self:GetParent():MoveToNPC(self.target)
        end
	end
end

function modifier_kirito_innate_target:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ORDER,
        MODIFIER_PROPERTY_DISABLE_TURNING,
	}
	return funcs
end

function modifier_kirito_innate_target:GetModifierDisableTurning()
    for _, mod in ipairs(self._modLock) do
        if self:GetParent():HasModifier(mod) then 
            return 0 
        end
    end
	return self.rotate
end