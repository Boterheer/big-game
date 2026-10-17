local tilesets = {}

---@type [string, number, number]
local brush = {"", 1, 1}

local function registerTileset(tileset)
    local name = tileset.name
    local tileW, tileH = tileset.tileWidth, tileset.tileHeight
    local rowSize = tileset.width
    local gap = tileset.tileGap
    local tiles = tileset.tiles
    local specialCase = tileset.specialCase
    local self = {}
    self.x, self.y = tileset.x-GAME_SIZE.WIDTH/2, tileset.y-GAME_SIZE.HEIGHT/2+12
    self.name = name
    local lastPx, lastPy = 0, 0
    for i = 1, #tiles do
        local t = tiles[i]
        local class = require("src.entities."..t)
        local posX = (i-1)%rowSize
        local posY = math.floor((i-1)/rowSize)
        lastPx, lastPy = posX*(tileW+gap), posY*(tileH+gap)+12
        self[#self+1] = {
            class = class,
            layer = name,
            x = self.x+lastPx+tileW/2, y = self.y+lastPy+tileH/2
        }
    end
    for i = 1, #specialCase do
        local t = specialCase[i]
        local class = require("src.entities."..t[1])
        self[#self+1] = {
            class = class,
            layer = name,
            x = self.x+lastPx+t[2], y = self.y+lastPy+t[3]
        }
    end
    brush[1] = name
    tilesets[name] = self
end

