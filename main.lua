love.graphics.setDefaultFilter("nearest", "nearest")
love.graphics.setLineStyle("rough")
love.mouse.setVisible(false)

local cursorImg = love.graphics.newImage("assets/cursor.png")
local cursors = {
    default = love.graphics.newQuad(2, 2, 12, 12, cursorImg),
    shoot = love.graphics.newQuad(2+14, 2, 12, 12, cursorImg),
    grapple = love.graphics.newQuad(2, 2+14, 12, 12, cursorImg),
    mine = love.graphics.newQuad(2+14, 2+14, 12, 12, cursorImg)
}
Cursor = "default"

---Returns the sign of `x`.
---@param x number
---@return integer
function math.sign(x)
    return x > 0 and 1 or x < 0 and -1 or 0
end
---Returns a float between `m` and `n`
---@param m number
---@param n number
function math.randomfloat(m, n)
    return m + math.random() * (n-m)
end
local pi, tau = math.pi, math.pi*2
function math.angledifference(a, b)
    return (a - b + pi) % tau - pi
end
---Converts HSV to RGB
---@param h number
---@param s number
---@param v number
---@return number, number, number
function HSV(h, s, v)
    if s <= 0 then return v,v,v end
    h = h*6
    local c = v*s
    local x = (1-math.abs((h%2)-1))*c
    local m,r,g,b = (v-c), 0, 0, 0
    if h < 1 then
        r, g, b = c, x, 0
    elseif h < 2 then
        r, g, b = x, c, 0
    elseif h < 3 then
        r, g, b = 0, c, x
    elseif h < 4 then
        r, g, b = 0, x, c
    elseif h < 5 then
        r, g, b = x, 0, c
    else
        r, g, b = c, 0, x
    end
    return r+m, g+m, b+m
end
function LOAD_SONG(path)
    local song = love.audio.newSource(path, "stream")
    local data = love.sound.newSoundData(path)

    local sampleCount = data.getSampleCount and data:getSampleCount() or data:getCount()
    local channels = data:getChannelCount()

    local peak = 0.0

    for i = 0, sampleCount - 1 do
        local amplitude = 0
        for c = 1, channels do
            amplitude = amplitude + math.abs(data:getSample(i, c))
        end
        peak = math.max(peak, amplitude)
    end

    return { song=song, data=data, peak=peak, rate=data:getSampleRate(), channels=channels, sampleCount=sampleCount }
end

local glyphs = "'*=/í1234567890+-.abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!?,:()[]{} "
FONT = love.graphics.newImageFont("assets/font.png", glyphs)
GAME_RESOLUTION = { WIDTH = 1920, HEIGHT = 1080 }
GAME_SCALE = 4
GAME_SIZE = { WIDTH = GAME_RESOLUTION.WIDTH/GAME_SCALE, HEIGHT = GAME_RESOLUTION.HEIGHT/GAME_SCALE }

require("src.gameSystems.inventory")
local updateInput = require("src.gameSystems.input")
local particles = require("src.gameSystems.particle")
local trails = require("src.gameSystems.trail")
require("src.entityBase.entity")
require("src.entityBase.projectile")
require("src.entityBase.player")
require("src.entityBase.block")
require("src.entityBase.deco")
require("src.entityBase.npc")
require("src.entityBase.item")
require("src.entityBase.boss")
require("src.entityBase.trigger")
require("src.entityBase.resource")
require("src.entityBase.chain")
local editor = require("src.gameSystems.editor")

SONG_OVERRIDE = nil

local background = {
    { image = love.graphics.newImage("assets/background/sun.png"), rgb = { 1,1,1 }, speed = 0, speedY = 0, offY = 0 },
    { image = love.graphics.newImage("assets/background/clouds.png"), rgb = { 1,1,1 }, speed = 0.1, speedY = 0, offY = 0 },
    { image = love.graphics.newImage("assets/background/mountains2.png"), rgb = { 1,1,1 }, speed = 0.4, speedY = 0.4, offY = 0 },
    { image = love.graphics.newImage("assets/background/mountains.png"), rgb = { 1,1,1 }, speed = 0.6, speedY = 0.8, offY = 0 },
}

