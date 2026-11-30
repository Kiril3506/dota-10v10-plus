LinkLuaModifier( "modifier_birzha_stunned", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )

LinkLuaModifier("modifier_pucci_time_acceleration_thinker", "abilities/heroes/pucci", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pucci_time_acceleration_debuff", "abilities/heroes/pucci", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pucci_time_acceleration", "abilities/heroes/pucci", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pucci_time_acceleration_scepter_aura", "abilities/heroes/pucci", LUA_MODIFIER_MOTION_NONE)

pucci_time_acceleration = class({})

function pucci_time_acceleration:Precache(context)
    PrecacheResource("model", "models/update_heroes/pucci/pucci.vmdl", context)
    local particle_list = 
    {
        "particles/pucci/time_exelec.vpcf",
        "particles/pucci/erace_disk_loadout.vpcf",
        "particles/generic_gameplay/generic_silenced.vpcf",
        "particles/pucci/c_moon_shield.vpcf",
        "particles/pucci/c_moon_knockback.vpcf",
        "particles/econ/items/dazzle/dazzle_ti6_gold/dazzle_ti6_shallow_grave_gold.vpcf",
        "particles/pucci/ultimate.vpcf",
        "particles/pucci/capture_point_ring.vpcf",
        "particles/pucci/capture_point_ring_capturing.vpcf",
        "particles/pucci/capture_point_ring_clock.vpcf",
    }
    for _, particle_name in pairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function pucci_time_acceleration:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level ) + (self:GetCaster().FindTalentValue and self:GetCaster():FindTalentValue("special_bonus_birzha_pucci_3") or 0)
end

function pucci_time_acceleration:OnUpgrade()
    local mod = self:GetCaster():FindModifierByName("modifier_pucci_restart_world")
    if mod then
        if mod:GetStackCount() < 2 then
            self:SetActivated(false)
        end
    else
        self:SetActivated(false)
    end
end

function pucci_time_acceleration:OnSpellStart()
    if not IsServer() then return end
    local duration = self:GetSpecialValueFor("duration")
    if not duration or duration <= 0 then
        duration = 12
    end

    local increase = 1
     
    local mod = self:GetCaster():FindModifierByName("modifier_pucci_restart_world")
    if mod then
        if mod:GetStackCount() >= 10 then
            increase = 2.2
        elseif mod:GetStackCount() >= 5 then
            increase = 1.8
        elseif mod:GetStackCount() >= 2 then
            increase = 1.4
        end
    end

    if increase == 1 then
        increase = 1.4
    end

    self:SetActivated(false)
    self:EndCooldown()

    EmitGlobalSound("pucci_word_timescale")

    local ability = self
    Convars:SetFloat("host_timescale", increase)

    local effDuration = duration * increase

    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_pucci_time_acceleration", {duration = effDuration})

    if self:GetCaster():HasTalent("special_bonus_birzha_pucci_4") then
        CreateModifierThinker( self:GetCaster(), self, "modifier_pucci_time_acceleration_thinker", {duration = effDuration}, Vector(0,0,0), self:GetCaster():GetTeamNumber(), false )
    end

    if self:GetCaster():HasScepter() then
        if BirzhaGameMode and BirzhaGameMode.PucciSetTime then
            BirzhaGameMode:PucciSetTime(true)
        end
    end

    Timers:CreateTimer({
        useGameTime = false,
        endTime = duration,
        callback = function()
            local buff = ability:GetCaster():FindModifierByName("modifier_pucci_time_acceleration")
            if buff then
                buff:Destroy()
            else
                Convars:SetFloat("host_timescale", 1)
                if BirzhaGameMode and BirzhaGameMode.PucciSetTime then
                    BirzhaGameMode:PucciSetTime(false)
                end
                ability:SetActivated(true)
                ability:UseResources(false, false, false, true)
            end
            return nil
        end
    })
end

modifier_pucci_time_acceleration = class({})
function modifier_pucci_time_acceleration:IsHidden() return false end
function modifier_pucci_time_acceleration:IsPurgable() return false end
function modifier_pucci_time_acceleration:IsPurgeException() return false end
function modifier_pucci_time_acceleration:RemoveOnDeath() return false end
function modifier_pucci_time_acceleration:GetTexture() return "pucci/time_acceleration" end

function modifier_pucci_time_acceleration:IsAura()
    local caster = self:GetCaster()
    return caster and caster:HasScepter()
end
function modifier_pucci_time_acceleration:GetModifierAura()
    return "modifier_pucci_time_acceleration_scepter_aura"
end
function modifier_pucci_time_acceleration:GetAuraRadius()
    return 900
end
function modifier_pucci_time_acceleration:GetAuraDuration()
    return 0.5
end
function modifier_pucci_time_acceleration:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end
function modifier_pucci_time_acceleration:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_pucci_time_acceleration:OnCreated(kv)
    if not IsServer() then return end
    local caster = self:GetCaster()
    local particle = ParticleManager:CreateParticle("particles/pucci/time_exelec.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(particle, 0, caster:GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(300, 300, 300))
    self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_pucci_time_acceleration:OnDestroy()
    if not IsServer() then return end
    Convars:SetFloat("host_timescale", 1)
    if BirzhaGameMode and BirzhaGameMode.PucciSetTime then
        BirzhaGameMode:PucciSetTime(false)
    end
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        ability:SetActivated(true)
        ability:UseResources(false, false, false, true)
    end
end

function modifier_pucci_time_acceleration:CheckState()
    local state = {
        [MODIFIER_STATE_UNSLOWABLE] = true,
    }
    local caster = self:GetCaster()
    if caster and caster:HasScepter() then
        state[MODIFIER_STATE_FLYING] = true
        state[MODIFIER_STATE_NO_UNIT_COLLISION] = true
    end
    return state
end

function modifier_pucci_time_acceleration:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PURE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_pucci_time_acceleration:GetModifierMoveSpeedBonus_Percentage()
    local bonus = 100
    if self:GetAbility() then
        bonus = self:GetAbility():GetSpecialValueFor("movespeed")
    end
    local caster = self:GetCaster()
    if caster and caster:HasScepter() then
        bonus = bonus + 50
    end
    return bonus
end

function modifier_pucci_time_acceleration:GetModifierIgnoreMovespeedLimit()
    local caster = self:GetCaster()
    if caster and caster:HasScepter() then
        return 1
    end
    return 0
end

function modifier_pucci_time_acceleration:GetModifierMoveSpeed_Limit()
    local caster = self:GetCaster()
    if caster and caster:HasScepter() then
        return 1500
    end
    return 550
end

function modifier_pucci_time_acceleration:GetModifierAttackSpeedBonus_Constant()
    local caster = self:GetCaster()
    if caster and caster:HasScepter() then
        return 150
    end
    return 0
end

function modifier_pucci_time_acceleration:GetModifierProcAttack_BonusDamage_Pure(params)
    if not IsServer() then return 0 end
    local caster = self:GetCaster()
    if caster and caster:HasScepter() and params.attacker == caster and params.target and params.target:GetTeamNumber() ~= caster:GetTeamNumber() then
        local ms = caster:GetIdealSpeed()
        local pct = 0.15
        if not params.target:IsHero() then
            pct = 0.08
        end
        local dmg = math.floor(ms * pct)
        return dmg
    end
    return 0
end

function modifier_pucci_time_acceleration:OnAttackLanded(params)
    if not IsServer() then return end
    local caster = self:GetCaster()
    if caster and caster:HasScepter() and params.attacker == caster and params.target and params.target:GetTeamNumber() ~= caster:GetTeamNumber() then
        if params.target:IsHero() then
            local cd_reduction = 0.5
            local ab1 = caster:FindAbilityByName("pucci_erace_disk")
            if ab1 and not ab1:IsCooldownReady() then
                local rem = ab1:GetCooldownTimeRemaining()
                ab1:EndCooldown()
                if rem > cd_reduction then
                    ab1:StartCooldown(rem - cd_reduction)
                end
            end
            local ab2 = caster:FindAbilityByName("pucci_cmoon")
            if ab2 and not ab2:IsCooldownReady() then
                local rem = ab2:GetCooldownTimeRemaining()
                ab2:EndCooldown()
                if rem > cd_reduction then
                    ab2:StartCooldown(rem - cd_reduction)
                end
            end
        end
    end
end

modifier_pucci_time_acceleration_scepter_aura = class({})
function modifier_pucci_time_acceleration_scepter_aura:IsHidden() return false end
function modifier_pucci_time_acceleration_scepter_aura:IsDebuff() return true end
function modifier_pucci_time_acceleration_scepter_aura:IsPurgable() return false end
function modifier_pucci_time_acceleration_scepter_aura:GetTexture() return "pucci/time_acceleration" end

function modifier_pucci_time_acceleration_scepter_aura:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
    }
