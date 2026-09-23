local trails = {}
local trailSegments = {}

---@param ent instance.entity
---@param startWidth number
---@param widthMultAdd number
---@param decay number
---@param color [number, number, number]
function TRAIL_BEGIN(ent, startWidth, widthMultAdd, decay, color)
    if trails[ent] then return end
    local tr = { startX=ent.x, startY=ent.y, startWidth=startWidth, widthMultAdd=widthMultAdd, decay=decay, color=color }
    trails[ent] = tr
end
---@param ent instance.entity
function TRAIL_END(ent)
    local tr = trails[ent]
    if not tr then return end
    trails[ent] = nil
end
---@param ent instance.entity
function HAS_TRAIL(ent)
    return trails[ent] or false
end
function TRAIL_CLEAR()
    trails = {}
    trailSegments = {}
end

local poly = love.graphics.polygon
local circ = love.graphics.circle
local setColor = love.graphics.setColor
return {
    update = function ()
        for ent, trail in pairs(trails) do
            local tr = trailSegments[trail] or {}
            tr[#tr+1] = { x=ent.x, y=ent.y, width=trail.startWidth, widthMult=0 }
            trailSegments[trail] = tr
        end
        for trail, segments in pairs(trailSegments) do
            for i = #segments, 1, -1 do
                local segment = segments[i]
                segment.widthMult = segment.widthMult + trail.widthMultAdd
                if segment.widthMult > 1 then segment.widthMult = 1 end
                segment.width = segment.width - trail.decay
                if segment.width <= 0 then table.remove(segments, i) end
            end
            if #segments == 0 then trailSegments[trail] = nil end
        end
    end,
    draw = function ()
        for trail, segments in pairs(trailSegments) do
            setColor(trail.color[1], trail.color[2], trail.color[3])
            for i = #segments, 1, -1 do
                local segment = segments[i]
                local hW = segment.width*segment.widthMult/2*(1+SMOOTHED_SONGPULSE*0.8)
                local segmentBef = segments[i + 1] or segment
                local hWbef = segmentBef.width*segmentBef.widthMult/2
                local dx, dy = segment.x-segmentBef.x, segment.y-segmentBef.y
                local len = math.sqrt(dx*dx+dy*dy)
                if len > 0 then
                    local dxSide, dySide = -dy/len, dx/len
                    poly("fill",
                        (segment.x+dxSide*hW)*GAME_SCALE, (segment.y+dySide*hW)*GAME_SCALE,
                        (segmentBef.x+dxSide*hWbef)*GAME_SCALE, (segmentBef.y+dySide*hWbef)*GAME_SCALE,
                        (segmentBef.x-dxSide*hWbef)*GAME_SCALE, (segmentBef.y-dySide*hWbef)*GAME_SCALE,
                        (segment.x-dxSide*hW)*GAME_SCALE, (segment.y-dySide*hW)*GAME_SCALE
                    )
                    circ("fill", segment.x*GAME_SCALE, segment.y*GAME_SCALE, hW*GAME_SCALE)
                    circ("fill", segmentBef.x*GAME_SCALE, segmentBef.y*GAME_SCALE, hWbef*GAME_SCALE)
                end
            end
        end
        setColor(1, 1, 1)
    end
}