local songs = {
    ["assets/music/convenience_store.mp3"] = 0.4, --- Best song ever btw, character's favorite song to listen to
    ["assets/music/flow.mp3"] = 0.13, --- Flow is a great song :)
    ["assets/music/happy_go_lively.mp3"] = 0.3,
    ["assets/music/relaxed_scene.mp3"] = 2
}

local playlist = {}

for songPath, volume in pairs(songs) do
    local song = LOAD_SONG(songPath)
    song.song:setVolume(volume)
    playlist[#playlist+1] = song
end

local currentI = 1
local current = playlist[currentI]
current.song:play()

---@type { x: number, y: number }
CAMERA_POSITION = { x = 0, y = -256 }
---@type number?
CamMin = nil
---@type number?
CamMax = nil
---@type { x: number?, y: number? }
NEXT_CAMERA_POSITION = {}
---@type { red: number, green: number, blue: number }
BACKGROUND_COLOR = { red = 80/255, green = 160/255, blue = 245/255}
---@type { X: number, Y: number }
MOUSE_POSITION = { X = 0, Y = 0 }
---@type { X: number, Y: number }
WORLD_MOUSE_POSITION = { X = 0, Y = 0 }
---@type number
SONGPULSE = 0
---@type number
SMOOTHED_SONGPULSE = 0
---@type number
FreezeFrames = 0
---@type number
TimeScale = 1
CameraShakeIntensity = 0
CameraShakeRate = 0
CameraShake = 0

local logs = {}
---@param txt string
---@param color [number, number, number]
function SCREEN_LOG(txt, color)
    logs[#logs+1] = { txt=txt, color=color, life = 240 }
end
function CLEAR_SCREEN_LOG()
    logs = {}
end

local curShakeX, curShakeY = 0, 0
function love.load()
    local laser = love.graphics.newImage("assets/particles/beam.png")
    local pixel = love.graphics.newImage("assets/particles/pixel.png")

    local laserPulse = 0.4

    ---@param source instance.entity
    ---@param fromX number
    ---@param fromY number
    ---@param toX number
    ---@param toY number
    ---@param effectWidth number
    ---@param laserWidth number
    ---@param chargeMult number
    ---@param rgb [number, number, number]
    ---@param fromPlayer boolean
    ---@param damage number
    ---@param onSpawn function?
    ---@param unParryable boolean?
    function SPAWN_LASER(source, fromX, fromY, toX, toY, effectWidth, laserWidth, chargeMult, rgb, fromPlayer, damage, onSpawn, unParryable)
        local dx, dy = toX-fromX, toY-fromY
        local length = math.sqrt(dx*dx + dy*dy)
        local x, y = (fromX+toX)/2, (fromY+toY)/2
        local r = math.atan2(dy, dx) + math.pi/2
        local sx, sy = effectWidth, length/256

        PARTICLE_SPAWN(x, y, r, sx, sy, laser, rgb, true, 128, 128, {
            background = true,
            shrinkMultX = chargeMult,shrinkDespawnScale = 0.01, pulse = laserPulse,
            onDespawn = function ()
                if onSpawn then onSpawn() end
                PARTICLE_SPAWN(x, y, r, sx, sy, laser, rgb, true, 128, 128, {
                    background = true,
                    scaleStartVx = 0.05, fade = 0.02, pulse = laserPulse
                })
                PARTICLE_SPAWN(x, y, r, laserWidth, sy*256, pixel, rgb, false, 0.5, 0.5, {
                    background = true,
                    fade = 0.02
                })
                PARTICLE_SPAWN(x, y, r, laserWidth/256, sy, laser, { 1,1,1 }, true, 128, 128, {
                    alpha = 0.5, fade = 0.02,
                    background = true
                })

                local nx, ny = dx/length, dy/length
                local addX, addY = -ny * laserWidth/2, nx * laserWidth/2

                local hit1 = Entity:getEntitiesOnLine(fromX+addX, fromY+addY, toX+addX, toY+addY)
                local hit2 = Entity:getEntitiesOnLine(fromX-addX, fromY-addY, toX-addX, toY-addY)
                local hit =  {}
                for ent in pairs(hit1) do hit[ent] = true end
                for ent in pairs(hit2) do hit[ent] = true end
                for ent in pairs(hit) do
                    if ent.flags.player then ent:hurt(source, damage, unParryable) end
                    if ent.flags.block then ent:onHit(source, { x=0, y=0 }) end
                end
            end
        })
    end
    ---@param source instance.entity
    ---@param fromX number
    ---@param fromY number
    ---@param toX number
    ---@param toY number
    ---@param effectWidth number
    ---@param laserWidth number
    ---@param rgb [number, number, number]
    ---@param fromPlayer boolean
    ---@param damage number
    ---@param unParryable boolean?
    function SPAWN_LASER_INSTANT(source, fromX, fromY, toX, toY, effectWidth, laserWidth, rgb, fromPlayer, damage, unParryable)
        local dx, dy = toX-fromX, toY-fromY
        local length = math.sqrt(dx*dx + dy*dy)
        local x, y = (fromX+toX)/2, (fromY+toY)/2
        local r = math.atan2(dy, dx) + math.pi/2
        local sx, sy = effectWidth, length/256

        PARTICLE_SPAWN(x, y, r, sx, sy, laser, rgb, true, 128, 128, {
            background = true,
            lifetime = 2, pulse = laserPulse
        })
        PARTICLE_SPAWN(x, y, r, laserWidth, sy*256, pixel, rgb, false, 0.5, 0.5, {
            background = true,
            lifetime = 2
        })
        PARTICLE_SPAWN(x, y, r, laserWidth/256, sy, laser, { 1,1,1 }, true, 128, 128, {
            alpha = 0.5,
            background = true,
            lifetime = 2
        })

        local nx, ny = dx/length, dy/length
        local addX, addY = -ny * laserWidth/2, nx * laserWidth/2

        local hit1 = Entity:getEntitiesOnLine(fromX+addX, fromY+addY, toX+addX, toY+addY)
        local hit2 = Entity:getEntitiesOnLine(fromX-addX, fromY-addY, toX-addX, toY-addY)
        local hit =  {}
        for ent in pairs(hit1) do hit[ent] = true end
        for ent in pairs(hit2) do hit[ent] = true end
        for ent in pairs(hit) do
            if ent.flags.player then ent:hurt(source, damage, unParryable) end
            if ent.flags.block then ent:onHit(source, { x=0, y=0 }) end
        end
    end
    ---@param source instance.entity
    ---@param fromX number
    ---@param fromY number
    ---@param toX number
    ---@param toY number
    ---@param effectWidth number
    ---@param laserWidth number
    ---@param rgb [number, number, number]
    ---@param fromPlayer boolean
    ---@param damage number
    ---@param unParryable boolean?
    function SPAWN_LASER_END(source, fromX, fromY, toX, toY, effectWidth, laserWidth, rgb, fromPlayer, damage, unParryable)
        local dx, dy = toX-fromX, toY-fromY
        local length = math.sqrt(dx*dx + dy*dy)
        local x, y = (fromX+toX)/2, (fromY+toY)/2
        local r = math.atan2(dy, dx) + math.pi/2
        local sx, sy = effectWidth, length/256

        PARTICLE_SPAWN(x, y, r, sx, sy, laser, rgb, true, 128, 128, {
            background = true,
            fade=0.02, pulse = laserPulse
        })
        PARTICLE_SPAWN(x, y, r, laserWidth, sy*256, pixel, rgb, false, 0.5, 0.5, {
            background = true,
            fade=0.02
        })
        PARTICLE_SPAWN(x, y, r, laserWidth/256, sy, laser, { 1,1,1 }, true, 128, 128, {
            alpha = 0.5,
            background = true,
            fade = 0.02
        })

        local nx, ny = dx/length, dy/length
        local addX, addY = -ny * laserWidth/2, nx * laserWidth/2

        local hit1 = Entity:getEntitiesOnLine(fromX+addX, fromY+addY, toX+addX, toY+addY)
        local hit2 = Entity:getEntitiesOnLine(fromX-addX, fromY-addY, toX-addX, toY-addY)
        local hit =  {}
        for ent in pairs(hit1) do hit[ent] = true end
        for ent in pairs(hit2) do hit[ent] = true end
        for ent in pairs(hit) do
            if ent.flags.player then ent:hurt(source, damage, unParryable) end
            if ent.flags.block then ent:onHit(source, { x=0, y=0 }) end
        end
    end
end
local restart = 0
local function update()
    Cursor = "default"
    WORLD_MOUSE_POSITION.X, WORLD_MOUSE_POSITION.Y = MOUSE_POSITION.X+CAMERA_POSITION.x, MOUSE_POSITION.Y+CAMERA_POSITION.y

    local change = (INPUT_CHECK_PRESSED("f5") and 1 or 0)-(INPUT_CHECK_PRESSED("f6") and 1 or 0)
    if change ~= 0 then
        local added = TimeScale + change*0.1
        if added >= 0.1 then
            TimeScale = added
        end
        SCREEN_LOG("changed timescale! "..TimeScale, { 0,0,1 })
    end

    local cur = SONG_OVERRIDE and SONG_OVERRIDE or current
    if SONG_OVERRIDE then if not SONG_OVERRIDE.song:isPlaying() then SONG_OVERRIDE.song:play() current.song:stop() end elseif (not current.song:isPlaying()) or INPUT_CHECK_PRESSED("f4") then
        current.song:stop()
        currentI = currentI + 1
        currentI = ((currentI-1)%#playlist)+1
        current = playlist[currentI]
        current.song:play()
    end

    if cur.song:isPlaying() then
        local song, data = cur.song, cur.data
        local sampleI = math.floor(song:tell("seconds")*cur.rate)

        local amplitude = 0
        if sampleI >= 0 and sampleI < cur.sampleCount then
            for c = 1, cur.channels do
                amplitude = amplitude + math.abs(data:getSample(sampleI, c))
            end
        end

        SONGPULSE = amplitude/cur.peak
        SMOOTHED_SONGPULSE = SMOOTHED_SONGPULSE * 0.94
        if SMOOTHED_SONGPULSE < SONGPULSE - 0.2 then SMOOTHED_SONGPULSE = SONGPULSE end
    end

    if IS_EDITOR_ACTIVE() then
        local wheel = INPUT_AXIS("wheelup", "wheeldown")
        if wheel then editor.cycleBrush(wheel) end
        editor.update()

        if INPUT_CHECK_PRESSED("e") then EDITOR_SWITCH() end
        updateInput()

        TIME = TIME + 1
    elseif UI_ISOPEN() then
        if INPUT_CHECK_PRESSED("e") then EDITOR_SWITCH() end

        updateInput()
        for i = #logs, 1, -1 do
            local log = logs[i]
            log.life = log.life - 1
            if log.life < 0 then table.remove(logs, i) end
        end

        UI_UPDATE()
    else
        FreezeFrames = FreezeFrames - 1
        if FreezeFrames < 0 then
            CamMin = nil
            CamMax = nil
            NEXT_CAMERA_POSITION = {}
            Entity:updateAll()
            Boss:updateAll()
            Entity:postUpdateAll()
            particles.update()
            trails.update()

            if INPUT_CHECK_PRESSED("e") then EDITOR_SWITCH() end

            updateInput()
            CameraShake = CameraShake - 1
            if CameraShake > 0 then
                if (TIME % CameraShakeRate) == 0 then
                    curShakeX, curShakeY = math.randomfloat(-CameraShakeIntensity, CameraShakeIntensity), math.randomfloat(-CameraShakeIntensity, CameraShakeIntensity)
                end
            else
                curShakeX, curShakeY = 0, 0
            end
            for i = #logs, 1, -1 do
                local log = logs[i]
                log.life = log.life - 1
                if log.life < 0 then table.remove(logs, i) end
            end

            local cx, cy = NEXT_CAMERA_POSITION.x, NEXT_CAMERA_POSITION.y
            if cx then CAMERA_POSITION.x = cx end
            if cy then CAMERA_POSITION.y = cy end
            CAMERA_POSITION.x = CAMERA_POSITION.x + curShakeX
            CAMERA_POSITION.y = CAMERA_POSITION.y + curShakeY

            if CAMERA_POSITION.y > -256 then CAMERA_POSITION.y = -256 end
            if CamMin and (CAMERA_POSITION.x < CamMin) then CAMERA_POSITION.x = CamMin end
            if CamMax and (CAMERA_POSITION.x > CamMax) then CAMERA_POSITION.x = CamMax end

            local alive = false
            for _ in pairs(Player.players) do alive = true break end
            if not alive then
                restart = restart - 1
                if restart < 0 then
                    EDITOR_SWITCH()
                    EDITOR_SWITCH()
                end
            else
                restart = 240
            end

            TIME = TIME + 1
        end
    end
end
local setColor = love.graphics.setColor
local draw = love.graphics.draw
local lgPrint = love.graphics.print
love.graphics.setFont(FONT)
local function render(final)
    for i = 2, #background do
        local data = background[i]
        if not data.imgSize then data.imgSize = { x=data.image:getWidth(), y=data.image:getHeight() } end
        local bgX = CAMERA_POSITION.x - (CAMERA_POSITION.x*data.speed)%data.imgSize.x
        local bgY = CAMERA_POSITION.y - ((CAMERA_POSITION.y+256)*data.speedY)
        if final then setColor(data.rgb[1], data.rgb[2], data.rgb[3]) end
        draw(data.image, bgX, (bgY+data.offY), 0, 1, 1, data.imgSize.x/2, data.imgSize.y/2)
        draw(data.image, (bgX+data.imgSize.x), (bgY+data.offY), 0, 1, 1, data.imgSize.x/2, data.imgSize.y/2)
    end
    setColor(1, 1, 1)
    if IS_EDITOR_ACTIVE() then
        editor.draw()
    else
        if final then Entity:drawAll() else Entity:preDrawAll() end
    end
    particles.draw()
end
local tps = 0
local tpsMin = 0
local tpsMax = 0
local resetTps = 0
local function uiRender()
    if IS_EDITOR_ACTIVE() then
        editor.uiDraw()
    end
    UI_DRAW()
    for i = #logs, 1, -1 do
        local log = logs[i]
        setColor(log.color[1], log.color[2], log.color[3], log.life/60)
        lgPrint(log.txt, (-GAME_SIZE.WIDTH/2+2), (GAME_SIZE.HEIGHT/2-FONT:getHeight()-2 - (#logs-i) * (FONT:getHeight()+4)), 0, 1, 1, 0, 0)
    end
    setColor(1, 1, 1)
    lgPrint("min: "..tpsMin.." max: "..tpsMax.." avg: "..((tpsMin+tpsMax)/2).." tps: "..tps, -GAME_SIZE.WIDTH/2 + 6, -GAME_SIZE.HEIGHT/2 + 6, 0, 1, 1)
    draw(cursorImg, cursors[Cursor], MOUSE_POSITION.X+0.5, MOUSE_POSITION.Y+0.5, 0, 1, 1, 6, 6)
end
local accum = 0
FPS = 120
---@type number
TIME = 0
local tarDt = 1/FPS
function love.update(dt)
    resetTps = resetTps - dt
    tps = math.floor(1/dt)
    if resetTps < 0 then
        tpsMin, tpsMax = tps, tps
        resetTps = 10
    end
    if tps < tpsMin then tpsMin = tps end
    if tps > tpsMax then tpsMax = tps end
    accum = accum + dt
    local tarDtScaled = tarDt/TimeScale
    while accum > tarDtScaled do
        update()
        accum = accum - tarDtScaled
    end
end
---@type number
local scale
---@type { width: number, height: number }
local windowSize
function love.resize(w, h)
    windowSize = { width=w, height=h }
    scale = math.min(
        windowSize.width/GAME_RESOLUTION.WIDTH,
        windowSize.height/GAME_RESOLUTION.HEIGHT
    )
end
love.resize(love.graphics.getDimensions())
local returnedCanvas = love.graphics.newCanvas(1, 1)
local occlusionCanvas = love.graphics.newCanvas(GAME_RESOLUTION.WIDTH, GAME_RESOLUTION.HEIGHT)
local canvas = love.graphics.newCanvas(GAME_RESOLUTION.WIDTH, GAME_RESOLUTION.HEIGHT)
local uiCanvas = love.graphics.newCanvas(GAME_RESOLUTION.WIDTH, GAME_RESOLUTION.HEIGHT)
local push, pop = love.graphics.push, love.graphics.pop
local setCanvas = love.graphics.setCanvas
local translate = love.graphics.translate
local lgScale = love.graphics.scale
local clear = love.graphics.clear
local setShader = love.graphics.setShader
local sunGlintShader = love.graphics.newShader("assets/shaders/sunGlint.glsl")
local drawGlintShader = love.graphics.newShader("assets/shaders/drawSunGlint.glsl")
local glint = love.graphics.newImage("assets/particles/glint.png")
local sunPos = { (89+53/2)*GAME_SCALE, (53+53/2)*GAME_SCALE, 53/2*GAME_SCALE }
local rect = love.graphics.rectangle
local blendMode = love.graphics.setBlendMode
function love.draw()
    clear()
    push()
    -- Double-drawing!!! :( bad performance cost, but gives me the exact pixels that occlude the sun. I might later revisit for a better method
    -- But currently this will do since this game is pretty performant anyway.
        setCanvas(occlusionCanvas)
            translate(GAME_RESOLUTION.WIDTH/2, GAME_RESOLUTION.HEIGHT/2)
            lgScale(GAME_SCALE)
            clear()
            push()
                translate(-CAMERA_POSITION.x, -CAMERA_POSITION.y)
                render(false)
            pop()
        -- UI doesn't occlude, it's drawn seperately on top.
        setCanvas()
    pop()

    sunGlintShader:send("occlusionCanvas", occlusionCanvas)
    sunGlintShader:send("sunPos", sunPos)
    sunGlintShader:send("gameSize", { GAME_RESOLUTION.WIDTH, GAME_RESOLUTION.HEIGHT })

    setCanvas(returnedCanvas)
    clear()
    setShader(sunGlintShader)
    rect("fill", 0, 0, 1, 1)
    setShader()
    setCanvas()

    push()
        setCanvas(canvas)
        clear(BACKGROUND_COLOR.red, BACKGROUND_COLOR.green, BACKGROUND_COLOR.blue)
        push()
            draw(background[1].image, 0, 0, 0, GAME_SCALE, GAME_SCALE)
            translate(GAME_RESOLUTION.WIDTH/2, GAME_RESOLUTION.HEIGHT/2)
            lgScale(GAME_SCALE)
            translate(-CAMERA_POSITION.x, -CAMERA_POSITION.y)
            render(true)
        pop()
        drawGlintShader:send("drawData", returnedCanvas)
        drawGlintShader:send("radius", sunPos[3])
        drawGlintShader:send("transform", { sunPos[1], sunPos[2], -0.05 })
        drawGlintShader:send("scale", { 2.2*GAME_SCALE, 0.8*GAME_SCALE })
        setShader(drawGlintShader)
        setColor(0.8, 0.6, 0.05, 0.5)
        blendMode("add")
        draw(glint)
        blendMode("alpha")
        setColor(1, 1, 1, 1)
        setShader()
        setCanvas()
    pop()
    push()
        setCanvas(uiCanvas)
        translate(GAME_RESOLUTION.WIDTH/2, GAME_RESOLUTION.HEIGHT/2)
        lgScale(GAME_SCALE)
        clear()
        uiRender()
        setCanvas()
    pop()

    draw(canvas, windowSize.width/2, windowSize.height/2, 0, scale, scale, GAME_RESOLUTION.WIDTH/2, GAME_RESOLUTION.HEIGHT/2)
    draw(uiCanvas, windowSize.width/2, windowSize.height/2, 0, scale, scale, GAME_RESOLUTION.WIDTH/2, GAME_RESOLUTION.HEIGHT/2)
end

function love.mousemoved(x, y)
    MOUSE_POSITION.X, MOUSE_POSITION.Y = (x-windowSize.width/2)/scale/GAME_SCALE, (y-windowSize.height/2)/scale/GAME_SCALE
end