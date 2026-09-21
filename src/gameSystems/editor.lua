local Character = require("src.entities.characters.character")
local Ground = require("src.entities.levelBuilding.ground")
local Foliage = require("src.entities.levelBuilding.foliage")
local Enemy = require("src.entities.enemies.enemy")
local ShootingEnemy = require("src.entities.enemies.shootingEnemy")
local StationaryEnemy = require("src.entities.enemies.stationaryEnemy")
local Robot = require("src.entities.enemies.robot")
local Flamewall = require("src.entities.bosses.flamewall")
local Heart = require("src.entities.items.heart")
local BreakableBlock = require("src.entities.levelBuilding.breakableBlock")
local Jumpcoil = require("src.entities.items.jumpcoil")
local FireCannon = require("src.entities.items.fireCannon")
local brushes = {
    [0] = { Character },
    [1] = { Ground, BreakableBlock },
    [2] = { Enemy, ShootingEnemy, StationaryEnemy, Robot },
    [3] = { Foliage },
    [4] = { Flamewall },
    [5] = { Heart, Jumpcoil, FireCannon }
}
---@type [number, number, number]
local brush = {0, 1, 1}
local uid = 0
---@alias placedEnt { x: number, y: number, r: number, sx: number, sy: number, brush: [number, number, number], uid: number }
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
        FreezeFrames = 0
        Entity:clearAll()
        if SONG_OVERRIDE then SONG_OVERRIDE.song:stop() SONG_OVERRIDE = nil end
        PARTICLE_CLEAR()
        TRAIL_CLEAR()
        CLEAR_SCREEN_LOG()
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
    Entity:applyContents()
    Entity:stackNpcs()
    Entity:levelStarted()
    placedHash = {}
end
local save = love.filesystem.write
function love.quit()
    local file = "return{"
    for i = 1, #placed do
        local ent = placed[i]
        file=file.."{x="..ent.x..",y="..ent.y..",r="..ent.r..",sx="..ent.sx..",sy="..ent.sy..",brush={"..ent.brush[1]..","..ent.brush[2]..","..ent.brush[3].."},uid="..ent.uid.."},"
    end
    file = file.."}"
    save("level", file)
end

local px, py = 0, 0
local r = 0
local sx, sy = 1, 1
local placing = false