end

function modifier_pucci_time_acceleration_scepter_aura:GetModifierMoveSpeedBonus_Percentage()
    return -15
end

function modifier_pucci_time_acceleration_scepter_aura:GetModifierHPRegenAmplify_Percentage()
    return -35
end

function modifier_pucci_time_acceleration_scepter_aura:GetModifierHealAmplify_PercentageTarget()
    return -35
end

modifier_pucci_time_acceleration_thinker = class({})

function modifier_pucci_time_acceleration_thinker:IsAura()
    return true
end

function modifier_pucci_time_acceleration_thinker:GetModifierAura()
    return "modifier_pucci_time_acceleration_debuff"
end

function modifier_pucci_time_acceleration_thinker:GetAuraRadius()
    return -1
end

function modifier_pucci_time_acceleration_thinker:GetAuraDuration()
    return 0.1
end

function modifier_pucci_time_acceleration_thinker:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_pucci_time_acceleration_thinker:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

modifier_pucci_time_acceleration_debuff = class({})

function modifier_pucci_time_acceleration_debuff:IsHidden() return true end

function modifier_pucci_time_acceleration_debuff:OnCreated()
    local ability = self:GetAbility()
    local caster = self:GetCaster()
    local pct = 0
    if ability then
        pct = ability:GetSpecialValueFor("vision_reduce_pct")
    end
    if (not pct or pct == 0) and caster and caster.FindTalentValue then
        pct = caster:FindTalentValue("special_bonus_birzha_pucci_4")
    end
    if not pct or pct == 0 then pct = 70 end

    self.vision_day = -1 * (self:GetParent():GetDayTimeVisionRange() / 100 * pct)
    self.vision_night = -1 * (self:GetParent():GetNightTimeVisionRange() / 100 * pct)
end

function modifier_pucci_time_acceleration_debuff:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_BONUS_DAY_VISION,
        MODIFIER_PROPERTY_BONUS_NIGHT_VISION,
    }
    return funcs
end

function modifier_pucci_time_acceleration_debuff:GetBonusDayVision( params )
    return self.vision_day
end

function modifier_pucci_time_acceleration_debuff:GetBonusNightVision( params )
    return self.vision_night
end

LinkLuaModifier("modifier_pucci_erace_disk", "abilities/heroes/pucci", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pucci_erace_disk_visual", "abilities/heroes/pucci", LUA_MODIFIER_MOTION_NONE)

pucci_erace_disk = class({})

function pucci_erace_disk:GetIntrinsicModifierName()
    return "modifier_pucci_erace_disk_visual"
end

function pucci_erace_disk:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function pucci_erace_disk:OnSpellStart()
    if not IsServer() then return end

    local target = self:GetCursorTarget()

    local base_duration = self:GetSpecialValueFor("duration")

    local base_dmg_heal =  self:GetSpecialValueFor("damage_heal")

    local max_duration = self:GetSpecialValueFor("max_duration")

    local bonus_duration = self:GetSpecialValueFor("duration_per_use")

    local current_duration = base_duration

    if target:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
        if target:TriggerSpellAbsorb(self) then return end
    end

    self:GetCaster():EmitSound("pucci_erase_disk")

    local modifier_pucci_erace_disk_visual = self:GetCaster():FindModifierByName("modifier_pucci_erace_disk_visual")
    if modifier_pucci_erace_disk_visual then
        current_duration = current_duration + (bonus_duration * modifier_pucci_erace_disk_visual:GetStackCount())
        if not self:GetCaster():HasTalent("special_bonus_birzha_pucci_6") then
            if modifier_pucci_erace_disk_visual:GetStackCount() < 12 then
                modifier_pucci_erace_disk_visual:IncrementStackCount()
            end
        else
            if modifier_pucci_erace_disk_visual:GetStackCount() < 16 then
                modifier_pucci_erace_disk_visual:IncrementStackCount()
            end
        end
    end

    if target:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
        target:Heal(base_dmg_heal, self)
        target:GiveMana(base_dmg_heal)
    else
        ApplyDamage({victim = target, attacker = self:GetCaster(), damage = base_dmg_heal, damage_type = self:GetAbilityDamageType(), ability = self})
        target:AddNewModifier(self:GetCaster(), self, "modifier_pucci_erace_disk", {duration = current_duration * (1-target:GetStatusResistance())})
    end

    local particle = ParticleManager:CreateParticle("particles/pucci/erace_disk_loadout.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControl(particle, 0, target:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle)

    local ability_pucci = self:GetCaster():FindAbilityByName("pucci_restart_world")
    if ability_pucci and ability_pucci:GetLevel() > 0 and ability_pucci.current_quest then
        if ability_pucci.current_quest[4] == false and ability_pucci.current_quest[1] == "pucci_quest_use_erase_disk" then
            ability_pucci.current_quest[2] = ability_pucci.current_quest[2] + 1
            local Player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerID())
            if Player then
                CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_progress", {min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
            end
            if ability_pucci.current_quest[2] >= ability_pucci.current_quest[3] then
                ability_pucci.current_quest[4] = true
                ability_pucci.word_count = (ability_pucci.word_count or 0) + 1
                ability_pucci:UpdateWordCharges()
                local map_quests = ability_pucci.quests[GetMapName()] or ability_pucci.quests["birzhamemov_5v5"] or ability_pucci.quests["birzhamemov_solo"]
                ability_pucci.current_quest = map_quests["pucci_quest_use_abakan"]
                if Player then
                    CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = ability_pucci.current_quest[1], min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                end
            end
        end
    end
end

modifier_pucci_erace_disk = class({})

function modifier_pucci_erace_disk:CheckState()
    local state = 
    {
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_MUTED] = true,
    }
    return state
end

function modifier_pucci_erace_disk:GetEffectName() return "particles/generic_gameplay/generic_silenced.vpcf" end
function modifier_pucci_erace_disk:GetEffectAttachType() return PATTACH_OVERHEAD_FOLLOW end

modifier_pucci_erace_disk_visual = class({})

function modifier_pucci_erace_disk_visual:IsHidden() return self:GetStackCount() == 0 end
function modifier_pucci_erace_disk_visual:IsPurgable() return false end

LinkLuaModifier("modifier_generic_knockback_lua", "modifiers/modifier_generic_knockback_lua.lua", LUA_MODIFIER_MOTION_BOTH )
LinkLuaModifier("modifier_pucci_cmoon", "abilities/heroes/pucci", LUA_MODIFIER_MOTION_NONE)

pucci_cmoon = class({})

function pucci_cmoon:GetBehavior()
    local behavior = DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IMMEDIATE
    return behavior
end

function pucci_cmoon:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    if caster and caster.FindTalentValue then
        duration = duration + caster:FindTalentValue("special_bonus_birzha_pucci_1")
    end
    self:GetCaster():EmitSound("pucci_word_cmoon")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_pucci_cmoon", {duration = duration})
end

modifier_pucci_cmoon = class({})

function modifier_pucci_cmoon:IsPurgable() return false end

