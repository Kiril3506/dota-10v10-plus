local ____lualib = require("lualib_bundle")
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__ArraySlice = ____lualib.__TS__ArraySlice
local __TS__ArraySort = ____lualib.__TS__ArraySort
local ____exports = {}
local arcStep, project, angleOf, rotate, sortBy
function arcStep(self, radius, spacing)
    return 2 * math.asin(math.min(1, spacing / (2 * radius)))
end
function project(self, pos, origin, axis)
    return (pos.x - origin.x) * axis.x + (pos.y - origin.y) * axis.y
end
function angleOf(self, pos, center, facing)
    local x = pos.x - center.x
    local y = pos.y - center.y
    return math.atan2(facing.x * y - facing.y * x, facing.x * x + facing.y * y)
end
function rotate(self, vector, angle)
    local cos = math.cos(angle)
    local sin = math.sin(angle)
    return {x = vector.x * cos - vector.y * sin, y = vector.x * sin + vector.y * cos}
end
function sortBy(self, items, key)
    local keys = __TS__New(Map)
    __TS__ArrayForEach(
        items,
        function(____, item) return keys:set(
            item,
            key(nil, item)
        ) end
    )
    return __TS__ArraySort(
        {unpack(items)},
        function(____, a, b) return keys:get(a) - keys:get(b) end
    )
end
--- 队友之间至少隔开这么远，常见范围技能一次最多打到两人。
____exports.FORMATION_SPACING = 350
local MAX_ARC_ANGLE = 75 * math.pi / 180
--- 横排：近战一排在前、远程一排在后，面朝 facing（单位向量）。
function ____exports.lineSlots(self, anchor, facing, members, spacing)
    local side = {x = -facing.y, y = facing.x}
    local melee = __TS__ArrayFilter(
        members,
        function(____, member) return member.melee end
    )
    local ranged = __TS__ArrayFilter(
        members,
        function(____, member) return not member.melee end
    )
    local depth = #melee > 0 and #ranged > 0 and spacing / 2 or 0
    local slots = __TS__New(Map)
    local function placeRow(____, row, forward)
        local sorted = sortBy(
            nil,
            row,
            function(____, member) return project(nil, member.pos, anchor, side) end
        )
        __TS__ArrayForEach(
            sorted,
            function(____, member, index)
                local lateral = (index - (#sorted - 1) / 2) * spacing
                slots:set(member.id, {x = anchor.x + facing.x * forward + side.x * lateral, y = anchor.y + facing.y * forward + side.y * lateral})
            end
        )
    end
    placeRow(nil, melee, depth)
    placeRow(nil, ranged, -depth)
    return slots
end
--- 扇形：围着 center 排在 facing（单位向量，指向我方）一侧，近战占正面，远程往两翼排。
function ____exports.arcSlots(self, center, facing, members, radius, spacing)
    local angles = {}
    local ring = radius
    local step = arcStep(nil, ring, spacing)
    local index = 0
    while #angles < #members do
        do
            local offset = math.ceil(index / 2) * step * (index % 2 == 1 and 1 or -1)
            if math.abs(offset) > MAX_ARC_ANGLE then
                ring = ring + spacing
                step = arcStep(nil, ring, spacing)
                index = 0
                goto __continue9
            end
            angles[#angles + 1] = {angle = offset, radius = ring}
            index = index + 1
        end
        ::__continue9::
    end
    local melee = __TS__ArrayFilter(
        members,
        function(____, member) return member.melee end
    )
    local ranged = __TS__ArrayFilter(
        members,
        function(____, member) return not member.melee end
    )
    local slots = __TS__New(Map)
    local function place(____, group, spots)
        local sortedMembers = sortBy(
            nil,
            group,
            function(____, member) return angleOf(nil, member.pos, center, facing) end
        )
        local sortedSpots = sortBy(
            nil,
            spots,
            function(____, spot) return spot.angle end
        )
        __TS__ArrayForEach(
            sortedMembers,
            function(____, member, i)
                local spot = sortedSpots[i + 1]
                local direction = rotate(nil, facing, spot.angle)
                slots:set(member.id, {x = center.x + direction.x * spot.radius, y = center.y + direction.y * spot.radius})
            end
        )
    end
    place(
        nil,
        melee,
        __TS__ArraySlice(angles, 0, #melee)
    )
    place(
        nil,
        ranged,
        __TS__ArraySlice(angles, #melee)
    )
    return slots
end
return ____exports
