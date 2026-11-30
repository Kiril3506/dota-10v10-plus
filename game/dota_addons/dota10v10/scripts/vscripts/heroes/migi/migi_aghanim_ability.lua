LinkLuaModifier( "modifier_migi_aghanim_ability", "heroes/migi/migi_aghanim_ability.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_migi_weapon", "heroes/migi/migi_aghanim_ability.lua", LUA_MODIFIER_MOTION_NONE )

migi_aghanim_ability = class({})

function migi_aghanim_ability:OnInventoryContentsChanged()
    if self:GetCaster():HasScepter() then
        self:SetHidden(false)       
        if not self:IsTrained() then
            self:SetLevel(1)
        end
    else
        self:SetHidden(true)
    end
end

function migi_aghanim_ability:OnHeroCalculateStatBonus()
    self:OnInventoryContentsChanged()
end

function migi_aghanim_ability:GetIntrinsicModifierName()
    if self:GetCaster():IsIllusion() then return end
    return "modifier_migi_aghanim_ability"
end

modifier_migi_aghanim_ability = class({})

function modifier_migi_aghanim_ability:IsPurgable() return false end
function modifier_migi_aghanim_ability:IsHidden() return true end

function modifier_migi_aghanim_ability:OnCreated(params)
    if IsServer() then
        self.spirits_num_spirits        = 0
        self.spirits_spiritsSpawned     = {}
        self.spirit_radius              = 600
        self:GetAbility().update_timer  = 0
        self.time_to_update             = 0.8
        self:StartIntervalThink(FrameTime())
    end
end

function modifier_migi_aghanim_ability:OnIntervalThink()
    if IsServer() then
        if self:GetCaster():IsAlive() then
            local caster                    = self:GetCaster()
            local caster_position           = caster:GetAbsOrigin()
            local ability                   = self:GetAbility()
            local elapsedTime               = GameRules:GetGameTime() - 1
            local idealNumSpiritsSpawned    = elapsedTime / 1

            idealNumSpiritsSpawned  = math.min(idealNumSpiritsSpawned, 5)

            if self.spirits_num_spirits < idealNumSpiritsSpawned then
                local newSpirit = CreateUnitByName("npc_dota_wisp_spirit", caster_position, false, caster, caster, caster:GetTeam())
                local spiritIndex = self.spirits_num_spirits + 1
                newSpirit.spirit_index = spiritIndex
                self.spirits_num_spirits = spiritIndex
                self.spirits_spiritsSpawned[spiritIndex] = newSpirit
                newSpirit:AddNewModifier( caster, ability, "modifier_migi_weapon", {} )
            end
            

            local currentRadius = self.spirit_radius
            local deltaRadius   = 12
            currentRadius       = currentRadius + deltaRadius
            currentRadius       = math.min( math.max( currentRadius, 350 ), 350 )
            self.spirit_radius  = currentRadius
            local currentRotationAngle  = elapsedTime * 150
            local rotationAngleOffset   = 360 / 5

            for k,spirit in pairs( self.spirits_spiritsSpawned ) do
                if not spirit:IsNull() and spirit:IsAlive() then
                    local rotationAngle = currentRotationAngle - rotationAngleOffset * (k - 1)
                    local relPos        = Vector(0, currentRadius, 0)
                    relPos              = RotatePosition(Vector(0,0,0), QAngle( 0, -rotationAngle, 0 ), relPos)
                    local absPos        = GetGroundPosition( relPos + caster_position, spirit)
                    spirit:SetAbsOrigin(absPos)
                end
            end

            if ability.update_timer > self.time_to_update then
                for k,spirit in pairs( self.spirits_spiritsSpawned ) do
                    if spirit:IsNull() or not spirit:IsAlive() then
                        local rotationAngle = currentRotationAngle - rotationAngleOffset * (k - 1)
                        local relPos        = Vector(0, currentRadius, 0)
                        relPos              = RotatePosition(Vector(0,0,0), QAngle( 0, -rotationAngle, 0 ), relPos)
                        local absPos        = GetGroundPosition( relPos + caster_position, self:GetParent())
                        local newSpirit = CreateUnitByName("npc_dota_wisp_spirit", absPos, false, caster, caster, caster:GetTeam())
                        newSpirit.spirit_index = k
                        self.spirits_spiritsSpawned[k] = newSpirit
                        newSpirit:AddNewModifier( caster, ability, "modifier_migi_weapon", {} )
                        ability.update_timer = 0
                        break
                    end
                end
            end

            for k,spirit in pairs( self.spirits_spiritsSpawned ) do
                if spirit:IsNull() or not spirit:IsAlive() then
                    ability.update_timer    = ability.update_timer + FrameTime()
                    break
                end
            end
        end
    end
end

modifier_migi_weapon = class({})

