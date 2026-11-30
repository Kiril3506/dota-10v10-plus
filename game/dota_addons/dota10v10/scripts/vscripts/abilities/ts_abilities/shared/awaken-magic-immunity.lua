--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 觉醒技能加魔法免疫的 TS 实现，不顶替已有的更长魔免（真 BKB）。
-- 已有相等或更长的 modifier_black_king_bar_immune 时跳过并返回 undefined；
-- 否则施加并返回该 modifier 句柄——长时魔免须按句柄精确移除，不能凭剩余时间猜，否则误删真 BKB。
-- playSound 默认播放黑皇杖激活音效，高频自动触发的场景传 false。
function ____exports.applyAwakenMagicImmunity(self, unit, ability, duration, playSound)
    if playSound == nil then
        playSound = true
    end
    local existing = unit:FindModifierByName("modifier_black_king_bar_immune")
    if existing and existing:GetRemainingTime() >= duration then
        return nil
    end
    local mod = unit:AddNewModifier(unit, ability, "modifier_black_king_bar_immune", {duration = duration})
    if playSound then
        unit:EmitSound("DOTA_Item.BlackKingBar.Activate")
    end
    return mod
end
return ____exports
