-- modifier_blessing_capitalist.lua
modifier_blessing_capitalist = class({})

function modifier_blessing_capitalist:IsHidden() return false end
function modifier_blessing_capitalist:IsPurgable() return false end
function modifier_blessing_capitalist:RemoveOnDeath() return false end
function modifier_blessing_capitalist:IsPermanent() return true end
function modifier_blessing_capitalist:GetTexture() return "alchemist_goblins_greed" end

function modifier_blessing_capitalist:OnCreated()
    if IsServer() then
        self:StartIntervalThink(2.0)
    end
end

function modifier_blessing_capitalist:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() or not parent:IsAlive() then return end
    local pID = parent:GetPlayerOwnerID()
    if pID and pID >= 0 then
        local gold = (self:GetStackCount() >= 2) and 50 or 20
        PlayerResource:ModifyGold(pID, gold, false, DOTA_ModifyGold_GameTick)
    end
end

function modifier_blessing_capitalist:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_EVENT_ON_ENTITY_KILLED,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_blessing_capitalist:GetModifierPreAttack_BonusDamage()
    if self:GetStackCount() >= 2 then
        local parent = self:GetParent()
        local pID = parent:GetPlayerOwnerID()
        if pID and pID >= 0 then
            local currentGold = PlayerResource:GetGold(pID) or 0
            local bonus = math.floor(currentGold / 1000) * 15
            return math.min(bonus, 300)
        end
    end
    return 0
end

function modifier_blessing_capitalist:OnEntityKilled(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    local killed = keys.target or keys.unit
    if not killed or killed:IsNull() then return end
    if killed:GetTeamNumber() == parent:GetTeamNumber() then return end

    local pID = parent:GetPlayerOwnerID()
    if not pID or pID < 0 then return end

    local bounty_pct = (self:GetStackCount() >= 2) and 0.75 or 0.35
    local gold_bounty = killed:GetGoldBounty() or 0
    if gold_bounty > 0 then
        local bonus = math.floor(gold_bounty * bounty_pct)
        if bonus > 0 then
            PlayerResource:ModifyGold(pID, bonus, true, DOTA_ModifyGold_CreepKill)
            SendOverheadEventMessage(PlayerResource:GetPlayer(pID), OVERHEAD_ALERT_GOLD, killed, bonus, nil)
        end
    end
end

function modifier_blessing_capitalist:OnTakeDamage(keys)
    if not IsServer() then return end
    if self:GetStackCount() < 2 then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    if keys.damage_category ~= DOTA_DAMAGE_CATEGORY_ATTACK then return end
    local target = keys.unit
    if not target or target:IsNull() or target:GetTeamNumber() == parent:GetTeamNumber() then return end

    local pID = parent:GetPlayerOwnerID()
    if pID and pID >= 0 then
        local currentGold = PlayerResource:GetGold(pID) or 0
        local lifesteal_pct = math.min(math.floor(currentGold / 1000) * 0.01, 0.20)
        if lifesteal_pct > 0 then
            local heal = keys.damage * lifesteal_pct
            parent:Heal(heal, nil)
            local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
            ParticleManager:ReleaseParticleIndex(pfx)
        end
    end
end
