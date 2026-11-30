LinkLuaModifier("modifier_undyne_the_undying", "items/item_test_undyne_forms", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_true_hero", "items/item_test_undyne_forms", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------
-- ПРЕДМЕТ: ФОРМА «БЕССМЕРТНАЯ АНДАЙНГ»
--------------------------------------------------------------------------------
item_test_undyne_undying = class({})

function item_test_undyne_undying:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_sven/sven_spell_warcry.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_sven.vsndevts", context)
end

function item_test_undyne_undying:OnSpellStart()
    local caster = self:GetCaster()
    if not IsServer() then return end

    if caster:HasModifier("modifier_undyne_the_undying") then
        caster:RemoveModifierByName("modifier_undyne_the_undying")
        EmitSoundOn("Hero_Sven.Warcry", caster)
    else
        caster:RemoveModifierByName("modifier_undyne_true_hero")
        caster:AddNewModifier(caster, nil, "modifier_undyne_the_undying", {})
        EmitSoundOn("Hero_Sven.Warcry", caster)
    end
end

--------------------------------------------------------------------------------
-- ПРЕДМЕТ: ФОРМА «ИСТИННЫЙ ГЕРОЙ»
--------------------------------------------------------------------------------
item_test_undyne_true_hero = class({})

function item_test_undyne_true_hero:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_omniknight/omniknight_heavenly_grace_buff.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_dawnbreaker.vsndevts", context)
end

function item_test_undyne_true_hero:OnSpellStart()
    local caster = self:GetCaster()
    if not IsServer() then return end

    if caster:HasModifier("modifier_undyne_true_hero") then
        caster:RemoveModifierByName("modifier_undyne_true_hero")
        EmitSoundOn("Hero_Dawnbreaker.Solar_Guardian.Impact", caster)
    else
        caster:RemoveModifierByName("modifier_undyne_the_undying")
        caster:AddNewModifier(caster, nil, "modifier_undyne_true_hero", {})
        EmitSoundOn("Hero_Dawnbreaker.Solar_Guardian.Impact", caster)
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР: «БЕССМЕРТНАЯ АНДАЙНГ»
--------------------------------------------------------------------------------
modifier_undyne_the_undying = class({})

function modifier_undyne_the_undying:IsHidden() return false end
function modifier_undyne_the_undying:IsPurgable() return false end
function modifier_undyne_the_undying:RemoveOnDeath() return false end
function modifier_undyne_the_undying:GetTexture() return "sven_gods_strength" end

function modifier_undyne_the_undying:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MODEL_SCALE
    }
end

function modifier_undyne_the_undying:GetModifierModelScale()
    return 15
end

function modifier_undyne_the_undying:GetEffectName()
    return "particles/units/heroes/hero_sven/sven_spell_warcry.vpcf"
end

function modifier_undyne_the_undying:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР: «ИСТИННЫЙ ГЕРОЙ»
--------------------------------------------------------------------------------
modifier_undyne_true_hero = class({})

function modifier_undyne_true_hero:IsHidden() return false end
function modifier_undyne_true_hero:IsPurgable() return false end
function modifier_undyne_true_hero:RemoveOnDeath() return false end
function modifier_undyne_true_hero:GetTexture() return "dawnbreaker_solar_guardian" end

function modifier_undyne_true_hero:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MODEL_SCALE
    }
end

function modifier_undyne_true_hero:GetModifierModelScale()
    return 30
end

function modifier_undyne_true_hero:GetEffectName()
    return "particles/units/heroes/hero_omniknight/omniknight_heavenly_grace_buff.vpcf"
end

function modifier_undyne_true_hero:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end