function modifier_pucci_cmoon:OnCreated()
    self.attackers_list = {}
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/pucci/c_moon_shield.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(particle, 0, self:GetCaster():GetAbsOrigin())
    self:AddParticle( particle, false, false, -1, false, false )
end

function modifier_pucci_cmoon:OnDestroy()
    if not IsServer() then return end
    local radius = self:GetAbility():GetSpecialValueFor("radius")

    local flag = 0
    if self:GetCaster():HasTalent("special_bonus_birzha_pucci_7") then
        flag = DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
    end
    
    local units = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, flag, FIND_ANY_ORDER, false )

    local particle = ParticleManager:CreateParticle("particles/pucci/c_moon_knockback.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(particle, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector( radius, radius, radius))

    for _,unit in pairs(units) do
        if not unit:IsMagicImmune() or self:GetCaster():HasTalent("special_bonus_birzha_pucci_7") then
            local distance = self:GetAbility():GetSpecialValueFor("movespeed_range") * self:GetCaster():GetIdealSpeed()
            local direction = (unit:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Normalized()
            unit:AddNewModifier( self:GetCaster(), self:GetAbility(), "modifier_generic_knockback_lua", { duration = 0.5, distance = distance, height = 200, direction_x = direction.x, direction_y = direction.y, IsStun = true})
        end
    end
end

function modifier_pucci_cmoon:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_TOTAL_CONSTANT_BLOCK
    }
    return funcs
end

function modifier_pucci_cmoon:GetModifierTotal_ConstantBlock(kv)
    if IsServer() then
        local target                    = self:GetParent()
        if kv.damage > 0 and bit.band(kv.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) ~= DOTA_DAMAGE_FLAG_HPLOSS and bit.band(kv.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= DOTA_DAMAGE_FLAG_REFLECTION then
            if not self.attackers_list[ kv.attacker:entindex() ] then
                
                local damageTable = 
                {
                    victim          = kv.attacker,
                    damage          = kv.original_damage * (self:GetAbility():GetSpecialValueFor("return_damage") / 100 ),
                    damage_type     = kv.damage_type,
                    damage_flags    = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
                    attacker        = self:GetParent(),
                    ability         = self:GetAbility()
                }

                if not kv.attacker:IsMagicImmune() or self:GetCaster():HasTalent("special_bonus_birzha_pucci_7") then
                    ApplyDamage(damageTable)
                    kv.attacker:AddNewModifier( self:GetCaster(), self:GetAbility(), "modifier_birzha_stunned", {duration = self:GetAbility():GetSpecialValueFor("stun_duration")} )
                end

                self.attackers_list[ kv.attacker:entindex() ] = kv.attacker

                local ability_pucci = self:GetCaster():FindAbilityByName("pucci_restart_world")
                if ability_pucci and ability_pucci:GetLevel() > 0 and ability_pucci.current_quest then
                    if ability_pucci.current_quest[4] == false and ability_pucci.current_quest[1] == "pucci_quest_use_cmoon" then
                        ability_pucci.current_quest[2] = ability_pucci.current_quest[2] + 1
                        local Player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerID())
                        if Player then
                            CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_progress", {min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                        end
                        if ability_pucci.current_quest[2] >= ability_pucci.current_quest[3] then
                            ability_pucci.current_quest[4] = true
                            ability_pucci.word_count = (ability_pucci.word_count or 0) + 1
                            ability_pucci:UpdateWordCharges()
                            local map_quests = ability_pucci.quests[GetMapName()] or ability_pucci.quests["birzhamemov_5v5"] or ability_pucci.quests["birzhamemov_solo"]
                            ability_pucci.current_quest = map_quests["pucci_quest_respawn"]
                            if Player then
                                CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = ability_pucci.current_quest[1], min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                            end
                        end
                    end
                end

                return kv.damage
            end
        end
    end
end

LinkLuaModifier("modifier_pucci_passive_wave", "abilities/heroes/pucci", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pucci_passive_wave_immortality", "abilities/heroes/pucci", LUA_MODIFIER_MOTION_NONE)

pucci_passive_wave = class({})

function pucci_passive_wave:GetIntrinsicModifierName()
    return "modifier_pucci_passive_wave"
end

function pucci_passive_wave:GetCooldown(level)
    local cd = self.BaseClass.GetCooldown( self, level )
    local caster = self:GetCaster()
    if caster and caster.FindTalentValue then
        cd = cd + caster:FindTalentValue("special_bonus_birzha_pucci_8")
    end
    return math.max(5, cd)
end

modifier_pucci_passive_wave = class({})

function modifier_pucci_passive_wave:IsHidden() return self:GetStackCount() == 0 end
function modifier_pucci_passive_wave:IsPurgable() return false end

function modifier_pucci_passive_wave:OnCreated()
    if not IsServer() then return end
    self:SetStackCount(0)
    self.damage_count = 0
end

function modifier_pucci_passive_wave:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_TOOLTIP,
        MODIFIER_PROPERTY_MIN_HEALTH
    }
    return funcs
end

function modifier_pucci_passive_wave:OnTooltip()
    return self.damage_count
end

function modifier_pucci_passive_wave:OnTakeDamage( params )
    local max_stacks = self:GetAbility():GetSpecialValueFor("damage_need")
    local caster = self:GetCaster()
    if caster and caster.FindTalentValue then
        max_stacks = max_stacks + caster:FindTalentValue("special_bonus_birzha_pucci_5")
    end
    if max_stacks < 1000 then max_stacks = 1000 end
    if not IsServer() then return end

    if params.unit == self:GetParent() and params.attacker ~= self:GetParent() then
        if params.attacker:GetUnitName() ~= "dota_fountain" then
            if self:GetParent():HasModifier("modifier_pucci_passive_wave_immortality") then return end
            if params.attacker:IsBoss() then return end
            if self:GetParent():IsIllusion() then return end
            if not self:GetParent():IsAlive() then return end
            if self.damage_count > max_stacks then
                self:IncrementStackCount()
                self.damage_count = 0
                return
            end
            if self.damage_count <= max_stacks then
                self.damage_count = self.damage_count + params.damage
                self:OnTooltip()
            end
        end
        if self:GetParent():GetHealth() > 1 then return end
        if self:GetStackCount() <= 0 then return end
        if not self:GetAbility():IsFullyCastable() then return end
        if not self:GetCaster():HasShard() then
            if self:GetParent():PassivesDisabled() then return end
        end
        self:GetAbility():UseResources(false, false, false, true)
        self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_pucci_passive_wave_immortality", {duration = self:GetAbility():GetSpecialValueFor("duration")})
        self:DecrementStackCount()
    end
end

function modifier_pucci_passive_wave:GetMinHealth()
    if not self:GetCaster():HasShard() then
        if self:GetParent():PassivesDisabled() then return end
    end
    if not self:GetAbility():IsFullyCastable() then return end
    if self:GetStackCount() <= 0 then return end
    return 1
end

modifier_pucci_passive_wave_immortality = class({})

function modifier_pucci_passive_wave_immortality:OnCreated()
    if not IsServer() then return end
    self:GetCaster():EmitSound("pucci_word_passive")
    if self:GetCaster():HasTalent("special_bonus_birzha_pucci_2") then
        self:GetCaster():Purge(false, true, false, true, true)
    end
    local ability_pucci = self:GetCaster():FindAbilityByName("pucci_restart_world")
    if ability_pucci and ability_pucci:GetLevel() > 0 and ability_pucci.current_quest then
        if ability_pucci.current_quest[4] == false and ability_pucci.current_quest[1] == "pucci_quest_wave" then
            ability_pucci.current_quest[2] = ability_pucci.current_quest[2] + 1
            local Player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerID())
            if Player then
                CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_progress", {min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
            end
            if ability_pucci.current_quest[2] >= ability_pucci.current_quest[3] then
                ability_pucci.current_quest[4] = true
                ability_pucci.word_count = (ability_pucci.word_count or 0) + 1
                ability_pucci:UpdateWordCharges()
                local map_quests = ability_pucci.quests[GetMapName()] or ability_pucci.quests["birzhamemov_5v5"] or ability_pucci.quests["birzhamemov_solo"]
                ability_pucci.current_quest = map_quests["pucci_quest_damage"]
                if Player then
                    CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = ability_pucci.current_quest[1], min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                end
            end
        end
    end
