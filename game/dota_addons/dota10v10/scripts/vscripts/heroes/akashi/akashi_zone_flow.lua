LinkLuaModifier("modifier_akashi_zone_flow_active", "heroes/akashi/akashi_zone_flow.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_akashi_zone_flow_condition", "heroes/akashi/akashi_zone_flow.lua", LUA_MODIFIER_MOTION_NONE)

akashi_zone_flow = class({})

function akashi_zone_flow:Precache(context)
    PrecacheResource("particle", "particles/econ/items/spectre/spectre_arcana/spectre_arcana_v2_desolate_debuff.vpcf", context)
    PrecacheResource("particle", "particles/econ/items/bloodseeker/bloodseeker_eztzhok_weapon/bloodseeker_bloodrage_ground_eztzhok_arc.vpcf", context)
end

function akashi_zone_flow:OnOwnerSpawned()
    if IsServer() then
        if self:GetLevel() < 1 then self:SetLevel(1) end
    end
end

function akashi_zone_flow:OnHeroCalculateStatBonus()
    if IsServer() then
        if self:GetLevel() < 1 then self:SetLevel(1) end
    end
end

function akashi_zone_flow:GetIntrinsicModifierName()
    return "modifier_akashi_zone_flow_condition"
end

function akashi_zone_flow:CastFilterResult()
    local caster = self:GetCaster()
    local condition_modifier = caster:FindModifierByName("modifier_akashi_zone_flow_condition")
    
    if condition_modifier and condition_modifier:GetStackCount() == 0 then
        return UF_FAIL_CUSTOM
    end
    
    return UF_SUCCESS
end

function akashi_zone_flow:GetCustomCastError()
    return "Вы еще не чувствуете вкуса поражения!"
end

function akashi_zone_flow:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    
    local talent = caster:FindAbilityByName("special_bonus_unique_akashi_7")
    if talent and talent:GetLevel() > 0 then
        local bonus_duration = talent:GetSpecialValueFor("value")
        if bonus_duration == 0 then bonus_duration = 5 end
        duration = duration + bonus_duration
    end
    
    caster:EmitSound("Hero_FacelessVoid.Chronosphere")
    
    caster:AddNewModifier(caster, self, "modifier_akashi_zone_flow_active", { duration = duration })
    
    if not caster:HasModifier("modifier_akashi_second_personality") then
        local allies = FindUnitsInRadius(
            caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, 900,
            DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO,
            DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS, FIND_ANY_ORDER, false
        )
        
        local has_scepter = caster:HasScepter()
        
        for _, ally in pairs(allies) do
            if ally ~= caster then
                local unit_name = ally:GetUnitName()
                
                if unit_name == "npc_dota_hero_aomine" then
                    if has_scepter then
                        ally:AddNewModifier(caster, self, "modifier_aomine_the_zone_active", { duration = duration })
                    end
                elseif unit_name == "npc_dota_hero_murasakibara" then
                    if has_scepter then
                        ally:AddNewModifier(caster, self, "modifier_zone_flow", { duration = duration })
                    end
                elseif unit_name == "npc_dota_hero_midorima" then
                    if has_scepter then
                        ally:AddNewModifier(caster, self, "modifier_midorima_zone", { duration = duration })
                    end
                else
                    ally:AddNewModifier(caster, self, "modifier_akashi_zone_flow_active", { duration = duration })
                end
            end
        end
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР ПРОВЕРКИ УСЛОВИЙ (Скрытый)
--------------------------------------------------------------------------------
modifier_akashi_zone_flow_condition = class({})

function modifier_akashi_zone_flow_condition:IsHidden() return true end
function modifier_akashi_zone_flow_condition:IsPurgable() return false end
function modifier_akashi_zone_flow_condition:RemoveOnDeath() return false end

function modifier_akashi_zone_flow_condition:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(1.0)
end

