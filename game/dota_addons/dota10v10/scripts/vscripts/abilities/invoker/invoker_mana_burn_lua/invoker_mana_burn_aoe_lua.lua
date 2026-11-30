LinkLuaModifier("modifier_invoker_mana_burn_aoe_lua", "abilities/invoker/invoker_mana_burn_lua/invoker_mana_burn_aoe_lua.lua", LUA_MODIFIER_MOTION_NONE)

invoker_mana_burn_aoe_lua = class({})

function invoker_mana_burn_aoe_lua:OnSpellStart()
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local wex = caster:FindAbilityByName("invoker_wex_lua")
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local wex_level = wex and wex:GetLevel() or 1
    local quas_level = quas and quas:GetLevel() or 1
    local mana_burn = self:GetLevelSpecialValueFor("mana_burn", wex_level - 1)
    local ptc = self:GetLevelSpecialValueFor("mana_burn_to_damage_ptc", quas_level - 1)
    local delay = self:GetSpecialValueFor("delay")
    local radius = self:GetSpecialValueFor("radius") or 800
    -- Партикл и звук как у Nyx
    local particleName = "particles/units/heroes/hero_nyx_assassin/nyx_assassin_mana_burn.vpcf"
    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        point,
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    for _,enemy in pairs(enemies) do
        local particle = ParticleManager:CreateParticle(particleName, PATTACH_POINT_FOLLOW, enemy)
        ParticleManager:SetParticleControlEnt(particle, 0, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetOrigin(), true)
        ParticleManager:SetParticleControlEnt(particle, 1, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetOrigin(), true)
        ParticleManager:ReleaseParticleIndex(particle)
        enemy:EmitSound("Hero_NyxAssassin.ManaBurn.Target")
        enemy:AddNewModifier(caster, self, "modifier_invoker_mana_burn_aoe_lua", {duration = delay, mana_burn = mana_burn, ptc = ptc})
    end
end

modifier_invoker_mana_burn_aoe_lua = class({})

function modifier_invoker_mana_burn_aoe_lua:IsHidden() return true end
function modifier_invoker_mana_burn_aoe_lua:IsPurgable() return false end

function modifier_invoker_mana_burn_aoe_lua:OnCreated(kv)
    if not IsServer() then return end
    self.mana_burn = tonumber(kv.mana_burn) or 0
    self.ptc = tonumber(kv.ptc) or 0
    self:StartIntervalThink(self:GetDuration())
end

function modifier_invoker_mana_burn_aoe_lua:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()
    if not parent or not caster or not parent:IsAlive() then return end
    if parent:IsMagicImmune() or parent:IsInvulnerable() then return end
    local mana_before = parent.GetMana and parent:GetMana() or 0
    local mana_burn = math.min(self.mana_burn, mana_before)
    local damage = mana_burn * (self.ptc / 100)
    -- Если цель не герой и не ancient, гарантированный килл
    if not parent:IsHero() and not parent:IsAncient() then
        damage = parent:GetHealth()
    end
    -- Сначала наносим урон, потом сжигаем ману
    if damage > 0 then
        ApplyDamage({
            victim = parent,
            attacker = caster,
            ability = self:GetAbility(),
            damage = damage,
            damage_type = DAMAGE_TYPE_MAGICAL
        })
    end
    if mana_burn > 0 then
        if parent.SetMana then
            local new_mana = mana_before - mana_burn
            if new_mana < 0 then new_mana = 0 end
            parent:SetMana(new_mana)
        end
        local digits = string.len(math.floor(mana_burn)) + 1
        local particleManaLoss = ParticleManager:CreateParticle("particles/units/heroes/hero_nyx_assassin/nyx_assassin_mana_burn_msg.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
        ParticleManager:SetParticleControl(particleManaLoss, 1, Vector(0, mana_burn, 0))
        ParticleManager:SetParticleControl(particleManaLoss, 2, Vector(1, digits, 0))
        ParticleManager:SetParticleControl(particleManaLoss, 3, Vector(100, 150, 255))
        ParticleManager:ReleaseParticleIndex(particleManaLoss)
    end
    self:Destroy()
end

function invoker_mana_burn_aoe_lua:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end