end

function modifier_pucci_passive_wave_immortality:OnDestroy()
    if not IsServer() then return end
    if self:GetCaster():HasTalent("special_bonus_birzha_pucci_2") then
        self:GetCaster():Purge(false, true, false, true, true)
    end
    self:GetParent():Heal(500000, self:GetAbility())
    self:GetParent():GiveMana(500000)
end

function modifier_pucci_passive_wave_immortality:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_MIN_HEALTH,
    }

    return funcs
end

function modifier_pucci_passive_wave_immortality:GetMinHealth()
    return 1
end

function modifier_pucci_passive_wave_immortality:GetEffectName()
    return "particles/econ/items/dazzle/dazzle_ti6_gold/dazzle_ti6_shallow_grave_gold.vpcf"
end

function modifier_pucci_passive_wave_immortality:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

LinkLuaModifier("modifier_pucci_restart_world", "abilities/heroes/pucci", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pucci_restart_world_thinker", "abilities/heroes/pucci", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pucci_restart_world_charges", "abilities/heroes/pucci", LUA_MODIFIER_MOTION_NONE)

pucci_restart_world = class({})

pucci_restart_world.quests = 
{
    ["5x5"] = 
    {
        ["pucci_quest_run"] = { "pucci_quest_run", 0, 90000, false},
        ["pucci_quest_use_nimb"] = { "pucci_quest_use_nimb", 0, 10, false},
        ["pucci_quest_use_erase_disk"] = { "pucci_quest_use_erase_disk", 0, 18, false},
        ["pucci_quest_use_abakan"] = { "pucci_quest_use_abakan", 0, 30, false},
        ["pucci_quest_use_cmoon"] = { "pucci_quest_use_cmoon", 0, 17, false},
        ["pucci_quest_respawn"] = { "pucci_quest_respawn", 0, 4, false},
        ["pucci_quest_stunned"] = { "pucci_quest_stunned", 0, 11, false},
        ["pucci_quest_observer_ward"] = { "pucci_quest_observer_ward", 0, 12, false},
        ["pucci_quest_sentry_ward"] = { "pucci_quest_sentry_ward", 0, 25, false},
        ["pucci_quest_wave"] = { "pucci_quest_wave", 0, 3, false},
        ["pucci_quest_damage"] = { "pucci_quest_damage", 0, 55000, false},
        ["pucci_quest_trees"] = { "pucci_quest_trees", 0, 40, false},
        ["pucci_quest_time_acceleration"] = { "pucci_quest_time_acceleration", 0, 5, false},
        ["pucci_quest_stand_point"] = { "pucci_quest_stand_point", 0, 7, false},
    },
    ["dota"] = 
    {
        ["pucci_quest_run"] = { "pucci_quest_run", 0, 90000, false},
        ["pucci_quest_use_nimb"] = { "pucci_quest_use_nimb", 0, 10, false},
        ["pucci_quest_use_erase_disk"] = { "pucci_quest_use_erase_disk", 0, 18, false},
        ["pucci_quest_use_abakan"] = { "pucci_quest_use_abakan", 0, 30, false},
        ["pucci_quest_use_cmoon"] = { "pucci_quest_use_cmoon", 0, 17, false},
        ["pucci_quest_respawn"] = { "pucci_quest_respawn", 0, 4, false},
        ["pucci_quest_stunned"] = { "pucci_quest_stunned", 0, 11, false},
        ["pucci_quest_observer_ward"] = { "pucci_quest_observer_ward", 0, 12, false},
        ["pucci_quest_sentry_ward"] = { "pucci_quest_sentry_ward", 0, 25, false},
        ["pucci_quest_wave"] = { "pucci_quest_wave", 0, 3, false},
        ["pucci_quest_damage"] = { "pucci_quest_damage", 0, 55000, false},
        ["pucci_quest_trees"] = { "pucci_quest_trees", 0, 40, false},
        ["pucci_quest_time_acceleration"] = { "pucci_quest_time_acceleration", 0, 5, false},
        ["pucci_quest_stand_point"] = { "pucci_quest_stand_point", 0, 7, false},
    },
    ["hard"] = 
    {
        ["pucci_quest_run"] = { "pucci_quest_run", 0, 90000, false},
        ["pucci_quest_use_nimb"] = { "pucci_quest_use_nimb", 0, 10, false},
        ["pucci_quest_use_erase_disk"] = { "pucci_quest_use_erase_disk", 0, 18, false},
        ["pucci_quest_use_abakan"] = { "pucci_quest_use_abakan", 0, 30, false},
        ["pucci_quest_use_cmoon"] = { "pucci_quest_use_cmoon", 0, 17, false},
        ["pucci_quest_respawn"] = { "pucci_quest_respawn", 0, 4, false},
        ["pucci_quest_stunned"] = { "pucci_quest_stunned", 0, 11, false},
        ["pucci_quest_observer_ward"] = { "pucci_quest_observer_ward", 0, 12, false},
        ["pucci_quest_sentry_ward"] = { "pucci_quest_sentry_ward", 0, 25, false},
        ["pucci_quest_wave"] = { "pucci_quest_wave", 0, 3, false},
        ["pucci_quest_damage"] = { "pucci_quest_damage", 0, 55000, false},
        ["pucci_quest_trees"] = { "pucci_quest_trees", 0, 40, false},
        ["pucci_quest_time_acceleration"] = { "pucci_quest_time_acceleration", 0, 5, false},
        ["pucci_quest_stand_point"] = { "pucci_quest_stand_point", 0, 7, false},
    },
    ["custom"] = 
    {
        ["pucci_quest_run"] = { "pucci_quest_run", 0, 90000, false},
        ["pucci_quest_use_nimb"] = { "pucci_quest_use_nimb", 0, 10, false},
        ["pucci_quest_use_erase_disk"] = { "pucci_quest_use_erase_disk", 0, 18, false},
        ["pucci_quest_use_abakan"] = { "pucci_quest_use_abakan", 0, 30, false},
        ["pucci_quest_use_cmoon"] = { "pucci_quest_use_cmoon", 0, 17, false},
        ["pucci_quest_respawn"] = { "pucci_quest_respawn", 0, 4, false},
        ["pucci_quest_stunned"] = { "pucci_quest_stunned", 0, 11, false},
        ["pucci_quest_observer_ward"] = { "pucci_quest_observer_ward", 0, 12, false},
        ["pucci_quest_sentry_ward"] = { "pucci_quest_sentry_ward", 0, 25, false},
        ["pucci_quest_wave"] = { "pucci_quest_wave", 0, 3, false},
        ["pucci_quest_damage"] = { "pucci_quest_damage", 0, 55000, false},
        ["pucci_quest_trees"] = { "pucci_quest_trees", 0, 40, false},
        ["pucci_quest_time_acceleration"] = { "pucci_quest_time_acceleration", 0, 5, false},
        ["pucci_quest_stand_point"] = { "pucci_quest_stand_point", 0, 7, false},
    },
    ["1x1"] = 
    {
        ["pucci_quest_run"] = { "pucci_quest_run", 0, 15000, false},
        ["pucci_quest_use_nimb"] = { "pucci_quest_use_nimb", 0, 3, false},
        ["pucci_quest_use_erase_disk"] = { "pucci_quest_use_erase_disk", 0, 4, false},
        ["pucci_quest_use_abakan"] = { "pucci_quest_use_abakan", 0, 8, false},
        ["pucci_quest_use_cmoon"] = { "pucci_quest_use_cmoon", 0, 4, false},
        ["pucci_quest_respawn"] = { "pucci_quest_respawn", 0, 1, false},
        ["pucci_quest_stunned"] = { "pucci_quest_stunned", 0, 4, false},
        ["pucci_quest_observer_ward"] = { "pucci_quest_observer_ward", 0, 2, false},
        ["pucci_quest_sentry_ward"] = { "pucci_quest_sentry_ward", 0, 2, false},
        ["pucci_quest_wave"] = { "pucci_quest_wave", 0, 1, false},
        ["pucci_quest_damage"] = { "pucci_quest_damage", 0, 10000, false},
        ["pucci_quest_trees"] = { "pucci_quest_trees", 0, 5, false},
        ["pucci_quest_time_acceleration"] = { "pucci_quest_time_acceleration", 0, 2, false},
        ["pucci_quest_stand_point"] = { "pucci_quest_stand_point", 0, 1, false},
    },
}

