LinkLuaModifier( "modifier_ability_lotus_collect", "abilities/ability_lotus_collect.lua", LUA_MODIFIER_MOTION_NONE )

ability_lotus_collect = ability_lotus_collect or class({})

function ability_lotus_collect:Spawn()
    if not IsServer() then return end
    self:SetLevel(1)
end

function ability_lotus_collect:OnSpellStart()
    self.target = self:GetCursorTarget()
    self.target:StartGestureFadeWithSequenceSettings(ACT_DOTA_CHANNEL_ABILITY_1)
    self.target:EmitSound("LotusPool.Channel")
end

function ability_lotus_collect:GetChannelAnimation()
    return ACT_DOTA_GENERIC_CHANNEL_1
end

function ability_lotus_collect:OnChannelFinish(interrupted)
    self.target:RemoveGesture(ACT_DOTA_CHANNEL_ABILITY_1)
    self.target:StopSound("LotusPool.Channel")
    if interrupted then return end
    local mod = self.target:FindModifierByName("modifier_ability_lotus_pool_custom_old")
    if mod and mod.lotus_count > 0 and (self:GetCaster():HasAnyAvailableInventorySpace() or self:GetCaster():HasItemInInventory("item_famango")) then
        self:GetCaster():EmitSound("LotusPool.Target")
        self:GetCaster():AddItemByName("item_famango")

        local pcf = ParticleManager:CreateParticle("particles/world_fountain_of_life/fol_active.vpcf", PATTACH_CUSTOMORIGIN, self.target)
        ParticleManager:SetParticleControl(pcf, 0, self.target:GetAttachmentOrigin(self.target:ScriptLookupAttachment("attach_consumable_" .. mod.lotus_count)))
        ParticleManager:SetParticleControlEnt(pcf, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
        ParticleManager:ReleaseParticleIndex(pcf)

        if mod.lotus_count == 6 then
            mod:OnRefresh()
        end

        mod.lotus_count = mod.lotus_count - 1

        for i=1,6 do
            if i <= mod.lotus_count then
                self.target:SetBodygroupByName("mango"..i, 1)
            else
                self.target:SetBodygroupByName("mango"..i, 0)
            end
        end
        if mod.lotus_count > 0 then
            self:GetCaster():CastAbilityOnTarget(self.target, self, -1)
        end
    end
end