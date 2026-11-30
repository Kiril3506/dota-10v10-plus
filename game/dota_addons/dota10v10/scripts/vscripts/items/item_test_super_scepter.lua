LinkLuaModifier("modifier_super_scepter", "items/item_test_super_scepter", LUA_MODIFIER_MOTION_NONE)
item_test_super_scepter = class({})

function item_test_super_scepter:OnSpellStart()
    local caster = self:GetCaster()
    if not IsServer() or not IsValidEntity(caster) then return end

    -- Проверяем: если модификатор уже есть — снимаем его, если нет — выдаем!
    if caster:HasModifier("modifier_super_scepter") then
        caster:RemoveModifierByName("modifier_super_scepter")
        caster:EmitSound("Item.Drop")
        
        -- Сообщение над героем
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_OUT_OF_POWER, caster, 0, nil)
    else
        caster:AddNewModifier(caster, nil, "modifier_super_scepter", {})
        caster:EmitSound("Dota_Item.Refresher.Activate")
        
        -- Эффект получение супер-аганима
        local particle = ParticleManager:CreateParticle("particles/items_fx/refresher.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
        ParticleManager:ReleaseParticleIndex(particle)
    end
end