local dir = love.filesystem.getDirectoryItems("assets/tilesets")
for i = 1, #dir do
    local name = dir[i]
    local data = require("assets.tilesets."..name:sub(1, #name-4))
    registerTileset(data)
end

local uid = 0
---@alias placedEnt { x: number, y: number, r: number, sx: number, sy: number, brush: [string, number, number], uid: number, content: table[], inContent: table, trigger: table[], spawned: table, value: number, textValue: string, h: number, s: number, v: number, a: number }
---@type placedEnt[]
local placed = {}
local active = true
local mode = "place"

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
    if not ent then return end
    local key = toKey(math.floor(ent.x/QUAD_SIZE), math.floor(ent.y/QUAD_SIZE))
    local q = placedHash[key] or {}
    q[ent] = true
    placedHash[key] = q
end
---@param ent placedEnt
local function removeFromPlacedQuad(ent)
    if not ent then return end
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
local editingText = false
local loadPrompt = nil
function EDITOR_SWITCH()
    if editingText or loadPrompt then return end

    TIME = 0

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
        local class = tilesets[entBrush[1]][entBrush[2]].class
        local spawned = class.new(ent.x, ent.y, ent.r, ent.sx, ent.sy, entBrush[3])
        local red, green, blue = HSV(ent.h, ent.s, ent.v)
        spawned.color = { red,green,blue, ent.a }
        ent.spawned = spawned
    end
    for i = 1, #placed do
        local ent = placed[i]
        local spawned = ent.spawned
        spawned.value = ent.value
        spawned.textValue = ent.textValue
        spawned.inContainer = ent.inContent and ent.inContent.spawned or nil
        spawned.contains = {}
        for cI = 1, #ent.content do
            spawned.contains[#spawned.contains+1] = ent.content[cI].spawned
        end
        table.sort(ent.trigger, function (a, b)
            local aDx, aDy = ent.x-a.x, ent.y-a.y
            local bDx, bDy = ent.x-b.x, ent.y-b.y
            local aD = aDx*aDx + aDy*aDy
            local bD = bDx*bDx + bDy*bDy
            return aD>bD
        end)
        for tI = 1, #ent.trigger do
            local t = ent.trigger[tI].spawned
            spawned.trigger[#spawned.trigger+1] = t
            local triggeredBy = t.triggeredBy
            triggeredBy[#triggeredBy+1] = spawned
            table.sort(triggeredBy, function (a, b)
                local aDx, aDy = t.x-a.x, t.y-a.y
                local bDx, bDy = t.x-b.x, t.y-b.y
                local aD = aDx*aDx + aDy*aDy
                local bD = bDx*bDx + bDy*bDy
                return aD<bD
            end)
        end
    end
    Entity:applyContents()
    Entity:stackNpcs()
    Entity:levelStarted()
    placedHash = {}
end
local campaignName = "AIpocalypse"
local levelName = "newUntitledLevel"
love.filesystem.createDirectory(campaignName)
local save = love.filesystem.write
local function saveLevel()
    local file = "return{"
    for i = 1, #placed do
        local ent = placed[i]
        local trigger = ""
        local triggers = ent.trigger
        for tI = 1, #triggers do trigger = trigger..triggers[tI].uid.."," end
        file=file.."{x="..ent.x..",y="..ent.y..",r="..ent.r..",sx="..ent.sx..",sy="..ent.sy..",h="..ent.h..",s="..ent.s..",v="..ent.v..",a="..ent.a..",brush={\""..ent.brush[1].."\","..ent.brush[2]..","..ent.brush[3].."},uid="..ent.uid..",inContent="..((ent.inContent) and (ent.inContent.uid) or "nil")..",content={},trigger={"..trigger.."},value="..ent.value..",textValue=\""..ent.textValue.."\"},"
    end
    file = file.."}"
    save(campaignName.."/"..levelName, file)
end
local link = {}
local selected = nil
local function clearLevel()
    placed = {}
    placedHash = {}
    selected = nil
    link = {}
    uid = 0
    CAMERA_POSITION.x = 0
    CAMERA_POSITION.y = -256
end
local function loadLevel(data)
    clearLevel()
    placed = data
    for i = 1, #placed do
        local ent = placed[i]
        addToPlacedQuad(ent)
        uid = math.max(ent.uid, uid)
        for cI = 1, #placed do
            local content = placed[cI]
            if ent.inContent and (content.uid == ent.inContent) then ent.inContent = content content.content[#content.content+1] = ent end
            local triggers = ent.trigger
            for tI = 1, #triggers do
                if content.uid == triggers[tI] then triggers[tI] = content end
            end
        end
    end
    uid = uid + 1
end
function love.quit()
    saveLevel()
end
function love.errorhandler(msg)
    saveLevel()
    print(msg)
    love.timer.sleep(10)
end

local px, py = 0, 0
local r = 0
local sx, sy = 1, 1
local placing = false
local backSpaceCd = 0

function love.textinput(txt)
    if loadPrompt then
        loadPrompt = loadPrompt..txt
        return
    end
    if not editingText then return end
    if not selected then return end
    selected.textValue = selected.textValue..txt
end

local showTilesets = false
local dragging = false
local lgDraw = love.graphics.draw
local lgClear = love.graphics.clear
local setColor = love.graphics.setColor
local line = love.graphics.line
local lineW = love.graphics.setLineWidth
local circ = love.graphics.circle
local lgPrint = love.graphics.print
local lgRect = love.graphics.rectangle
local read = love.filesystem.read
local bToInt = {[true]=1,[false]=0}
local editHsv = false
local editHsvChannel = 0

local function layerCheck(ent)
    return ent.brush[1] == brush[1]
end

return {
    update = function ()
        if loadPrompt then
            backSpaceCd = backSpaceCd - 1
            if INPUT_CHECK_PRESSED("backspace") and (#loadPrompt > 0) then
                backSpaceCd = 60
                loadPrompt = string.sub(loadPrompt, 1, #loadPrompt-1)
            end
            if INPUT_CHECK("backspace") and (backSpaceCd < 0) and (#loadPrompt > 0) then
                backSpaceCd = 4
                loadPrompt = string.sub(loadPrompt, 1, #loadPrompt-1)
            end
            if INPUT_CHECK_PRESSED("return") then
                levelName = loadPrompt
                loadPrompt = nil
                local data = read(campaignName.."/"..levelName) or "return{}"
                loadLevel(load(data)())
            end
            return
        end
        if not (editingText or selected) then
            if not showTilesets then
                if INPUT_CHECK_PRESSED("z") then mode = "place" end
                if INPUT_CHECK_PRESSED("x") then mode = "select" end
                if INPUT_CHECK_PRESSED("c") then mode = "link" end
                if INPUT_CHECK_PRESSED("v") then mode = "edit" end
                if INPUT_CHECK_PRESSED("m") then clearLevel() end
                if INPUT_CHECK_PRESSED("l") then loadPrompt = "" end
                local speed = INPUT_CHECK("lshift") and 8 or 2.4
                CAMERA_POSITION.x, CAMERA_POSITION.y = CAMERA_POSITION.x + INPUT_AXIS("a", "d") * speed, CAMERA_POSITION.y + INPUT_AXIS("w", "s") * speed
            end
            if INPUT_CHECK_PRESSED("space") and (mode == "place") then showTilesets = not showTilesets end
        end
        if showTilesets then
            if INPUT_CHECK_RELEASED("mouse1") then
                for name, tileset in pairs(tilesets) do
                    for i = 1, #tileset do
                        local data = tileset[i]
                        local diffX, diffY = data.x-MOUSE_POSITION.X, data.y-MOUSE_POSITION.Y
                        if (math.abs(diffX) < 4) and (math.abs(diffY) < 4) then
                            brush[1] = name
                            brush[2] = i
                            brush[3] = 1
                            showTilesets = false
                            return
                        end
                    end
                end
            end
            return
        end

        local pxBef, pyBef = px, py
        px, py = WORLD_MOUSE_POSITION.X, WORLD_MOUSE_POSITION.Y
        local accurate = INPUT_CHECK("lalt")
        if not accurate then
            px, py = math.floor(px/16)*16+8, math.floor(py/16)*16+8
        end
        local diffPx, diffPy = px-pxBef, py-pyBef

        local hoveringEnts = {}
        local quad = placedHash[toKey(math.floor(WORLD_MOUSE_POSITION.X/QUAD_SIZE), math.floor(WORLD_MOUSE_POSITION.Y/QUAD_SIZE))]
        if quad then
            for ent in pairs(quad) do
                local left, right, top, bottom = ent.x-8, ent.x+8, ent.y-8, ent.y+8
                if (WORLD_MOUSE_POSITION.X > left) and (WORLD_MOUSE_POSITION.X < right) and (WORLD_MOUSE_POSITION.Y > top) and (WORLD_MOUSE_POSITION.Y < bottom) then
                    hoveringEnts[#hoveringEnts+1] = ent
                end
            end
        end

        if mode == "place" then

        if INPUT_CHECK("r") then
            r = r + diffPx/16*math.pi/4
        end
        if INPUT_CHECK("f") then
            sx, sy = sx + diffPx/16, sy + diffPy/16
        end
        if INPUT_CHECK_PRESSED("t") then
            r = 0
            sx, sy = 1, 1
        end

        if not INPUT_CHECK("mouse1") then placing = false end
        if accurate then
            if not placing then
                if INPUT_CHECK_PRESSED("mouse1") then
                    link = { x=px, y=py, ent=hoveringEnts[1] }
                end
                if INPUT_CHECK_RELEASED("mouse1") then
                    local dx, dy = link.x-px, link.y-py
                    local contents = nil
                    if dx*dx+dy*dy > 8*8 then contents=link.ent end
                    local new = {
                        x = px, y = py,
                        h = 0, s = 0, v = 1, a = 1,
                        r = r,
                        sx = sx, sy = sy,
                        brush = {brush[1], brush[2], brush[3]},
                        inContent = contents,
                        content = {},
                        uid = uid,
                        trigger = {},
                        value = 0,
                        textValue = "text"
                    }
                    if contents then
                        contents.content[#contents.content+1] = new
                    end
                    uid = uid + 1
                    addToPlacedQuad(new)
                    placed[#placed+1] = new
                end
            end
        else
            local overlap = false
            for i = 1, #hoveringEnts do
                local ent = hoveringEnts[i]
                if layerCheck(ent) then overlap = true break end
            end
            if INPUT_CHECK("mouse1") and (not overlap) then
                local new = {
                    x = px, y = py,
                    h = 0, s = 0, v = 1, a = 1,
                    r = r,
                    sx = sx, sy = sy,
                    brush = {brush[1], brush[2], brush[3]},
                    content = {},
                    uid = uid,
                    trigger = {},
                    value = 0,
                    textValue = "text"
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
                if layerCheck(ent) then
                    removeFromPlacedQuad(ent)
                    if ent.inContent then
                        for contentI = 1, #ent.inContent.content do
                            if ent.inContent.content[contentI] == ent then
                                table.remove(ent.inContent.content, contentI)
                                break
                            end
                        end
                        ent.inContent = nil
                    end
                    for contentI = 1, #ent.content do
                        ent.content[contentI].inContent = nil
                    end
                    for placedI = #placed, 1, -1 do
                        local placedEnt = placed[placedI]
                        for tI = 1, #placedEnt.trigger do
                            if placedEnt.trigger[tI] == ent then table.remove(placedEnt.trigger, tI) end
                        end
                        if placedEnt == ent then table.remove(placed, placedI) end
                    end
                end
            end
        end

        end

        if mode == "select" then
            if selected then
                if dragging then
                    selected.x, selected.y = px, py
                    if INPUT_CHECK("f") then
                        selected.sx = selected.sx + diffPx/16
                        selected.sy = selected.sy + diffPy/16
                    end
                    if INPUT_CHECK("r") then
                        selected.r = selected.r + diffPx/16*math.pi/4
                    end
                    if INPUT_CHECK_PRESSED("t") then
                        selected.sx, selected.sy = 1, 1
                        selected.r = 0
                        selected.h, selected.s, selected.v, selected.a = 0, 0, 1, 1
                    end
                elseif INPUT_CHECK("h") then
                    editHsvChannel = (editHsvChannel + INPUT_AXIS("wheelup", "wheeldown"))%4
                    local change = diffPx/16*0.1
                    if editHsvChannel == 0 then selected.h = selected.h + change
                    elseif editHsvChannel == 1 then selected.s = selected.s + change
                    elseif editHsvChannel == 2 then selected.v = selected.v + change
                    else selected.a = selected.a + change end
                else
                    local dx, dy =
                        bToInt[INPUT_CHECK_PRESSED("right")]-bToInt[INPUT_CHECK_PRESSED("left")],
                        bToInt[INPUT_CHECK_PRESSED("down")]-bToInt[INPUT_CHECK_PRESSED("up")]

                    if INPUT_CHECK("f") then
                        local step = INPUT_CHECK("lalt") and 0.1 or INPUT_CHECK("lctrl") and 0.25 or INPUT_CHECK("lshift") and 4 or 0.5
                        selected.sx, selected.sy = selected.sx + dx*step, selected.sy + dy*step
                    elseif INPUT_CHECK("r") then
                        local step = INPUT_CHECK("lalt") and 16 or INPUT_CHECK("lctrl") and 8 or 4
                        selected.r = selected.r + dx * math.pi/step
                    else
                        local step = INPUT_CHECK("lalt") and 1 or INPUT_CHECK("lctrl") and 4 or 8
                        selected.x, selected.y = selected.x + dx*step, selected.y + dy*step
                    end
                end

                if INPUT_CHECK_PRESSED("mouse1") then
                    local distX, distY = selected.x-WORLD_MOUSE_POSITION.X, selected.y-WORLD_MOUSE_POSITION.Y
                    dragging = (math.abs(distX) < 8) and (math.abs(distY) < 8)
                    if not dragging then
                        addToPlacedQuad(selected)
                        selected = nil
                    end
                end
                if INPUT_CHECK_RELEASED("mouse1") then dragging = false end
            else
                if INPUT_CHECK_PRESSED("mouse1") then
                    selected = hoveringEnts[1]
                    removeFromPlacedQuad(selected)
                end
            end
        end

        if mode == "link" then
            if selected then
                if INPUT_CHECK_RELEASED("mouse1") then
                    if hoveringEnts[1] and (hoveringEnts[1] ~= selected) then
                        selected.trigger[#selected.trigger+1] = hoveringEnts[1]
                    end
                    selected = nil
                end
            else
                if INPUT_CHECK_PRESSED("mouse1") then
                    selected = hoveringEnts[1]
                end
                if INPUT_CHECK("mouse2") then
                    if hoveringEnts[1] then hoveringEnts[1].trigger = {} end
                end
            end
        end

        if mode == "edit" then
            if editingText then
                if selected then
                    if INPUT_CHECK_PRESSED("return") then editingText = false end
                    backSpaceCd = backSpaceCd - 1
                    if INPUT_CHECK_PRESSED("backspace") and (#selected.textValue > 0) then
                        backSpaceCd = 60
                        selected.textValue = string.sub(selected.textValue, 1, #selected.textValue-1)
                    end
                    if INPUT_CHECK("backspace") and (backSpaceCd < 0) and (#selected.textValue > 0) then
                        backSpaceCd = 4
                        selected.textValue = string.sub(selected.textValue, 1, #selected.textValue-1)
                    end
                end
            else selected = hoveringEnts[1] end
            if selected then
                local precision = (INPUT_CHECK("lalt") and INPUT_CHECK("lctrl")) and 0.1 or INPUT_CHECK("lalt") and 0.001 or INPUT_CHECK("lctrl") and 4 or 1
                selected.value = selected.value + INPUT_AXIS("wheeldown", "wheelup") * precision
                if INPUT_CHECK_PRESSED("mouse1") then
                    editingText = true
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
            local aImg = tilesets[a.brush[1]][a.brush[2]].class.editorImages[a.brush[3]]
            local bImg = tilesets[b.brush[1]][b.brush[2]].class.editorImages[b.brush[3]]
            return ((aImg.zIndex == bImg.zIndex) and (a.uid < b.uid)) or (aImg.zIndex < bImg.zIndex)
        end)
        lineW(4)
        for i = 1, #toDraw do
            local ent = toDraw[i]
            local red, green, blue = HSV(ent.h, ent.s, ent.v)
            setColor(red, green, blue, 0.5*ent.a)
            local entBrush = ent.brush
            local img = tilesets[entBrush[1]][entBrush[2]].class.editorImages[entBrush[3]]
            local imgQ = img.quads[1]
            lgDraw(img.image, imgQ.quad, ent.x*GAME_SCALE, ent.y*GAME_SCALE, ent.r, ent.sx*GAME_SCALE, ent.sy*GAME_SCALE, imgQ.width/2, imgQ.height/2)
            local contents = ent.inContent
            if contents then
                line(ent.x*GAME_SCALE, ent.y*GAME_SCALE, contents.x*GAME_SCALE, contents.y*GAME_SCALE)
            end
            local trigger = ent.trigger
            for tI = 1, #trigger do
                local t = trigger[tI]
                if math.abs(ent.x-t.x) > math.abs(ent.y-t.y) then
                    line(ent.x*GAME_SCALE, ent.y*GAME_SCALE, t.x*GAME_SCALE, ent.y*GAME_SCALE)
                    line(t.x*GAME_SCALE, ent.y*GAME_SCALE, t.x*GAME_SCALE, t.y*GAME_SCALE)
                else
                    line(ent.x*GAME_SCALE, ent.y*GAME_SCALE, ent.x*GAME_SCALE, t.y*GAME_SCALE)
                    line(ent.x*GAME_SCALE, t.y*GAME_SCALE, t.x*GAME_SCALE, t.y*GAME_SCALE)
                end
                circ("fill", t.x*GAME_SCALE, t.y*GAME_SCALE, 3*GAME_SCALE)
            end
        end
        lineW(1)
        setColor(1, 1, 1, 1)

        if (mode == "select") and selected then
            local ent = selected
            local entBrush = ent.brush
            local img = tilesets[entBrush[1]][entBrush[2]].class.editorImages[entBrush[3]]
            local imgQ = img.quads[1]
            local red, green, blue = HSV(ent.h, ent.s, ent.v)
            setColor(red, green, blue, ent.a)
            lgDraw(img.image, imgQ.quad, ent.x*GAME_SCALE, ent.y*GAME_SCALE, ent.r, ent.sx*GAME_SCALE, ent.sy*GAME_SCALE, imgQ.width/2, imgQ.height/2)
            setColor(1, 1, 1, 1)
        end
    end,
    uiDraw = function ()
        if showTilesets then
            lgClear(0.4, 0.4, 0.4)
            for name, tileset in pairs(tilesets) do
                lgPrint(name, tileset.x*GAME_SCALE, tileset.y*GAME_SCALE, 0, GAME_SCALE, GAME_SCALE)
                for i = 1, #tileset do
                    local data = tileset[i]
                    local class = data.class
                    local img = class.editorImages[1]
                    local quad = img.quads[1]
                    lgDraw(img.image, quad.quad, data.x*GAME_SCALE, data.y*GAME_SCALE, 0, GAME_SCALE, GAME_SCALE, quad.width/2, quad.height/2)
                end
            end
            return
        end
        if loadPrompt then
            local x, y = -GAME_RESOLUTION.WIDTH/2+4*GAME_SCALE, GAME_RESOLUTION.HEIGHT/2-22*GAME_SCALE
            lgRect("fill", x, y, GAME_RESOLUTION.WIDTH-8*GAME_SCALE, 16*GAME_SCALE)
            setColor(0, 0, 0)
            lgPrint(loadPrompt, x+4*GAME_SCALE, y+4*GAME_SCALE, 0, GAME_SCALE, GAME_SCALE)
            setColor(1, 1, 1)
            return
        end
        if mode == "select" then
            if selected then
                lgPrint("hsv:\n"..
                ((editHsvChannel == 0) and "-" or "")..selected.h.."\n"..
                ((editHsvChannel == 1) and "-" or "")..selected.s.."\n"..
                ((editHsvChannel == 2) and "-" or "")..selected.v.."\n"..
                ((editHsvChannel == 3) and "-" or "")..selected.a,
                -GAME_RESOLUTION.WIDTH/2 + 2*GAME_SCALE, -GAME_RESOLUTION.HEIGHT/2 + 12*GAME_SCALE, 0, GAME_SCALE, GAME_SCALE)
            end
            return
        end
        if mode == "edit" then
            if selected then
                lgPrint(editingText and selected.textValue or selected.value, (px-CAMERA_POSITION.x)*GAME_SCALE, (py-CAMERA_POSITION.y)*GAME_SCALE, 0, GAME_SCALE, GAME_SCALE)
            end
            return
        end
        if INPUT_CHECK("mouse2") then return end
        local current = (mode == "place") and tilesets[brush[1]][brush[2]].class.editorImages[brush[3]]
        if not current then return end
        local q = current.quads[1]
        lgDraw(current.image, q.quad, (px-CAMERA_POSITION.x)*GAME_SCALE, (py-CAMERA_POSITION.y)*GAME_SCALE, r, sx*GAME_SCALE, sy*GAME_SCALE, q.width/2, q.height/2)
    end,
    cycleBrush = function (y)
        if y == 0 then return end
        brush[3] = (brush[3] - 1 + y) % #tilesets[brush[1]][brush[2]].class.editorImages + 1
    end
}
