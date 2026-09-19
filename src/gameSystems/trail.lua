local trails = {}

---@param ent instance.entity
---@param startWidth number
---@param widthMultAdd number
---@param decay number
---@param color [number, number, number]
function ADD_TRAIL(ent, startWidth, widthMultAdd, decay, color)
    local tr = trails[ent] or {}
    tr[#tr+1] = { x=ent.x, y=ent.y, width=startWidth, startWidth=startWidth, widthMultAdd=widthMultAdd, widthMult=0, decay=decay, color=color }
    trails[ent] = tr
end

local poly = love.graphics.polygon
local circ = love.graphics.circle
local setColor = love.graphics.setColor
return {
    update = function ()
        for ent, trail in pairs(trails) do
            for i = #trail, 1, -1 do
                local pos = trail[i] 
                pos.width = pos.width - pos.decay
                pos.widthMult = pos.widthMult + pos.widthMultAdd
                if pos.widthMult > 1 then pos.widthMult = 1 end
                if pos.width <= 0 then table.remove(trail, i) end
            end
            if #trail == 0 then trails[ent] = nil end
        end
    end,
    draw = function ()
        for ent, trail in pairs(trails) do
            for i = #trail, 1, -1 do
                local pos = trail[i]
                setColor(pos.color[1], pos.color[2], pos.color[3])
                local hW = pos.width*pos.widthMult/2
                local posBef = trail[i+1] or { x=ent.x, y=ent.y, width=pos.startWidth, widthMult=1 }
                local hWbef = posBef.width*posBef.widthMult/2
                local dx, dy = pos.x-posBef.x, pos.y-posBef.y
                local len = math.sqrt(dx*dx+dy*dy)
                if len > 0 then
                    local dxSide, dySide = -dy/len, dx/len
                    poly("fill",
                        (pos.x+dxSide*hW)*GAME_SCALE, (pos.y+dySide*hW)*GAME_SCALE,
                        (posBef.x+dxSide*hWbef)*GAME_SCALE, (posBef.y+dySide*hWbef)*GAME_SCALE,
                        (posBef.x-dxSide*hWbef)*GAME_SCALE, (posBef.y-dySide*hWbef)*GAME_SCALE,
                        (pos.x-dxSide*hW)*GAME_SCALE, (pos.y-dySide*hW)*GAME_SCALE
                    )
                    circ("fill", pos.x*GAME_SCALE, pos.y*GAME_SCALE, hW*GAME_SCALE)
                    circ("fill", posBef.x*GAME_SCALE, posBef.y*GAME_SCALE, hWbef*GAME_SCALE)
                end
            end
        end
        setColor(1, 1, 1)
    end
}