LinkLuaModifier( "modifier_ability_sawmill", "abilities/ability_sawmill.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_sawmill_upgrade", "abilities/ability_sawmill.lua", LUA_MODIFIER_MOTION_NONE )

ability_sawmill = class({})

function ability_sawmill:OnUpgrade()
    if self:GetLevel() == 3 then
        for iPlayerID = 0, PlayerResource:GetPlayerCount() -1 do
            local hero = PlayerResource:GetSelectedHeroEntity(iPlayerID)
            if hero then
                Timers:CreateTimer(FrameTime(),function()
                    if not hero:IsAlive() then
                        return FrameTime()
                    end
                    hero:AddNewModifier(self:GetCaster(), nil, "modifier_sawmill_upgrade", {})
                end)
            end
        end
    end
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_sawmill:OnProjectileThink_ExtraData(vLocation, ExtraData)
    if ExtraData.type ~= "saw" then
        return
    end
    local trees = GridNav:GetAllTreesAroundPoint(vLocation, 200, true)
    for _,tree in pairs(trees) do
        local r = RandomInt(1, 2)
        if self:GetLevel() >=3 then
            r = RandomInt(2, 4)
        end
        ProjectileManager:CreateTrackingProjectile({
            Ability = self,
            EffectName = "particles/units/heroes/hero_tiny/tiny_tree_proj.vpcf",
            Target = self:GetCaster(),
            -- Source = tree,
            vSourceLoc = tree:GetAbsOrigin(),
            bDodgeable = false,
            bProvidesVision = false,
            iMoveSpeed = 800,
            ExtraData = {
                type = "tree",
                tree_bonus = r * (self:GetLevel() + 1)
            }
        })
        tree:CutDown(self:GetCaster():GetTeamNumber())
    end
end

function ability_sawmill:OnProjectileHit_ExtraData(hTarget, vLocation, ExtraData)
    if ExtraData and ExtraData.type == "tree" then
        MeepoBossMode.TeamResources[self:GetCaster():GetTeamNumber()]["wood"] = min(999,MeepoBossMode.TeamResources[self:GetCaster():GetTeamNumber()]["wood"] + ExtraData.tree_bonus)
        CustomNetTables:SetTableValue("teams_resouces", tostring(self:GetCaster():GetTeamNumber()), MeepoBossMode.TeamResources[self:GetCaster():GetTeamNumber()])
    end
    if not hTarget then
        
    end
end

function ability_sawmill:GetIntrinsicModifierName()
	return "modifier_ability_sawmill"
end

modifier_ability_sawmill = class({})
function modifier_ability_sawmill:IsHidden() return true end
function modifier_ability_sawmill:IsDebuff() return false end
function modifier_ability_sawmill:IsPurgable() return false end
function modifier_ability_sawmill:IsPurgeException() return false end
function modifier_ability_sawmill:IsStunDebuff() return false end
function modifier_ability_sawmill:RemoveOnDeath() return true end
function modifier_ability_sawmill:DestroyOnExpire() return false end

function modifier_ability_sawmill:OnCreated()
    if not IsServer() then return end
    self:GetParent():StartGesture(ACT_DOTA_IDLE)
    self.think = 0
    self.lvl2_thik_last = -1
    self.range = {1000, 1300, 1600}
    self:StartIntervalThink(12)
end

function modifier_ability_sawmill:OnRefresh()
    if not IsServer() then return end
    if self:GetAbility():GetLevel() == 3 then
        self:StartIntervalThink(6)
    end
end

function modifier_ability_sawmill:OnIntervalThink()
    self.think = self.think and self.think + 10 or 0
    local rv = RandomVector(1) * 2000
    rv.z = 0
    ProjectileManager:CreateLinearProjectile({
        Ability = self:GetAbility(),
        EffectName = "particles/econ/items/timbersaw/timbersaw_ti9/timbersaw_ti9_chakram.vpcf",
        vSpawnOrigin = self:GetParent():GetAbsOrigin(),
        fDistance = self.range[self:GetAbility():GetLevel()],
        fStartRadius = 200,
        fEndRadius = 200,
        Source = self:GetParent(),
        bHasFrontalCone = false,
        bReplaceExisting = false,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_NONE,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
        iUnitTargetType = DOTA_UNIT_TARGET_ALL,
        fExpireTime = GameRules:GetGameTime() + 10.0,
        bDeleteOnHit = false,
        vVelocity = rv,
        bProvidesVision = true,
        iVisionRadius = 100,
        iVisionTeamNumber = self:GetCaster():GetTeamNumber(),
        ExtraData = {
            type = "saw"
        }
    })
    if self:GetAbility():GetLevel() >= 2 then
        if self.lvl2_thik_last == -1 then
            self.lvl2_thik_last = self.think
            return
        end
        if (self.think - self.lvl2_thik_last >= 180) then
            self.lvl2_thik_last = self.think
            local trees = GridNav:GetAllTreesAroundPoint(self:GetParent():GetAbsOrigin(), 2500, true)
            for _,tree in pairs(trees) do
                local r = RandomInt(1, 3)
                if self:GetAbility():GetLevel() >=3 then
                    r = RandomInt(4, 6)
                end
                MeepoBossMode.TeamResources[self:GetCaster():GetTeamNumber()]["wood"] = min(999,MeepoBossMode.TeamResources[self:GetCaster():GetTeamNumber()]["wood"] + r)
                tree:CutDownRegrowAfter(5, self:GetCaster():GetTeamNumber())
            end
            local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_shredder/shredder_whirling_death_2.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
            ParticleManager:ReleaseParticleIndex(pcf)
        end
    end
end

modifier_sawmill_upgrade = class({})
function modifier_sawmill_upgrade:IsHidden() return false end
function modifier_sawmill_upgrade:IsDebuff() return false end
function modifier_sawmill_upgrade:IsPurgable() return false end
function modifier_sawmill_upgrade:IsPurgeException() return false end
function modifier_sawmill_upgrade:IsStunDebuff() return false end
function modifier_sawmill_upgrade:RemoveOnDeath() return false end
function modifier_sawmill_upgrade:DestroyOnExpire() return false end