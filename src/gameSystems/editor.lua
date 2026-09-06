local Character = require("src.entities.character")
local Grass = require("src.entities.grass")
local brushes = {
    [0] = { Character },
    [1] = { Grass }
}
---@type [number, number, number]
local brush = {0, 1, 1}
---@alias placedEnt { x: number, y: number, r: number, sx: number, sy: number, brush: [number, number, number] }
---@type placedEnt[]
local placed = {}
local active = true

local QUAD_SIZE = 128
---@type {[string]: {[placedEnt]: true}}
local placedHash = {}

---@param x number
---@param y number
---@return string
local function toKey(x, y)
    return x..","..y
end

---@param ent placedEnt
local function addToPlacedQuad(ent)
    local key = toKey(math.floor(ent.x/QUAD_SIZE), math.floor(ent.y/QUAD_SIZE))
    local q = placedHash[key] or {}
    q[ent] = true
    placedHash[key] = q
end
---@param ent placedEnt
local function removeFromPlacedQuad(ent)
    local key = toKey(math.floor(ent.x/QUAD_SIZE), math.floor(ent.y/QUAD_SIZE))
    local q = placedHash[key] or {}
    q[ent] = nil
    placedHash[key] = q
end
---@param x number
---@param y number
---@param width number
---@param height number
---@return { x: number, y: number }[]
local function getQuadsInRect(x, y, width, height)
    local qSize = QUAD_SIZE
    local hWidth, hHeight = width/2, height/2
    local minX, maxX, minY, maxY = math.floor((x-hWidth)/qSize), math.floor((x+hWidth)/qSize), math.floor((y-hHeight)/qSize), math.floor((y+hHeight)/qSize)
    local result = {}
    for qY = minY, maxY do
        for qX = minX, maxX do
            result[#result+1] = { x = qX, y = qY }
        end
    end
    return result
end

function IS_EDITOR_ACTIVE()
    return active
end
function EDITOR_SWITCH()
    active = not active
    if active then
        Entity:clearAll()
        for i = 1, #placed do
            addToPlacedQuad(placed[i])
        end
        return
    end
    for i = 1, #placed do
        local ent = placed[i]
        local entBrush = ent.brush
        local class = brushes[entBrush[1]][entBrush[2]]
        class.new(ent.x, ent.y, ent.r, ent.sx, ent.sy, entBrush[3])
    end
    Entity:levelStarted()
    placedHash = {}
end

local lgDraw = love.graphics.draw
return {
    load = function ()
        
    end,
    update = function ()
        local speed = INPUT_KEYDOWN("x") and 8 or 2.4
        CAMERA_POSITION.x, CAMERA_POSITION.y = CAMERA_POSITION.x + INPUT_KEYAXIS("left", "right") * speed, CAMERA_POSITION.y + INPUT_KEYAXIS("up", "down") * speed

        if INPUT_MOUSEPRESSED(1) then
            local new = {
                x = WORLD_MOUSE_POSITION.X, y = WORLD_MOUSE_POSITION.Y,
                r = 0,
                sx = 1, sy = 1,
                brush = {brush[1], brush[2], brush[3]}
            }
            addToPlacedQuad(new)
            placed[#placed+1] = new
        end
        if INPUT_MOUSEDOWN(2) then
            local ents = placedHash[toKey(math.floor(WORLD_MOUSE_POSITION.X/QUAD_SIZE), math.floor(WORLD_MOUSE_POSITION.Y/QUAD_SIZE))]
            if ents then
                for ent in pairs(ents) do
                    local dx, dy = WORLD_MOUSE_POSITION.X-ent.x, WORLD_MOUSE_POSITION.Y-ent.y
                    local dist2 = dx*dx + dy*dy
                    if dist2 < 8*8 then
                        removeFromPlacedQuad(ent)
                        for i = 1, #placed do
                            if placed[i] == ent then table.remove(placed, i) break end
                        end
                    end
                end
            end
        end
    end,
    draw = function ()
        local quads = getQuadsInRect(CAMERA_POSITION.x, CAMERA_POSITION.y, GAME_SIZE.WIDTH+QUAD_SIZE*2, GAME_SIZE.HEIGHT+QUAD_SIZE*2)
        for i = 1, #quads do
            local qKey = quads[i]
            local q = placedHash[toKey(qKey.x, qKey.y)]
            if q then
                for ent in pairs(q) do
                    local entBrush = ent.brush
                    local img = brushes[entBrush[1]][entBrush[2]].editorImages[entBrush[3]]
                    local imgQ = img.quads[1]
                    lgDraw(img.image, imgQ.quad, ent.x*GAME_SCALE, ent.y*GAME_SCALE, ent.r, ent.sx*GAME_SCALE, ent.sy*GAME_SCALE, imgQ.width/2, imgQ.height/2)
                end
            end
        end
    end,
    uiDraw = function ()
        local current = brushes[brush[1]][brush[2]].editorImages[brush[3]]
        local q = current.quads[1]
        lgDraw(current.image, q.quad, MOUSE_POSITION.X*GAME_SCALE, MOUSE_POSITION.Y*GAME_SCALE, 0, GAME_SCALE, GAME_SCALE, q.width/2, q.height/2)
    end,
    switchCategory = function (category)
        if brushes[category] then brush[1] = category end
        brush[2] = 1
        brush[3] = 1
    end,
    cycleBrush = function (y)
        if INPUT_KEYDOWN("lshift") then
            brush[3] = (brush[3] - 1 + y) % #brushes[brush[1]][brush[2]].editorImages + 1
            return
        end
        brush[2] = (brush[2] - 1 + y) % #brushes[brush[1]] + 1
    end
}