setmetatable(pucci_restart_world.quests, {
    __index = function(t, k)
        if type(k) == "string" then
            local lk = string.lower(k)
            if string.find(lk, "1x1") then
                return rawget(t, "1x1") or rawget(t, "birzhamemov_solo")
            end
            if string.find(lk, "5x5") or string.find(lk, "dota") then
                return rawget(t, "5x5") or rawget(t, "birzhamemov_5v5")
            end
        end
        return rawget(t, "5x5") or rawget(t, "birzhamemov_5v5") or rawget(t, "birzhamemov_solo")
    end
})

pucci_restart_world.current_quest = nil
pucci_restart_world.word_count = 0
pucci_restart_world.word_count_to_win = 0

function pucci_restart_world:GetIntrinsicModifierName()
    if self:GetCaster():IsIllusion() then return end
    return "modifier_pucci_restart_world"
end

function pucci_restart_world:UpdateWordCharges()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    local count = self.word_count or 0
    if count > 0 then
        local mod = caster:FindModifierByName("modifier_pucci_restart_world_charges")
        if not mod then
            mod = caster:AddNewModifier(caster, self, "modifier_pucci_restart_world_charges", {})
        end
        if mod then
            mod:SetStackCount(count)
        end
        self:SetActivated(true)
        self:EndCooldown()
    else
        local mod = caster:FindModifierByName("modifier_pucci_restart_world_charges")
        if mod then
            mod:Destroy()
        end
        self:SetActivated(false)
    end
end

function pucci_restart_world:Spawn()
    if not IsServer() then return end
    if not self:GetCaster():HasModifier("modifier_pucci_restart_world") then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_pucci_restart_world", {})
    end
    self:UpdateWordCharges()
end

function pucci_restart_world:CastFilterResult()
    local caster = self:GetCaster()
    if caster then
        local mod = caster:FindModifierByName("modifier_pucci_restart_world_charges")
        if mod and mod:GetStackCount() > 0 then
            return UF_SUCCESS
        end
        if IsServer() and (self.word_count or 0) > 0 then
            return UF_SUCCESS
        end
    end
    return UF_FAIL_CUSTOM
end

function pucci_restart_world:GetCustomCastError()
    local caster = self:GetCaster()
    if caster then
        local mod = caster:FindModifierByName("modifier_pucci_restart_world_charges")
        if mod and mod:GetStackCount() > 0 then
            return ""
        end
        if IsServer() and (self.word_count or 0) > 0 then
            return ""
        end
    end
    return "#dota_hud_error_pucci_no_words"
end

function pucci_restart_world:OnUpgrade()
    local Player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerID())
    if Player then
        CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_activate", {} )
    end
    if self:GetLevel() == 1 then
        self.word_count = self.word_count or 0
        local map_quests = self.quests[GetMapName()] or self.quests["birzhamemov_5v5"] or self.quests["birzhamemov_solo"]
        if map_quests and map_quests["pucci_quest_run"] then
            self.current_quest = map_quests["pucci_quest_run"]
            if Player then
                CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = self.current_quest[1], min = self.current_quest[2], max = self.current_quest[3]} )
            end
        end
        if IsInToolsMode() then
            CreateModifierThinker( self:GetCaster(), self, "modifier_pucci_restart_world_thinker", {}, GetGroundPosition(Vector(0,0,0)+RandomVector(RandomFloat( 1200, 1800 )), nil), self:GetCaster():GetTeamNumber(), false )
        end
    end
    self:UpdateWordCharges()
end

function pucci_restart_world:OnSpellStart()
    if not IsServer() then return end
    local units = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_ANY_ORDER, false )

    local stun = self:GetSpecialValueFor("stun_duration")

    for _,unit in pairs(units) do
        unit:AddNewModifier( self:GetCaster(), self, "modifier_birzha_stunned", {duration = stun * (1-unit:GetStatusResistance())} )
    end

    self.word_count = (self.word_count or 0) - 1
    self.word_count_to_win = (self.word_count_to_win or 0) + 1

    self:UpdateWordCharges()

    local mod = self:GetCaster():FindModifierByName("modifier_pucci_restart_world")
    if mod then
        mod:IncrementStackCount()
        CustomGameEventManager:Send_ServerToAllClients("birzha_toast_manager_create", {text = "__", icon = "pucci", count = mod:GetStackCount(), pucci = 1} )
    end

    local particle = ParticleManager:CreateParticle("particles/pucci/ultimate.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(particle, 0, self:GetCaster():GetAbsOrigin())

    if mod then
        if mod:GetStackCount() >= 2 then
            local ab = self:GetCaster():FindAbilityByName("pucci_time_acceleration")
            if ab then
                if not self:GetCaster():HasModifier("modifier_pucci_time_acceleration") then
                    ab:SetActivated(true)
                end
            end
        end
    end

    EmitGlobalSound("pucci_word_"..self.word_count_to_win)

    if self.word_count_to_win >= 14 then
        local myTeam = self:GetCaster():GetTeamNumber()
        local ancients = Entities:FindAllByClassname("dota_fort")
        if not ancients or #ancients == 0 then
            ancients = {}
            local radFort = Entities:FindByName(nil, "dota_goodguys_fort")
            local direFort = Entities:FindByName(nil, "dota_badguys_fort")
            if radFort then table.insert(ancients, radFort) end
            if direFort then table.insert(ancients, direFort) end
        end

        for _, ancient in pairs(ancients) do
            if ancient and not ancient:IsNull() and ancient:GetTeamNumber() ~= myTeam then
                ancient:Kill(self, self:GetCaster())
            end
        end

        if BirzhaGameMode and BirzhaGameMode.AddScoreToTeam then
            BirzhaGameMode:AddScoreToTeam( myTeam, 150 )
        end

        GameRules:SetGameWinner( myTeam )
    end
end

modifier_pucci_restart_world_charges = class({})
function modifier_pucci_restart_world_charges:IsHidden() return false end
function modifier_pucci_restart_world_charges:IsPurgable() return false end
function modifier_pucci_restart_world_charges:IsPurgeException() return false end
function modifier_pucci_restart_world_charges:RemoveOnDeath() return false end
function modifier_pucci_restart_world_charges:GetTexture() return "pucci/restart_world" end
function modifier_pucci_restart_world_charges:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOOLTIP,
    }
end
function modifier_pucci_restart_world_charges:OnTooltip()
    return self:GetStackCount()
end

modifier_pucci_restart_world = class({})

function modifier_pucci_restart_world:IsPurgable() return false end
function modifier_pucci_restart_world:IsPurgeException() return false end
function modifier_pucci_restart_world:RemoveOnDeath() return false end

function modifier_pucci_restart_world:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(1)
end

function modifier_pucci_restart_world:OnIntervalThink()
    if not IsServer() then return end
    if self:GetCaster():IsIllusion() then return end
    local ability = self:GetAbility()
    if ability and not ability:IsNull() and ability.UpdateWordCharges then
        ability:UpdateWordCharges()
    end
    local Player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerID())
    if Player then
        if ability and ability.current_quest ~= nil then
            CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_activate", {} )
            CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = ability.current_quest[1], min = ability.current_quest[2], max = ability.current_quest[3]} )
        end
    end