function modifier_akashi_zone_flow_condition:OnIntervalThink()
    if not IsServer() then return end
    
    local caster = self:GetParent()
    local ally_team = caster:GetTeamNumber()
    local enemy_team = (ally_team == DOTA_TEAM_GOODGUYS) and DOTA_TEAM_BADGUYS or DOTA_TEAM_GOODGUYS
    
    local ally_kills = PlayerResource:GetTeamKills(ally_team)
    local enemy_kills = PlayerResource:GetTeamKills(enemy_team)
    local kill_deficit = (enemy_kills - ally_kills) >= 10
    
    local ally_gold = 0
    local enemy_gold = 0
    
    for i = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        if PlayerResource:IsValidPlayerID(i) then
            local p_team = PlayerResource:GetTeam(i)
            local gold = PlayerResource:GetTotalEarnedGold(i)
            
            if p_team == ally_team then
                ally_gold = ally_gold + gold
            elseif p_team == enemy_team then
                enemy_gold = enemy_gold + gold
            end
        end
    end
    
    local gold_deficit = false
    if enemy_gold > 0 and ally_gold <= (enemy_gold * 0.85) then
        gold_deficit = true
    end
    
    local towers = Entities:FindAllByClassname("npc_dota_tower")
    local ally_towers = 0
    local enemy_towers = 0
    
    for _, tower in pairs(towers) do
        if tower:IsAlive() then
            if tower:GetTeamNumber() == ally_team then
                ally_towers = ally_towers + 1
            elseif tower:GetTeamNumber() == enemy_team then
                enemy_towers = enemy_towers + 1
            end
        end
    end
    
    local tower_deficit = (enemy_towers - ally_towers) >= 3
    
    if kill_deficit or gold_deficit or tower_deficit then
        self:SetStackCount(1)
    else
        self:SetStackCount(0)
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР "ПОТОК" (Для Акаши и обычных союзников)
--------------------------------------------------------------------------------
modifier_akashi_zone_flow_active = class({})

function modifier_akashi_zone_flow_active:IsAura() return true end
function modifier_akashi_zone_flow_active:GetModifierAura() return "modifier_truesight" end
function modifier_akashi_zone_flow_active:GetAuraRadius() return 300 end
function modifier_akashi_zone_flow_active:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_akashi_zone_flow_active:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_OTHER end
function modifier_akashi_zone_flow_active:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE end

function modifier_akashi_zone_flow_active:DeclareFunctions()
    return { 
        MODIFIER_PROPERTY_MOVESPEED_BASE_OVERRIDE,
        MODIFIER_PROPERTY_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE_MIN,
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_AVOID_DAMAGE,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_BONUS_DAY_VISION,
        MODIFIER_PROPERTY_BONUS_NIGHT_VISION
    }
end

function modifier_akashi_zone_flow_active:GetModifierMoveSpeedOverride() return 550 end
function modifier_akashi_zone_flow_active:GetModifierMoveSpeed_Limit() return 9999999 end
function modifier_akashi_zone_flow_active:GetModifierMoveSpeed_AbsoluteMin() return 550 end
function modifier_akashi_zone_flow_active:GetModifierIgnoreMovespeedLimit() return 1 end

function modifier_akashi_zone_flow_active:GetModifierAvoidDamage(params)
    if not IsServer() then return 0 end
    if RollPercentage(25) then
        return 1
    end
    return 0
end

function modifier_akashi_zone_flow_active:GetModifierStatusResistanceStacking() return 15 end
function modifier_akashi_zone_flow_active:GetModifierTotalDamageOutgoing_Percentage() return 10 end
function modifier_akashi_zone_flow_active:GetBonusDayVision() return 600 end
function modifier_akashi_zone_flow_active:GetBonusNightVision() return 600 end

function modifier_akashi_zone_flow_active:OnCreated()
    if not IsServer() then return end
    local parent = self:GetParent()

    -- Красный вихревой поток вокруг модельки (Аркана Спектры)
    self.pfx_spectre = ParticleManager:CreateParticle(
        "particles/econ/items/spectre/spectre_arcana/spectre_arcana_v2_desolate_debuff.vpcf",
        PATTACH_ABSORIGIN_FOLLOW,
        parent
    )
    ParticleManager:SetParticleControlEnt(self.pfx_spectre, 0, parent, PATTACH_ABSORIGIN_FOLLOW, nil, parent:GetAbsOrigin(), true)

    -- Красная дуговая аура на земле (Оружие Бладсикера)
    self.pfx_bs_arc = ParticleManager:CreateParticle(
        "particles/econ/items/bloodseeker/bloodseeker_eztzhok_weapon/bloodseeker_bloodrage_ground_eztzhok_arc.vpcf",
        PATTACH_ABSORIGIN_FOLLOW,
        parent
    )
    ParticleManager:SetParticleControlEnt(self.pfx_bs_arc, 0, parent, PATTACH_ABSORIGIN_FOLLOW, nil, parent:GetAbsOrigin(), true)
end

function modifier_akashi_zone_flow_active:OnDestroy()
    if not IsServer() then return end

    if self.pfx_spectre then
        ParticleManager:DestroyParticle(self.pfx_spectre, false)
        ParticleManager:ReleaseParticleIndex(self.pfx_spectre)
    end

    if self.pfx_bs_arc then
        ParticleManager:DestroyParticle(self.pfx_bs_arc, false)
        ParticleManager:ReleaseParticleIndex(self.pfx_bs_arc)
    end
end