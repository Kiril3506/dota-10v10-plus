LinkLuaModifier("modifier_invoker_mana_burn_lua", "abilities/invoker/invoker_mana_burn_lua/invoker_mana_burn_lua.lua", LUA_MODIFIER_MOTION_NONE)

invoker_mana_burn_lua = class({})

function invoker_mana_burn_lua:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if target:TriggerSpellAbsorb(self) then return end
    local wex = caster:FindAbilityByName("invoker_wex_lua")
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local wex_level = wex and wex:GetLevel() or 1
    local quas_level = quas and quas:GetLevel() or 1
    local mana_burn = self:GetLevelSpecialValueFor("mana_burn", wex_level - 1)
    local ptc = self:GetLevelSpecialValueFor("mana_burn_to_damage_ptc", quas_level - 1)
    local delay = self:GetSpecialValueFor("delay")
    -- Партикл и звук как у Nyx
    local particleName = "particles/units/heroes/hero_nyx_assassin/nyx_assassin_mana_burn.vpcf"
    local particle = ParticleManager:CreateParticle(particleName, PATTACH_POINT_FOLLOW, target)
    ParticleManager:SetParticleControlEnt(particle, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetOrigin(), true)
    ParticleManager:SetParticleControlEnt(particle, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetOrigin(), true)
    ParticleManager:ReleaseParticleIndex(particle)
    target:EmitSound("Hero_NyxAssassin.ManaBurn.Target")
    target:AddNewModifier(caster, self, "modifier_invoker_mana_burn_lua", {duration = delay, mana_burn = mana_burn, ptc = ptc})
end

modifier_invoker_mana_burn_lua = class({})

function modifier_invoker_mana_burn_lua:IsHidden() return true end
function modifier_invoker_mana_burn_lua:IsPurgable() return false end

function modifier_invoker_mana_burn_lua:OnCreated(kv)
    if not IsServer() then return end
    self.mana_burn = tonumber(kv.mana_burn) or 0
    self.ptc = tonumber(kv.ptc) or 0
    self:StartIntervalThink(self:GetDuration())
end

function modifier_invoker_mana_burn_lua:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()
    if not parent or not caster or not parent:IsAlive() then return end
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
            damage_type = DAMAGE_TYPE_PURE,
            damage_flags = DOTA_DAMAGE_FLAG_BYPASSES_INVULNERABILITY
        })
    end
    if mana_burn > 0 then
        -- Безопасно сжигаем ману через SetMana, даже если цель невосприимчива
        if parent.SetMana then
            local new_mana = mana_before - mana_burn
            if new_mana < 0 then new_mana = 0 end
            parent:SetMana(new_mana)
        end
        -- Партикл потери маны как у Nyx
        local digits = string.len(math.floor(mana_burn)) + 1
        local particleManaLoss = ParticleManager:CreateParticle("particles/units/heroes/hero_nyx_assassin/nyx_assassin_mana_burn_msg.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
        ParticleManager:SetParticleControl(particleManaLoss, 1, Vector(0, mana_burn, 0))
        ParticleManager:SetParticleControl(particleManaLoss, 2, Vector(1, digits, 0))
        ParticleManager:SetParticleControl(particleManaLoss, 3, Vector(100, 150, 255))
        ParticleManager:ReleaseParticleIndex(particleManaLoss)
    end
    self:Destroy()
end
