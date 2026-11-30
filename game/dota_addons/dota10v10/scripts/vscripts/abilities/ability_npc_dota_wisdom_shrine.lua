LinkLuaModifier( "modifier_ability_npc_dota_wisdom_shrine", "abilities/ability_npc_dota_wisdom_shrine.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_wisdom_shrine = class({})

function ability_npc_dota_wisdom_shrine:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_wisdom_shrine:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_wisdom_shrine"
end

modifier_ability_npc_dota_wisdom_shrine = class({})
function modifier_ability_npc_dota_wisdom_shrine:IsHidden() return true end
function modifier_ability_npc_dota_wisdom_shrine:IsDebuff() return false end
function modifier_ability_npc_dota_wisdom_shrine:IsPurgable() return false end
function modifier_ability_npc_dota_wisdom_shrine:IsPurgeException() return false end
function modifier_ability_npc_dota_wisdom_shrine:IsStunDebuff() return false end
function modifier_ability_npc_dota_wisdom_shrine:RemoveOnDeath() return false end
function modifier_ability_npc_dota_wisdom_shrine:DestroyOnExpire() return false end

function modifier_ability_npc_dota_wisdom_shrine:OnCreated()
    if not IsServer() then return end
    self.think = 0
    self.last_spawn = GameRules:GetDOTATime(false, false) - 179
    self.active = false
    self.spawn_time = 180
    self.cur_gesture = ACT_DOTA_IDLE
    -- self:GetParent():StartGesture(ACT_DOTA_CAST_ABILITY_1)
    -- self:GetParent():FadeGesture(ACT_DOTA_CAST_ABILITY_1)
    -- self:GetParent():StartGesture(ACT_DOTA_IDLE)

    self.base_exp = {140, 280, 350}
    self.time_exp = {70, 140, 210}
    -- if IsInToolsMode() then
    --     self.spawn_time = 5
    -- end
    self:StartIntervalThink(0.1)
end

function modifier_ability_npc_dota_wisdom_shrine:OnRefresh()
    if not IsServer() then return end
end

function modifier_ability_npc_dota_wisdom_shrine:OnIntervalThink()
    if self.last_spawn + self.spawn_time < GameRules:GetDOTATime(false, false) then
        self.last_spawn = GameRules:GetDOTATime(false, false)
        self.active = true
        if self.cur_gesture ~= ACT_DOTA_SPAWN then
            self:GetParent():AddActivityModifier("active")
            self:GetParent():FadeGesture(self.cur_gesture)
            self:GetParent():FadeGesture(ACT_DOTA_IDLE)
            self:GetParent():StartGesture(ACT_DOTA_IDLE)
            self:GetParent():StartGesture(ACT_DOTA_SPAWN)
            self.cur_gesture = ACT_DOTA_SPAWN
            self.pcf_ambient = ParticleManager:CreateParticle("particles/base_static/experience_shrine_ambient.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
            CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "ShowNotification", {
                building_name = self:GetParent():GetUnitName(),
                text = "Создана Эссенция опыта",
            })
        end
    end

    if self.active then
        self.last_spawn = GameRules:GetDOTATime(false, false)

        local units_frindly = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 300, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        local units_enemy = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 300, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        
        if #units_frindly > 0 and #units_enemy == 0 then
            if not self.pcf then
                self.pcf = ParticleManager:CreateParticle("particles/base_static/experience_shrine_active.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
                ParticleManager:SetParticleControl(self.pcf, 1, Vector(300, self.think / 3 * 300, 0))
            end
            if self.pcf then
                ParticleManager:SetParticleControl(self.pcf, 1, Vector(300, self.think / 3 * 300, 0))
            end
            self.think = self.think + 0.1
            if self.cur_gesture ~= ACT_DOTA_CAST_ABILITY_1 then
                self:GetParent():FadeGesture(ACT_DOTA_IDLE)
                self:GetParent():StartGesture(ACT_DOTA_CAST_ABILITY_1)
                self.cur_gesture = ACT_DOTA_CAST_ABILITY_1
            end
            if self.think >= 3 then
                self.think = 0
                local flXP = math.floor((GameRules:GetDOTATime(false, false) / 60 + 1) / 3) * self.time_exp[self:GetAbility():GetLevel()] + self.base_exp[self:GetAbility():GetLevel()]
                units_frindly[1]:AddExperience(flXP, DOTA_ModifyXP_Outpost, false, true)
                self:GetParent():ClearActivityModifiers()
                self.active = false
                if self.cur_gesture ~= ACT_DOTA_DIE then
                    self:GetParent():FadeGesture(ACT_DOTA_IDLE)
                    self:GetParent():FadeGesture(self.cur_gesture)
                    self:GetParent():StartGesture(ACT_DOTA_DIE)
                    self.cur_gesture = ACT_DOTA_DIE
                    Timers:CreateTimer(3,function()
                        self:GetParent():FadeGesture(ACT_DOTA_IDLE)
                        self:GetParent():StartGesture(ACT_DOTA_IDLE)
                        self.cur_gesture = ACT_DOTA_IDLE
                    end)    
                end
            end
        else
            if self.think > 0 then
                self.think = self.think - 0.1
                if self.cur_gesture ~= ACT_DOTA_CAST_ABILITY_1 then
                    self:GetParent():StartGesture(ACT_DOTA_CAST_ABILITY_1)
                    self.cur_gesture = ACT_DOTA_CAST_ABILITY_1
                end
                if self.think < 0 then
                    self.think = 0
                end
                if self.pcf then
                    ParticleManager:SetParticleControl(self.pcf, 1, Vector(300, self.think / 3 * 300, 0))
                end
            else
                if self.pcf then
                    ParticleManager:DestroyParticle(self.pcf, false)
                    ParticleManager:ReleaseParticleIndex(self.pcf)
                    self.pcf = nil
                end
                if self.pcf_ambient and not self.active then
                    ParticleManager:DestroyParticle(self.pcf_ambient, false)
                    ParticleManager:ReleaseParticleIndex(self.pcf_ambient)
                    self.pcf_ambient = nil
                end
                if self.cur_gesture == ACT_DOTA_CAST_ABILITY_1 then
                    self:GetParent():FadeGesture(self.cur_gesture)
                    self:GetParent():StartGesture(ACT_DOTA_IDLE)
                    self.cur_gesture = ACT_DOTA_IDLE
                end
                self.think = 0
            end
        end
    else
        self.think = 0
    end

    if not self.active and self.pcf then
        ParticleManager:DestroyParticle(self.pcf, false)
        ParticleManager:ReleaseParticleIndex(self.pcf)
        self.think = 0
        self.pcf = nil
        local pcf = ParticleManager:CreateParticle("particles/base_static/experience_shrine_ambient_endcap.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
        ParticleManager:ReleaseParticleIndex(pcf)
    end
    if self.pcf_ambient and not self.active then
        ParticleManager:DestroyParticle(self.pcf_ambient, false)
        ParticleManager:ReleaseParticleIndex(self.pcf_ambient)
        self.pcf_ambient = nil
    end
end