end

function modifier_pucci_restart_world:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_EVENT_ON_ABILITY_EXECUTED,
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_PROPERTY_TOOLTIP,
        MODIFIER_EVENT_ON_UNIT_MOVED,
        MODIFIER_EVENT_ON_RESPAWN,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
    }
    return funcs
end

function modifier_pucci_restart_world:OnRespawn( params )
    if not IsServer() then return end
    local unit = params.unit
    local caster = self:GetParent()
    if unit == caster or (unit and caster and unit:entindex() == caster:entindex()) then
        if caster:IsIllusion() then return end
        local ability_pucci = self:GetAbility() or caster:FindAbilityByName("pucci_restart_world")
        if ability_pucci and ability_pucci:GetLevel() > 0 and ability_pucci.current_quest then
            if ability_pucci.current_quest[4] == false and ability_pucci.current_quest[1] == "pucci_quest_respawn" then
                ability_pucci.current_quest[2] = ability_pucci.current_quest[2] + 1
                local Player = PlayerResource:GetPlayer(caster:GetPlayerID())
                if Player then
                    CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_progress", {min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                end
                if ability_pucci.current_quest[2] >= ability_pucci.current_quest[3] then
                    ability_pucci.current_quest[4] = true
                    ability_pucci.word_count = (ability_pucci.word_count or 0) + 1
                    ability_pucci:UpdateWordCharges()
                    local map_quests = ability_pucci.quests[GetMapName()] or ability_pucci.quests["birzhamemov_5v5"] or ability_pucci.quests["birzhamemov_solo"]
                    ability_pucci.current_quest = map_quests["pucci_quest_stunned"]
                    if Player then
                        CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = ability_pucci.current_quest[1], min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                    end
                end
            end
        end
    end
end

function modifier_pucci_restart_world:OnTakeDamage( params )
    if not IsServer() then return end
    local attacker = params.attacker
    local victim = params.unit
    local caster = self:GetParent()

    if attacker == caster and victim and victim ~= caster and not caster:IsIllusion() then
        if victim:GetTeamNumber() ~= caster:GetTeamNumber() then
            local ability_pucci = self:GetAbility() or caster:FindAbilityByName("pucci_restart_world")
            if ability_pucci and ability_pucci:GetLevel() > 0 and ability_pucci.current_quest then
                if ability_pucci.current_quest[4] == false and ability_pucci.current_quest[1] == "pucci_quest_damage" then
                    local damage = math.ceil(params.damage or 0)
                    if damage > 0 then
                        ability_pucci.current_quest[2] = math.min(ability_pucci.current_quest[2] + damage, ability_pucci.current_quest[3])
                        local Player = PlayerResource:GetPlayer(caster:GetPlayerID())
                        if Player then
                            CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_progress", {min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                        end
                        if ability_pucci.current_quest[2] >= ability_pucci.current_quest[3] then
                            ability_pucci.current_quest[4] = true
                            ability_pucci.word_count = (ability_pucci.word_count or 0) + 1
                            ability_pucci:UpdateWordCharges()
                            local map_quests = ability_pucci.quests[GetMapName()] or ability_pucci.quests["birzhamemov_5v5"] or ability_pucci.quests["birzhamemov_solo"]
                            ability_pucci.current_quest = map_quests["pucci_quest_trees"]
                            if Player then
                                CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = ability_pucci.current_quest[1], min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                            end
                        end
                    end
                end
            end
        end
    end
end

function modifier_pucci_restart_world:OnUnitMoved( params )
    if IsServer() then
        local unit = params.unit
        local caster = self:GetParent()
        if unit == caster then
            if self:GetCaster():IsIllusion() then return end
            if self.last_position == nil then
                self.last_position = caster:GetAbsOrigin()
            else
                local bonus = (self.last_position - caster:GetAbsOrigin()):Length2D()
                local ability_pucci = self:GetCaster():FindAbilityByName("pucci_restart_world")
                if ability_pucci and ability_pucci:GetLevel() > 0 and ability_pucci.current_quest then
                    if ability_pucci.current_quest[4] == false and ability_pucci.current_quest[1] == "pucci_quest_run" then
                        ability_pucci.current_quest[2] = ability_pucci.current_quest[2] + math.ceil(bonus)
                        local Player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerID())
                        if Player then
                            CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_progress", {min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                        end
                        if ability_pucci.current_quest[2] >= ability_pucci.current_quest[3] then
                            ability_pucci.current_quest[4] = true
                            ability_pucci.word_count = (ability_pucci.word_count or 0) + 1
                            ability_pucci:UpdateWordCharges()
                            local map_quests = ability_pucci.quests[GetMapName()] or ability_pucci.quests["birzhamemov_5v5"] or ability_pucci.quests["birzhamemov_solo"]
                            ability_pucci.current_quest = map_quests["pucci_quest_use_nimb"]
                            if Player then
                                CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = ability_pucci.current_quest[1], min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                            end
                        end
                    end
                end
                self.last_position = caster:GetAbsOrigin()
            end  
        end
    end
end

function modifier_pucci_restart_world:ProgressObserverWard()
    if not IsServer() then return end
    local now = GameRules:GetGameTime()
    if self._last_obs_ward_time and (now - self._last_obs_ward_time) < 0.1 then
        return
    end
    self._last_obs_ward_time = now

    local caster = self:GetParent() or self:GetCaster()
    if not caster or caster:IsNull() or caster:IsIllusion() then return end
    local ability_pucci = self:GetAbility() or caster:FindAbilityByName("pucci_restart_world")
    if ability_pucci and ability_pucci:GetLevel() > 0 and ability_pucci.current_quest then
        if ability_pucci.current_quest[4] == false and ability_pucci.current_quest[1] == "pucci_quest_observer_ward" then
            ability_pucci.current_quest[2] = ability_pucci.current_quest[2] + 1
            local Player = PlayerResource:GetPlayer(caster:GetPlayerID())
            if Player then
                CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_progress", {min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
            end
            if ability_pucci.current_quest[2] >= ability_pucci.current_quest[3] then
                ability_pucci.current_quest[4] = true
                ability_pucci.word_count = (ability_pucci.word_count or 0) + 1
                if ability_pucci.UpdateWordCharges then
                    ability_pucci:UpdateWordCharges()
                end
                local map_quests = ability_pucci.quests[GetMapName()] or ability_pucci.quests["birzhamemov_5v5"] or ability_pucci.quests["birzhamemov_solo"]
                ability_pucci.current_quest = map_quests["pucci_quest_sentry_ward"]
                if Player then
                    CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = ability_pucci.current_quest[1], min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                end
            end
        end
    end
end

function modifier_pucci_restart_world:ProgressSentryWard()
    if not IsServer() then return end
    local now = GameRules:GetGameTime()
    if self._last_sentry_ward_time and (now - self._last_sentry_ward_time) < 0.1 then
        return
    end
    self._last_sentry_ward_time = now

    local caster = self:GetParent() or self:GetCaster()
    if not caster or caster:IsNull() or caster:IsIllusion() then return end
    local ability_pucci = self:GetAbility() or caster:FindAbilityByName("pucci_restart_world")
    if ability_pucci and ability_pucci:GetLevel() > 0 and ability_pucci.current_quest then
        if ability_pucci.current_quest[4] == false and ability_pucci.current_quest[1] == "pucci_quest_sentry_ward" then
            ability_pucci.current_quest[2] = ability_pucci.current_quest[2] + 1
            local Player = PlayerResource:GetPlayer(caster:GetPlayerID())
            if Player then
                CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_progress", {min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
            end
            if ability_pucci.current_quest[2] >= ability_pucci.current_quest[3] then
                ability_pucci.current_quest[4] = true
                ability_pucci.word_count = (ability_pucci.word_count or 0) + 1
                if ability_pucci.UpdateWordCharges then
                    ability_pucci:UpdateWordCharges()
                end
                local map_quests = ability_pucci.quests[GetMapName()] or ability_pucci.quests["birzhamemov_5v5"] or ability_pucci.quests["birzhamemov_solo"]
                ability_pucci.current_quest = map_quests["pucci_quest_wave"]
                if Player then
                    CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = ability_pucci.current_quest[1], min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                end
            end
        end
    end
