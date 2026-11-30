LinkLuaModifier( "modifier_ability_fort_bm", "abilities/ability_fort_bm.lua", LUA_MODIFIER_MOTION_NONE )

ability_fort_bm = class({})

-- function ability_fort_bm:GetCooldown()
--     return 10
-- end

function ability_fort_bm:Spawn()
    if not IsServer() then return end
    self:SetHidden(true)
    self:SetLevel(1)
    local ents = Entities:FindAllByClassname("npc_dota_fort")
    for _,ent in pairs(ents) do
        if ent:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
            Timers:CreateTimer(FrameTime(),function()
                if not ent:IsInvulnerable() then
                    self:SetHidden(false)
                    CustomGameEventManager:Send_ServerToTeam(self:GetCaster():GetTeamNumber(), "ShowNotification", {
                        icon = "s2r://panorama/images/loadingscreens/default/dota_logo_psd.vtex",
                        text = "Вам доступены дополнительные способности",
                    })
                    local death_direction = self:GetCaster():GetAbsOrigin() - Vector(-6326.87548828125,-5863.78125,0)
                    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 2000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
                    for _,unit in pairs(units) do
                        local direction = (unit:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Normalized()
                        local dist
                        print(math.abs(AngleDiff(VectorToAngles(death_direction).y, VectorToAngles(direction).y)))
                        if math.abs(AngleDiff(VectorToAngles(death_direction).y, VectorToAngles(direction).y)) > 90 then
                            direction = Vector(-5022.01611328125,-4539.025390625,0) - self:GetCaster():GetAbsOrigin()
                            dist = 2700 + (self:GetCaster():GetAbsOrigin() - unit:GetAbsOrigin()):Length2D()
                        else
                            dist = 2700 - (self:GetCaster():GetAbsOrigin() - unit:GetAbsOrigin()):Length2D()
                        end
                        unit:AddNewModifier(self:GetCaster(), self, "modifier_generic_arc_lua",
                        {
                            dir_x = direction.x,
                            dir_y = direction.y,
                            duration = 0.5,
                            distance = dist,
                            height = 150,
                            activity = ACT_DOTA_FLAIL,
                        })
                    end
                    return
                end
                return FrameTime()
            end)
        end
    end
end

function ability_fort_bm:OnSpellStart()
    local ents = Entities:FindAllByClassname("npc_dota_fort")
    for _,ent in pairs(ents) do
        if ent:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
            ent:AddNewModifier(self:GetCaster(), self, "modifier_ability_fort_bm", {duration = 5})
        end
    end
end

modifier_ability_fort_bm = class({})
function modifier_ability_fort_bm:IsHidden() return false end
function modifier_ability_fort_bm:IsDebuff() return false end
function modifier_ability_fort_bm:IsPurgable() return false end
function modifier_ability_fort_bm:IsPurgeException() return false end
function modifier_ability_fort_bm:IsStunDebuff() return false end
function modifier_ability_fort_bm:RemoveOnDeath() return true end
function modifier_ability_fort_bm:DestroyOnExpire() return true end

function modifier_ability_fort_bm:OnCreated()
    if not IsServer() then return end
    local pcf = ParticleManager:CreateParticle("particles/econ/items/spectre/spectre_arcana/spectre_arcana_blademail_v2_2.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    self:AddParticle(pcf, false, false, -1, false, false)
    local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_tailthum_2p_buff.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(pcf, 1, self:GetParent():GetAbsOrigin() + Vector(0,0,100))
    ParticleManager:SetParticleControl(pcf, 2, Vector(self:GetParent():GetModelRadius() * 0.65, self:GetParent():GetModelRadius() * 0.85, 0))
    ParticleManager:SetParticleControl(pcf, 3, Vector(150,150,150))
    self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_ability_fort_bm:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
    }
end

function modifier_ability_fort_bm:GetModifierIncomingDamage_Percentage(data)
    if not IsServer() then return end
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 800, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        local damage_table = {
            victim = unit,
            attacker = self:GetCaster(),
            damage = data.damage / #units,
            damage_type = DAMAGE_TYPE_PURE,
            ability = self:GetAbility(),
        }
        ApplyDamage(damage_table)
    end
    return -1000
end