function modifier_migi_weapon:CheckState()
    local state = {
        [MODIFIER_STATE_NO_TEAM_MOVE_TO]    = true,
        [MODIFIER_STATE_NO_TEAM_SELECT]     = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_ATTACK_IMMUNE]      = true,
        [MODIFIER_STATE_MAGIC_IMMUNE]       = true,
        [MODIFIER_STATE_INVULNERABLE]       = true,
        [MODIFIER_STATE_UNSELECTABLE]       = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP]     = true,
        [MODIFIER_STATE_NO_HEALTH_BAR]      = true,
    }

    return state
end

function modifier_migi_weapon:OnCreated(params)
    if IsServer() then
        local pfx_pull = ParticleManager:CreateParticle("particles/migi_pull.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        ParticleManager:SetParticleControlEnt( pfx_pull, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetOrigin(), true )
        ParticleManager:SetParticleControlEnt( pfx_pull, 3, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetOrigin(), true )
        self:AddParticle(pfx_pull, true, false, -1, false, false)
        self:StartIntervalThink(FrameTime())
    end
end

function modifier_migi_weapon:OnIntervalThink()
    if IsServer() then
        if not self:GetCaster():IsAlive() then self:GetParent():ForceKill(false) return end 
        if not self:GetCaster():HasScepter() then self:GetParent():ForceKill(false) return end 
        local spirit = self:GetParent()
        local nearby_enemy_units = FindUnitsInRadius( self:GetCaster():GetTeam(), spirit:GetAbsOrigin(),  nil,  100,  DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,  DOTA_UNIT_TARGET_FLAG_NONE,  FIND_ANY_ORDER,  false )
        if nearby_enemy_units ~= nil and #nearby_enemy_units > 0 then
            local damage = self:GetAbility():GetSpecialValueFor("base_damage") + (self:GetCaster():GetAverageTrueAttackDamage(nil) / 100 * self:GetAbility():GetSpecialValueFor("perc_damage"))
            modifier_migi_weapon:OnHit(self:GetCaster(), spirit, nearby_enemy_units, damage, self:GetAbility())
        end
    end
end

function modifier_migi_weapon:OnHit(caster, spirit, enemies_hit, damage, ability) 
    local damage_table          = {}
    damage_table.attacker       = caster
    damage_table.ability        = nil
    damage_table.damage_type    = DAMAGE_TYPE_PURE
    damage_table.damage = damage
    for _,enemy in pairs(enemies_hit) do
        if enemy:IsAlive() and not spirit:IsNull() then 
            damage_table.victim = enemy
            ApplyDamage(damage_table)
            local nFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf", PATTACH_CUSTOMORIGIN, nil )
            ParticleManager:SetParticleControlEnt( nFXIndex, 0, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetOrigin(), true )
            ParticleManager:SetParticleControl( nFXIndex, 1, enemy:GetOrigin() )
            ParticleManager:SetParticleControlForward( nFXIndex, 1, (spirit:GetOrigin()-enemy:GetOrigin()):Normalized() )
            ParticleManager:SetParticleControlEnt( nFXIndex, 10, enemy, PATTACH_ABSORIGIN_FOLLOW, nil, enemy:GetOrigin(), true )
            ParticleManager:ReleaseParticleIndex( nFXIndex )
            enemy:EmitSound("Hero_PhantomAssassin.CoupDeGrace")
            spirit:ForceKill(false)
            break
        end
    end
end

LinkLuaModifier("modifier_migi_inside_enemy_debuff", "heroes/migi/migi_aghanim_ability.lua", LUA_MODIFIER_MOTION_NONE)

modifier_migi_inside_enemy_debuff = class({})

function modifier_migi_inside_enemy_debuff:IsPurgable() return false end
function modifier_migi_inside_enemy_debuff:IsHidden() return false end
function modifier_migi_inside_enemy_debuff:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_migi_inside_enemy_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_EVASION_CONSTANT,
    }
end

function modifier_migi_inside_enemy_debuff:GetModifierMoveSpeedBonus_Percentage()
    local caster = self:GetCaster()
    local ability = caster:FindAbilityByName("migi_speed")
    if ability and ability:GetLevel() > 0 then
        local value = ability:GetSpecialValueFor("movespeed")
        -- Проверка таланта на МС (special_bonus_birzha_migi_1)
        local talent = caster:FindAbilityByName("special_bonus_birzha_migi_1")
        if talent and talent:GetLevel() > 0 then
            value = value + 7.5 -- Добавляем 7.5% как ты просил
        end
        return -value -- Возвращаем как отрицательное значение
    end
    return 0
end

function modifier_migi_inside_enemy_debuff:GetModifierEvasion_Constant()
    local caster = self:GetCaster()
    local ability = caster:FindAbilityByName("migi_speed")
    if ability and ability:GetLevel() > 0 then
        local value = ability:GetSpecialValueFor("evasion")
        -- Проверка таланта на уклонение
        local talent = caster:FindAbilityByName("special_bonus_birzha_migi_1")
        if talent and talent:GetLevel() > 0 then
            value = value + 7.5
        end
        return -value
    end
    return 0
end