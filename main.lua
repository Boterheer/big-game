love.graphics.setDefaultFilter("nearest", "nearest")
love.graphics.setLineStyle("rough")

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

local updateInput = require("src.gameSystems.input")
local particles = require("src.gameSystems.particle")
require("src.entityBase.entity")
require("src.entityBase.player")
require("src.entityBase.block")
require("src.entityBase.deco")
require("src.entityBase.npc")
require("src.entityBase.projectile")
local editor = require("src.gameSystems.editor")

GAME_RESOLUTION = { WIDTH = 1920, HEIGHT = 1080 }
GAME_SCALE = 4
GAME_SIZE = { WIDTH = GAME_RESOLUTION.WIDTH/GAME_SCALE, HEIGHT = GAME_RESOLUTION.HEIGHT/GAME_SCALE }
---@type { x: number, y: number }
CAMERA_POSITION = { x = 0, y = -256 }
---@type { red: number, green: number, blue: number }
BACKGROUND_COLOR = { red = 36/255, green = 140/255, blue = 240/255}
---@type { X: number, Y: number }
MOUSE_POSITION = { X = 0, Y = 0 }
---@type { X: number, Y: number }
WORLD_MOUSE_POSITION = { X = 0, Y = 0 }
---@type number
FreezeFrames = 0
---@type number
TimeScale = 1
function love.load()
    editor.load()
end
local function update()
    WORLD_MOUSE_POSITION.X, WORLD_MOUSE_POSITION.Y = MOUSE_POSITION.X+CAMERA_POSITION.x, MOUSE_POSITION.Y+CAMERA_POSITION.y

    if INPUT_CHECK_PRESSED("e") then EDITOR_SWITCH() end

    local added = TimeScale + ((INPUT_CHECK_PRESSED("r") and 1 or 0)-(INPUT_CHECK_PRESSED("f") and 1 or 0))*0.1
    if added >= 0.1 then TimeScale = added end
    print(TimeScale)

    if IS_EDITOR_ACTIVE() then
        local kPressed = INPUT_CHECK_PRESSED
        local pressedNums = {}
        if kPressed("0") then pressedNums[#pressedNums+1] = 0
        elseif kPressed("1") then pressedNums[#pressedNums+1] = 1
        elseif kPressed("2") then pressedNums[#pressedNums+1] = 2
        elseif kPressed("3") then pressedNums[#pressedNums+1] = 3
        elseif kPressed("4") then pressedNums[#pressedNums+1] = 4
        elseif kPressed("5") then pressedNums[#pressedNums+1] = 5
        elseif kPressed("6") then pressedNums[#pressedNums+1] = 6
        elseif kPressed("7") then pressedNums[#pressedNums+1] = 7
        elseif kPressed("8") then pressedNums[#pressedNums+1] = 8
        elseif kPressed("9") then pressedNums[#pressedNums+1] = 9
        end
        for i = 1, #pressedNums do editor.switchCategory(pressedNums[i]) end
        local wheel = INPUT_AXIS("wheelup", "wheeldown")
        if wheel then editor.cycleBrush(wheel) end
        editor.update()
        particles.update()

        updateInput()
    else
        FreezeFrames = FreezeFrames - 1
        if FreezeFrames < 0 then
            Entity:updateAll()
            particles.update()
            updateInput()
        end

        if CAMERA_POSITION.y > -256 then CAMERA_POSITION.y = -256 end
    end
end
local function render()
    if IS_EDITOR_ACTIVE() then
        editor.draw()
    else
        Entity:drawAll()
    end
    particles.draw()
end
local function uiRender()
    if IS_EDITOR_ACTIVE() then
        editor.uiDraw()
    end
end
local accum = 0
FPS = 120
---@type number
TIME = 0
local tarDt = 1/FPS
function love.update(dt)
    accum = accum + dt
    local tarDtScaled = tarDt/TimeScale
    while accum > tarDtScaled do
        update()
        TIME = TIME + 1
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
local canvas = love.graphics.newCanvas(GAME_RESOLUTION.WIDTH, GAME_RESOLUTION.HEIGHT)
local push, pop = love.graphics.push, love.graphics.pop
local setCanvas = love.graphics.setCanvas
local translate = love.graphics.translate
local draw = love.graphics.draw
local clear = love.graphics.clear
function love.draw()
    clear()
    push()
        setCanvas(canvas)
        translate(GAME_RESOLUTION.WIDTH/2, GAME_RESOLUTION.HEIGHT/2)
        clear(BACKGROUND_COLOR.red, BACKGROUND_COLOR.green, BACKGROUND_COLOR.blue)
        push()
            translate(-CAMERA_POSITION.x*GAME_SCALE, -CAMERA_POSITION.y*GAME_SCALE)
            render()
        pop()
        uiRender()
        setCanvas()
    pop()

    draw(canvas, windowSize.width/2, windowSize.height/2, 0, scale, scale, GAME_RESOLUTION.WIDTH/2, GAME_RESOLUTION.HEIGHT/2)
end

function love.mousemoved(x, y)
    MOUSE_POSITION.X, MOUSE_POSITION.Y = (x-windowSize.width/2)/scale/GAME_SCALE, (y-windowSize.height/2)/scale/GAME_SCALE
end