end

function pucci_restart_world:ProgressObserverWard(caster)
    if not caster or caster:IsNull() then return end
    local mod = caster:FindModifierByName("modifier_pucci_restart_world")
    if mod and mod.ProgressObserverWard then
        mod:ProgressObserverWard()
    end
end

function pucci_restart_world:ProgressSentryWard(caster)
    if not caster or caster:IsNull() then return end
    local mod = caster:FindModifierByName("modifier_pucci_restart_world")
    if mod and mod.ProgressSentryWard then
        mod:ProgressSentryWard()
    end
end

function modifier_pucci_restart_world:OnAbilityExecuted( params )
    if IsServer() then
        local hAbility = params.ability
        if hAbility == self:GetAbility() then return end

        if hAbility == nil or not ( hAbility:GetCaster() == self:GetParent() ) then
            return 0
        end

        local caster = self:GetParent() or self:GetCaster()
        if not caster or caster:IsNull() or caster:IsIllusion() then return end

        local ability_name = hAbility:GetAbilityName()

        if ability_name == "item_ward_observer" or ability_name == "ability_ward_observer_slot" or ability_name == "item_ward_observer_2" then
            self:ProgressObserverWard()
        elseif ability_name == "item_ward_sentry" or ability_name == "ability_ward_sentry_slot" or ability_name == "item_ward_sentry_2" then
            self:ProgressSentryWard()
        elseif ability_name == "item_ward_dispenser" then
            if hAbility.GetToggleState and hAbility:GetToggleState() then
                self:ProgressObserverWard()
            else
                self:ProgressSentryWard()
            end
        elseif ability_name == "item_branches" then
            local ability_pucci = self:GetAbility() or caster:FindAbilityByName("pucci_restart_world")
            if ability_pucci and ability_pucci:GetLevel() > 0 and ability_pucci.current_quest then
                if ability_pucci.current_quest[4] == false and ability_pucci.current_quest[1] == "pucci_quest_trees" then
                    ability_pucci.current_quest[2] = ability_pucci.current_quest[2] + 1
                    local Player = PlayerResource:GetPlayer(caster:GetPlayerID())
                    if Player then
                        CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_progress", {min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                    end
                    if ability_pucci.current_quest[2] >= ability_pucci.current_quest[3] then
                        ability_pucci.current_quest[4] = true
                        ability_pucci.word_count = (ability_pucci.word_count or 0) + 1
                        if ability_pucci.UpdateWordCharges then
                            ability_pucci:UpdateWordCharges()
                        end
                        local map_quests = ability_pucci.quests[GetMapName()] or ability_pucci.quests["birzhamemov_5v5"] or ability_pucci.quests["birzhamemov_solo"]
                        ability_pucci.current_quest = map_quests["pucci_quest_time_acceleration"]
                        if Player then
                            CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = ability_pucci.current_quest[1], min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                        end
                    end
                end
            end
        end
    end
end

function modifier_pucci_restart_world:OnDeath( params )
    if not IsServer() then return end
    if Convars:GetFloat("host_timescale") ~= 1 then
        if not params.unit:IsRealHero() then return end
        if self:GetCaster():IsIllusion() then return end
        local ability_pucci = self:GetCaster():FindAbilityByName("pucci_restart_world")
        if ability_pucci and ability_pucci:GetLevel() > 0 and ability_pucci.current_quest then
            if ability_pucci.current_quest[4] == false and ability_pucci.current_quest[1] == "pucci_quest_time_acceleration" then
                ability_pucci.current_quest[2] = ability_pucci.current_quest[2] + 1
                local Player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerID())
                if Player then
                    CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_progress", {min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                end
                if ability_pucci.current_quest[2] >= ability_pucci.current_quest[3] then
                    ability_pucci.current_quest[4] = true
                    ability_pucci.word_count = (ability_pucci.word_count or 0) + 1
                    ability_pucci:UpdateWordCharges()
                    local map_quests = ability_pucci.quests[GetMapName()] or ability_pucci.quests["birzhamemov_5v5"] or ability_pucci.quests["birzhamemov_solo"]
                    ability_pucci.current_quest = map_quests["pucci_quest_stand_point"]
                    if Player then
                        CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = ability_pucci.current_quest[1], min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                    end
                    for i=1,2 do
                        if i == 1 then
                            CreateModifierThinker( self:GetCaster(), self:GetAbility(), "modifier_pucci_restart_world_thinker", {}, GetGroundPosition(Vector(0,0,0)+RandomVector(RandomFloat( -1200, -1800 )), nil), self:GetCaster():GetTeamNumber(), false )
                        else
                            CreateModifierThinker( self:GetCaster(), self:GetAbility(), "modifier_pucci_restart_world_thinker", {}, GetGroundPosition(Vector(0,0,0)+RandomVector(RandomFloat( 1200, 1800 )), nil), self:GetCaster():GetTeamNumber(), false )
                        end
                    end
                end
            end
        end
    end
end

modifier_pucci_restart_world_thinker = class({})

function modifier_pucci_restart_world_thinker:IsHidden() return false end
function modifier_pucci_restart_world_thinker:IsPurgable() return false end
function modifier_pucci_restart_world_thinker:DestroyOnExpire() return false end

function modifier_pucci_restart_world_thinker:OnCreated()
    if not IsServer() then return end   
    local hParent = self:GetParent()
    self.nCaptureProgress = 0
    self.nRecaptutingTime = 0
    self.nMovingTime = 0
    self.nLifeTime = 0

    self.pCaptureRingEffect = ParticleManager:CreateParticle("particles/pucci/capture_point_ring.vpcf", PATTACH_ABSORIGIN, self:GetParent())
    ParticleManager:SetParticleControl(self.pCaptureRingEffect, 3, Vector(0,255,0))
    ParticleManager:SetParticleControl(self.pCaptureRingEffect, 9, Vector(300, 0, 0))
    self:StartIntervalThink(0.02)

end

function modifier_pucci_restart_world_thinker:OnIntervalThink()
    if not IsServer() then return end
    
    local tTargets = FindUnitsInRadius (
        self:GetParent():GetTeamNumber(), 
        self:GetParent():GetAbsOrigin(), 
        nil, 
        300, 
        DOTA_UNIT_TARGET_TEAM_FRIENDLY, 
        DOTA_UNIT_TARGET_HERO, 
        DOTA_UNIT_TARGET_FLAG_NONE + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
        FIND_ANY_ORDER, 
        false
    )

    for team = 0, (DOTA_TEAM_COUNT-1) do
        AddFOWViewer(team, self:GetParent():GetAbsOrigin(), 300, 0.02/Convars:GetFloat("host_timescale"), true)
    end

    for i = #tTargets, 1, -1 do
        if tTargets[i] ~= nil then
            local ab = tTargets[i]:FindAbilityByName("pucci_restart_world")
            if ab == nil then
                table.remove(tTargets, i)
            end
        end
    end

    for i = #tTargets, 1, -1 do
        if tTargets[i] ~= nil then
            if tTargets[i]:HasModifier("modifier_pucci_passive_wave_immortality") then
                table.remove(tTargets, i)
            end
        end
    end

    if #tTargets > 0 then
        if self.nRecaptutingTime <= 0 then
            self.nCapturingTeam = nTemporallyCapturingTeam
        end
        self:StartCapturePoint()
    else
        if self.pCaptureInProgressEffect then
            ParticleManager:DestroyParticle(self.pCaptureInProgressEffect, false)
            self.pCaptureInProgressEffect = nil
        end
        if self.nCaptureProgress > 0 then
            if self.nRecaptutingTime > 0 then
                self.nCaptureProgress = self.nRecaptutingTime
            end
            --self.nCaptureProgress = math.max(self.nCaptureProgress - 0.02/Convars:GetFloat("host_timescale"), 0)
            self.nRecaptutingTime = 0
            self:StartClock()
        else
            if self.pCaptureClockEffect then
                ParticleManager:DestroyParticle(self.pCaptureClockEffect, false)
                self.pCaptureClockEffect = nil
            end
            if self.nCaptureProgress > 0 then
                if self.nRecaptutingTime > 0 then
                    self.nCaptureProgress = self.nRecaptutingTime
                end
                --self.nCaptureProgress = math.max(self.nCaptureProgress - 0.02/Convars:GetFloat("host_timescale"), 0)
                self.nRecaptutingTime = 0
                self:StartClock()
            else
                if self.pCaptureClockEffect then
                    ParticleManager:DestroyParticle(self.pCaptureClockEffect, false)
                    self.pCaptureClockEffect = nil
                end
            end
        end
    end
