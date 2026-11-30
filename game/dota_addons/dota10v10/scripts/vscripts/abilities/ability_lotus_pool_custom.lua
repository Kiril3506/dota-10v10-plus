LinkLuaModifier( "modifier_ability_lotus_pool_custom", "abilities/ability_lotus_pool_custom.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_lotus_pool_custom_pickup", "abilities/ability_lotus_pool_custom.lua", LUA_MODIFIER_MOTION_NONE )

ability_lotus_pool_custom = class({})

function ability_lotus_pool_custom:GetIntrinsicModifierName()
	return "modifier_ability_lotus_pool_custom"
end

modifier_ability_lotus_pool_custom = class({})
function modifier_ability_lotus_pool_custom:IsHidden() return true end
function modifier_ability_lotus_pool_custom:IsDebuff() return false end
function modifier_ability_lotus_pool_custom:IsPurgable() return false end
function modifier_ability_lotus_pool_custom:IsPurgeException() return false end
function modifier_ability_lotus_pool_custom:IsStunDebuff() return false end
function modifier_ability_lotus_pool_custom:RemoveOnDeath() return false end
function modifier_ability_lotus_pool_custom:DestroyOnExpire() return false end

function modifier_ability_lotus_pool_custom:OnCreated()
    self.lotus_count = 0
    self.first_lotus_pickup_time = self:GetAbility():GetSpecialValueFor("first_lotus_pickup_time")
    self.pickup_time_reduction_pct = self:GetAbility():GetSpecialValueFor("pickup_time_reduction_pct")
    self.min_lotus_pickup_time = self:GetAbility():GetSpecialValueFor("min_lotus_pickup_time")

    self.cur_pickup_time = self:GetAbility():GetSpecialValueFor("first_lotus_pickup_time")
    if not IsServer() then return end

    self.unit_pickuped = {}
    self.lotus_timer = IsInToolsMode() and 10 or 300
    self.pickup_time = 0

    self:StartIntervalThink(0.1)
end

function modifier_ability_lotus_pool_custom:OnIntervalThink()
    self.lotus_timer = self.lotus_timer - 0.1
    if self.lotus_timer <= 0 then
        self.lotus_count = min(6, self.lotus_count + 1)
        if self.lotus_count > 0 then
            for i=1,self.lotus_count do
                self:GetParent():SetBodygroupByName("mango"..i, 1)
            end
        else
            for i=1,self.lotus_count do
                self:GetParent():SetBodygroupByName("mango"..i, 0)
            end
        end
        self.lotus_timer = IsInToolsMode() and 10 or 300
    end
    if #self.unit_pickuped > 0 and self.lotus_count > 0 and self.unit_pickuped[1] and (self.unit_pickuped[1]:HasAnyAvailableInventorySpace() or self.unit_pickuped[1]:HasItemInInventory("item_famango")) then
        self.pickup_time = self.pickup_time + 0.1
        if self.pickup_pcf == nil then
            self.pickup_pcf = ParticleManager:CreateParticle("particles/generic_gameplay/launchpad_progress_ring.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        end
        if self.pickup_time > self.cur_pickup_time then
            self.lotus_count = self.lotus_count - 1
            if self.lotus_count < 0 then
                self.lotus_count = 0
            end
            for i=1,6 do
                if i <= self.lotus_count then
                    self:GetParent():SetBodygroupByName("mango"..i, 1)
                else
                    self:GetParent():SetBodygroupByName("mango"..i, 0)
                end
            end
            self.pickup_time = 0
            ParticleManager:DestroyParticle(self.pickup_pcf, true)
            ParticleManager:ReleaseParticleIndex(self.pickup_pcf)
            self.pickup_pcf = nil
            self.cur_pickup_time = math.max(self.min_lotus_pickup_time, self.cur_pickup_time * (self.pickup_time_reduction_pct / 100))
            local pcf = ParticleManager:CreateParticle("particles/world_fountain_of_life/fol_active.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent())
            ParticleManager:SetParticleControl(pcf, 0, self:GetParent():GetAttachmentOrigin(self:GetParent():ScriptLookupAttachment("attach_consumable_" .. self.lotus_count)))
            ParticleManager:SetParticleControlEnt(pcf, 1, self.unit_pickuped[1], PATTACH_POINT_FOLLOW, "attach_hitloc", self.unit_pickuped[1]:GetAbsOrigin(), true)
            ParticleManager:ReleaseParticleIndex(pcf)
            self.unit_pickuped[1]:AddItemByName("item_famango")
        end
        if self.pickup_pcf then
            ParticleManager:SetParticleControl(self.pickup_pcf, 1, Vector(300, (self.pickup_time / self.cur_pickup_time) * 300, 0))
        end
    elseif self.lotus_count > 0 then
        self.pickup_time = self.pickup_time - 0.1
        if self.pickup_time < 0 then
            self.pickup_time = 0
        end
        if self.pickup_pcf then
            ParticleManager:SetParticleControl(self.pickup_pcf, 1, Vector(300, (self.pickup_time / self.cur_pickup_time) * 300, 0))
            if self.pickup_time == 0 then
                ParticleManager:DestroyParticle(self.pickup_pcf, false)
                ParticleManager:ReleaseParticleIndex(self.pickup_pcf)
                self.pickup_pcf = nil
                self.cur_pickup_time = self.first_lotus_pickup_time
            end
        end
    else
        self.pickup_time = 0
        if self.pickup_pcf then
            if self.pickup_time == 0 then
                ParticleManager:DestroyParticle(self.pickup_pcf, true)
                ParticleManager:ReleaseParticleIndex(self.pickup_pcf)
                self.pickup_pcf = nil
                self.cur_pickup_time = self.first_lotus_pickup_time
            end
        end
    end
end

function modifier_ability_lotus_pool_custom:IsAura() return true end
function modifier_ability_lotus_pool_custom:GetModifierAura() return "modifier_ability_lotus_pool_custom_pickup" end
function modifier_ability_lotus_pool_custom:GetAuraRadius() return 350 end
function modifier_ability_lotus_pool_custom:GetAuraDuration() return 0.5 end
function modifier_ability_lotus_pool_custom:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ability_lotus_pool_custom:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_ability_lotus_pool_custom:GetAuraSearchFlags() return 0 end

modifier_ability_lotus_pool_custom_pickup = class({})
function modifier_ability_lotus_pool_custom_pickup:IsHidden() return true end
function modifier_ability_lotus_pool_custom_pickup:IsDebuff() return false end
function modifier_ability_lotus_pool_custom_pickup:IsPurgable() return false end
function modifier_ability_lotus_pool_custom_pickup:IsPurgeException() return false end
function modifier_ability_lotus_pool_custom_pickup:IsStunDebuff() return false end
function modifier_ability_lotus_pool_custom_pickup:RemoveOnDeath() return true end
function modifier_ability_lotus_pool_custom_pickup:DestroyOnExpire() return true end

function modifier_ability_lotus_pool_custom_pickup:OnCreated()
    if not IsServer() then return end
    self.mod = self:GetAuraOwner():FindModifierByName("modifier_ability_lotus_pool_custom")
    if self.mod then
        table.insert(self.mod.unit_pickuped, self:GetParent())
    end
end

function modifier_ability_lotus_pool_custom_pickup:OnDestroy()
    if not IsServer() then return end
    if self.mod then
        self.mod.unit_pickuped = table.pop_back_item(self.mod.unit_pickuped,self:GetParent())
    end
end

function table.pop_back_item(tbl,item)
    for i = #tbl, 1,-1 do
       if tbl[i] == item then
            table.remove(tbl,i)
            break
       end
    end
    return tbl
end