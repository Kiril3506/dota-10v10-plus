modifier_invoker_scout_owl_lua = class({})

function modifier_invoker_scout_owl_lua:IsHidden() return true end
function modifier_invoker_scout_owl_lua:IsPurgable() return false end
function modifier_invoker_scout_owl_lua:IsDebuff() return false end
function modifier_invoker_scout_owl_lua:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT end

function modifier_invoker_scout_owl_lua:CheckState()
	local state = {
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_NOT_ON_MINIMAP] = false,
		[MODIFIER_STATE_FLYING] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_OUT_OF_GAME] = false,
		[MODIFIER_STATE_MAGIC_IMMUNE] = true,
		[MODIFIER_STATE_ATTACK_IMMUNE] = true,
		[MODIFIER_STATE_INVISIBLE] = self:GetAbility().wex_maxed and true or false,
	}
	return state
end

function modifier_invoker_scout_owl_lua:DeclareFunctions()
	return { MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE, MODIFIER_PROPERTY_BONUS_VISION_PERCENTAGE }
end

function modifier_invoker_scout_owl_lua:GetModifierMoveSpeed_Absolute()
	return self:GetAbility().owl_speed or 200
end

function modifier_invoker_scout_owl_lua:GetBonusVisionPercentage()
	return 100
end

function modifier_invoker_scout_owl_lua:OnCreated(kv)
	if not IsServer() then return end
	self:GetParent():SetDayTimeVisionRange(self:GetAbility().owl_vision or 200)
	self:GetParent():SetNightTimeVisionRange(self:GetAbility().owl_vision or 200)
	self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_truesight", {radius = 900})
	if self:GetAbility().wex_maxed then
		self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invisible", {fade_delay = 2})
	end
end

function modifier_invoker_scout_owl_lua:OnDestroy()
	if not IsServer() then return end
	self:GetParent():ForceKill(false)
end