end

function modifier_pucci_restart_world_thinker:SetRingColor()
    ParticleManager:SetParticleControl(self.pCaptureRingEffect, 3, Vector(0,255,0))
end

function modifier_pucci_restart_world_thinker:StartCapturePoint()
    if not self.pCaptureInProgressEffect then
        self.pCaptureInProgressEffect = ParticleManager:CreateParticle("particles/pucci/capture_point_ring_capturing.vpcf", PATTACH_ABSORIGIN, self:GetParent())
    end
    ParticleManager:SetParticleControl(self.pCaptureInProgressEffect, 9, Vector(300, 0, 0))
    ParticleManager:SetParticleControl(self.pCaptureInProgressEffect, 3, Vector(0,255,255))

    if self.nRecaptutingTime <= 0 then
        self.nCaptureProgress = self.nCaptureProgress + 0.02/Convars:GetFloat("host_timescale")
        self:SetRingColor()
        local time = 120
        if IsInToolsMode() then
            time = 10
        end
        if self.nCaptureProgress >= time then
            self:StopPoint()
        end
    else
        self.nRecaptutingTime = self.nRecaptutingTime - 0.02/Convars:GetFloat("host_timescale")
        self.nCaptureProgress = self.nCaptureProgress - 0.02/Convars:GetFloat("host_timescale")
        if self.nRecaptutingTime <= 0 then
            self.nCaptureProgress = 0
            self:SetRingColor()
        end
    end
    self:StartClock()
end

function modifier_pucci_restart_world_thinker:StartClock()
    local fCreateTimeParticle = function()
        self.pCaptureClockEffect = ParticleManager:CreateParticle("particles/pucci/capture_point_ring_clock.vpcf", PATTACH_ABSORIGIN, self:GetParent())
        ParticleManager:SetParticleControl(self.pCaptureClockEffect, 9, Vector(280, 0, 0))
    end
    if not self.pCaptureClockEffect then
        fCreateTimeParticle()
    end

    if self.nCaptureProgress == 0 then
        if self.pCaptureClockEffect then
            ParticleManager:DestroyParticle(self.pCaptureClockEffect, false)
        end
        self.pCaptureClockEffect = nil
        fCreateTimeParticle()
        self:SetRingColor()
    end
    
    ParticleManager:SetParticleControl(self.pCaptureClockEffect, 11, Vector(0, 0, 1))
    ParticleManager:SetParticleControl(self.pCaptureClockEffect, 3, Vector(0,255,0))

    local nTime = self.nCaptureProgress
    if self.nRecaptutingTime > 0 then
        nTime = self.nRecaptutingTime
    end

    local theta = nTime / 120 * 2 * math.pi
    ParticleManager:SetParticleControlForward(self.pCaptureClockEffect, 1, Vector(math.cos(theta), math.sin(theta), 0))
end

function modifier_pucci_restart_world_thinker:OnDestroy()
    local ability_pucci = self:GetCaster():FindAbilityByName("pucci_restart_world")
    if ability_pucci and ability_pucci:GetLevel() > 0 and ability_pucci.current_quest then
        if ability_pucci.current_quest[4] == false and ability_pucci.current_quest[1] == "pucci_quest_stand_point" then
            ability_pucci.current_quest[2] = ability_pucci.current_quest[2] + 1
            local Player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerID())
            if Player then
                CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_progress", {min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
            end
            if ability_pucci.current_quest[2] >= ability_pucci.current_quest[3] then
                ability_pucci.current_quest[4] = true
                ability_pucci.word_count = (ability_pucci.word_count or 0) + 1
                ability_pucci:UpdateWordCharges()
                if Player then
                    CustomGameEventManager:Send_ServerToPlayer(Player, "pucci_quest_event_set_quest", {quest_name = ability_pucci.current_quest[1], min = ability_pucci.current_quest[2], max = ability_pucci.current_quest[3]} )
                end
            end
        end
    end
    local tParticles = {
        self.pCaptureClockEffect,
        self.pCaptureInProgressEffect,
        self.pCaptureRingEffect,
    }
    for _, particle in pairs(tParticles) do
        if particle then
            ParticleManager:DestroyParticle(particle, false)
        end
    end
end

function modifier_pucci_restart_world_thinker:StopPoint()
    if not self:IsNull() then
        self:Destroy()
    end
end





































--Жук-носорог (успешно нажать нимб 5 раз),
--Улица опустошения (использовать Erase Disc на противника 6 раз), 
--Инжирный пирог (выпить 15 пива)
--Жук-носорог (успешно использовать способность Тюремный Священник 7 раз)
--Виа Долороза (возродиться 2 раза)
--Жук-носорог (оглушить врага 9 раз)
--Точка сингулярности (поставить 9 вардов (сентри) и 3 варда (обс) )
--Точка сингулярности (поставить 8 желтых вардов) 
--Джотто (Активировать крест 2 раза),
--Ангел (нанести 4к урона)
--Гортензия (посадить 12 деревьев и cъесть ПОЖРАТЬ СХАВАТЬ фреш мит 36 деревьев)
--Жук-носорог (привести к самоубийству героя 6 раз способностью Time Acceleration или убить 2 раза)
--Тайный император (простоять минуту на месте в подсвеченной зоне, не умерев)
--
--
--
--
--
--Чтобы выложить дорогу в рай и выиграть игру, Пуччи должен сказать 14 слов. Каждое слово - задание, которое нужно выполнить.
--Как только пуччи выполняет задание, ульта получает одно слово (нажатие = произнесение).
--При произнесении слова оглушает противников в радиусе поблизости.
--Произнося 14-ое слово, Пуччи перезапускает вселенную, выигрывая игру.
--Нельзя использовать повторно, пока не выполнено текущее задание.
--
--Задания для выполнения: Спиральная лестница (пройти 30 000 единиц расстояния) 
--Жук-носорог (успешно нажать нимб 5 раз),
--Улица опустошения (использовать Erase Disc на противника 6 раз), 
--Инжирный пирог (выпить 15 пива)
--Жук-носорог (успешно использовать способность Тюремный Священник 7 раз)
--Виа Долороза (возродиться 2 раза)
--Жук-носорог (оглушить врага 9 раз)
--Точка сингулярности (поставить 9 вардов (сентри) и 3 варда (обс) )
--Точка сингулярности (поставить 8 желтых вардов) 
-- Джотто (Активировать крест 2 раза),
--Ангел (нанести 4к урона)
-- Гортензия (посадить 12 деревьев и cъесть ПОЖРАТЬ СХАВАТЬ фреш мит 36 деревьев)
--Жук-носорог (привести к самоубийству героя 6 раз способностью Time Acceleration или убить 2 раза)
--
--Тайный император (простоять минуту на месте в подсвеченной зоне, не умерев)








--pucci_quest_event_activate
--pucci_quest_event_set_quest
--pucci_quest_event_set_progress