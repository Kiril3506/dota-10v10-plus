LinkLuaModifier("modifier_meepo_w_debuff", "abilities/heroes/meeponegeroi/meepo_w", LUA_MODIFIER_MOTION_NONE)

if IsServer() then
    if not MeeponegeroiAD_ListenerRegistered then
        MeeponegeroiAD_ListenerRegistered = true

        CustomGameEventManager:RegisterListener("meeponegeroi_w_close_clicked", function(_, keys)
            local playerID = keys.PlayerID
            if playerID == nil or playerID == -1 then return end

            local hero = PlayerResource:GetSelectedHeroEntity(playerID)
            if not hero or hero:IsNull() then return end

            local mods = hero:FindAllModifiersByName("modifier_meepo_w_debuff")
            for _,mod in ipairs(mods) do
                if mod and not mod:IsNull() and not mod.close_applied then
                    mod.close_applied = true
                    mod:Destroy()
                end
            end
        end)
    end
end

meepo_w = class({})

function meepo_w:Precache(context)
    local particle_list = {
    }
    for _, particle_name in ipairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function meepo_w:GetCooldown( level )
    return self.BaseClass.GetCooldown( self, level )
end

function meepo_w:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function meepo_w:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    local target = self:GetCursorTarget()
    if target:TriggerSpellAbsorb( self ) then return end
    local max_duration = self:GetSpecialValueFor("max_duration")
    if target:HasModifier("modifier_meepo_w_debuff") then 
        local mod = target:FindModifierByName("modifier_meepo_w_debuff")
        mod:Destroy()
    end
    target:AddNewModifier(caster, self, "modifier_meepo_w_debuff", {duration = max_duration})
end

modifier_meepo_w_debuff = class({})
function modifier_meepo_w_debuff:IsHidden() return false end
function modifier_meepo_w_debuff:IsDebuff() return true end
function modifier_meepo_w_debuff:IsBuff() return false end
function modifier_meepo_w_debuff:IsPurgable() return false end

function modifier_meepo_w_debuff:OnCreated(kv)
    if not IsServer() then return end
    self.caster  = self:GetCaster()
    self.parent  = self:GetParent()
    self.ability = self:GetAbility()
    self.countdown = self.ability:GetSpecialValueFor("min_duration")
    self.damage = self.ability:GetSpecialValueFor("damage")

    self.video_shown = false
    self.close_applied = false
    if self.caster and not self.caster:IsNull() and self.parent and not self.parent:IsNull() then
        if self.parent:IsRealHero() and not self.parent:IsIllusion() then
            self:ShowADVideo()
        end
    end
    ApplyDamage({
        victim = self.parent,
        attacker = self.caster,
        damage = self.damage,
        damage_type = self.ability:GetAbilityDamageType(),
        damage_flags = 0,
        ability = self.ability
    })
    self:StartIntervalThink(0.5)
    self:OnIntervalThink()
end

function modifier_meepo_w_debuff:ShowADVideo()
    if self.video_shown then return end
    if not self.parent or self.parent:IsNull() then return end
    local playerID = self.parent:GetPlayerOwnerID()
    if playerID ~= nil and playerID ~= -1 then
        local player = PlayerResource:GetPlayer(playerID)
        if player then
            CustomGameEventManager:Send_ServerToPlayer(player, "MeeponegeroiADShow", {countdown = self.countdown})
            self.video_shown = true
        end
    end
end

function modifier_meepo_w_debuff:OnDestroy()
    if not IsServer() then return end
    self.gold = self.ability:GetSpecialValueFor("gold") / 100 * self.parent:GetGold()
    if self.close_applied then
        self.gold = self.gold / 2
    end
    self.caster:ModifyGold(self.gold, false, 0)
    SendOverheadEventMessage(self.caster, OVERHEAD_ALERT_GOLD, self.caster, self.gold, nil)
    ApplyDamage({
        victim = self.parent,
        attacker = self.caster,
        damage = self.gold,
        damage_type = self:GetAbility():GetAbilityDamageType(),
        damage_flags = 0,
        ability = self.ability
    })
    EmitSoundOn("DOTA_Item.Hand_Of_Midas", self.caster)
    self:GetParent():Stop()
    if self.parent and not self.parent:IsNull() then
        local playerID = self.parent:GetPlayerOwnerID()
        if playerID ~= nil and playerID ~= -1 then
            local player = PlayerResource:GetPlayer(playerID)
            if player then
                CustomGameEventManager:Send_ServerToPlayer(player, "MeeponegeroiADHide", {})
            end
        end
    end
end

function modifier_meepo_w_debuff:OnIntervalThink()
    self.parent:MoveToPosition(self.parent:GetAbsOrigin() + RandomVector(300))
end

function modifier_meepo_w_debuff:DeclareFunctions()
    return {MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE}
end

function modifier_meepo_w_debuff:GetModifierMoveSpeed_Absolute()
    return self:GetAbility():GetSpecialValueFor("enemy_movespeed")
end

function modifier_meepo_w_debuff:CheckState()
    return {
        [MODIFIER_STATE_FEARED] = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
    }
end