local lgDraw = love.graphics.draw
local read = love.filesystem.read
return {
    load = function ()
        local level = read("level")
        if not level then return end
        placed = load(level)()
        for i = 1, #placed do
            addToPlacedQuad(placed[i])
            uid = math.max(placed[i].uid, uid)
        end
        uid = uid + 1
    end,
    update = function ()
        local speed = INPUT_CHECK("lshift") and 8 or 2.4
        CAMERA_POSITION.x, CAMERA_POSITION.y = CAMERA_POSITION.x + INPUT_AXIS("a", "d") * speed, CAMERA_POSITION.y + INPUT_AXIS("w", "s") * speed

        local newPx, newPy = WORLD_MOUSE_POSITION.X, WORLD_MOUSE_POSITION.Y
        local accurate = INPUT_CHECK("lalt")
        if not accurate then
            newPx, newPy = math.floor(newPx/16)*16+8, math.floor(newPy/16)*16+8
        end
        local diffPx, diffPy = newPx-px, newPy-py
        if INPUT_CHECK("r") then
            r = r + diffPx/16*math.rad(45)
        end
        if INPUT_CHECK("f") then
            sx, sy = sx + diffPx/16, sy + diffPy/16
        end
        if INPUT_CHECK_PRESSED("t") then
            r = 0
            sx, sy = 1, 1
        end

        local hoveringEnts = {}
        local quad = placedHash[toKey(math.floor(newPx/QUAD_SIZE), math.floor(newPy/QUAD_SIZE))]
        if quad then
            for ent in pairs(quad) do
                local left, right, top, bottom = ent.x-8, ent.x+8, ent.y-8, ent.y+8
                if (newPx > left) and (newPx < right) and (newPy > top) and (newPy < bottom) then
                    hoveringEnts[#hoveringEnts+1] = ent
                end
            end
        end

        if not INPUT_CHECK("mouse1") then placing = false end
        if (not placing) or ((not accurate) and ((diffPx ~= 0) or (diffPy ~= 0))) then
            px, py = newPx, newPy
            local overlap = false
            if not INPUT_CHECK("lalt") then
                for i = 1, #hoveringEnts do
                    local ent = hoveringEnts[i]
                    if ent.brush[1] == brush[1] then overlap = true break end
                end
            end
            if INPUT_CHECK("mouse1") and (not overlap) then
                local new = {
                    x = px, y = py,
                    r = r,
                    sx = sx, sy = sy,
                    brush = {brush[1], brush[2], brush[3]},
                    uid = uid
                }
                uid = uid + 1
                addToPlacedQuad(new)
                placed[#placed+1] = new
                placing = true
            end
        end
        if INPUT_CHECK("mouse2") then
            for i = 1, #hoveringEnts do
                local ent = hoveringEnts[i]
                if ent.brush[1] == brush[1] then
                    removeFromPlacedQuad(ent)
                    for placedI = 1, #placed do
                        if placed[placedI] == ent then table.remove(placed, placedI) break end
                    end
                end
            end
        end
    end,
    draw = function ()
        local quads = getQuadsInRect(CAMERA_POSITION.x, CAMERA_POSITION.y, GAME_SIZE.WIDTH+QUAD_SIZE*2, GAME_SIZE.HEIGHT+QUAD_SIZE*2)
        local toDraw = {}
        for i = 1, #quads do
            local qKey = quads[i]
            local q = placedHash[toKey(qKey.x, qKey.y)]
            if q then
                for ent in pairs(q) do
                    toDraw[#toDraw+1] = ent
                end
            end
        end
        ---@param a placedEnt
        ---@param b placedEnt
        table.sort(toDraw, function (a, b)
            local aImg = brushes[a.brush[1]][a.brush[2]].editorImages[a.brush[3]]
            local bImg = brushes[b.brush[1]][b.brush[2]].editorImages[b.brush[3]]
            return ((aImg.zIndex == bImg.zIndex) and (a.uid < b.uid)) or (aImg.zIndex < bImg.zIndex)
        end)
        love.graphics.setColor(1, 1, 1, 0.5)
        for i = 1, #toDraw do
            local ent = toDraw[i]
            local entBrush = ent.brush
            local img = brushes[entBrush[1]][entBrush[2]].editorImages[entBrush[3]]
            local imgQ = img.quads[1]
            lgDraw(img.image, imgQ.quad, ent.x*GAME_SCALE, ent.y*GAME_SCALE, ent.r, ent.sx*GAME_SCALE, ent.sy*GAME_SCALE, imgQ.width/2, imgQ.height/2)
        end
        love.graphics.setColor(1, 1, 1, 1)
    end,
    uiDraw = function ()
        local current = brushes[brush[1]][brush[2]].editorImages[brush[3]]
        local q = current.quads[1]
        lgDraw(current.image, q.quad, (px-CAMERA_POSITION.x)*GAME_SCALE, (py-CAMERA_POSITION.y)*GAME_SCALE, r, sx*GAME_SCALE, sy*GAME_SCALE, q.width/2, q.height/2)
    end,
    switchCategory = function (category)
        if brushes[category] then brush[1] = category end
        brush[2] = 1
        brush[3] = 1
    end,
    cycleBrush = function (y)
        if INPUT_CHECK("lshift") then
            brush[3] = (brush[3] - 1 + y) % #brushes[brush[1]][brush[2]].editorImages + 1
            return
        end
        brush[2] = (brush[2] - 1 + y) % #brushes[brush[1]] + 1
    end
}
