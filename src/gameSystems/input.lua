---@alias inputId
---| "a"
---| "b"
---| "c"
---| "d"
---| "e"
---| "f"
---| "g"
---| "h"
---| "i"
---| "j"
---| "k"
---| "l"
---| "m"
---| "n"
---| "o"
---| "p"
---| "q"
---| "r"
---| "s"
---| "t"
---| "u"
---| "v"
---| "w"
---| "x"
---| "y"
---| "z"
---| "0"
---| "1"
---| "2"
---| "3"
---| "4"
---| "5"
---| "6"
---| "7"
---| "8"
---| "9"
---| "space"
---| "!"
---| "\""
---| "#"
---| "$"
---| "&"
---| "'"
---| "("
---| ")"
---| "*"
---| "+"
---| ","
---| "-"
---| "."
---| "/"
---| ":"
---| ";"
---| "<"
---| "="
---| ">"
---| "?"
---| "@"
---| "["
---| "\\"
---| "]"
---| "^"
---| "_"
---| "`"
---| "up"
---| "down"
---| "left"
---| "right"
---| "home"
---| "end"
---| "pageup"
---| "pagedown"
---| "insert"
---| "backspace"
---| "tab"
---| "clear"
---| "return"
---| "delete"
---| "f1"
---| "f2"
---| "f3"
---| "f4"
---| "f5"
---| "f6"
---| "f7"
---| "f8"
---| "f9"
---| "f10"
---| "f11"
---| "f12"
---| "num0"
---| "num1"
---| "num2"
---| "num3"
---| "num4"
---| "num5"
---| "num6"
---| "num7"
---| "num8"
---| "num9"
---| "num."
---| "num+"
---| "num-"
---| "num*"
---| "num/"
---| "numenter"
---| "numlock"
---| "capslock"
---| "scrolllock"
---| "rshift"
---| "lshift"
---| "rctrl"
---| "lctrl"
---| "ralt"
---| "lalt"
---| "rgui"
---| "lgui"
---| "mode"
---| "application"
---| "pause"
---| "escape"
---| "help"
---| "printscreen"
---| "sysreq"
---| "menu"
---| "volumeup"
---| "volumedown"
---| "mouse1"
---| "mouse2"
---| "mouse3"
---| "mouse4"
---| "mouse5"
---| "wheelup"
---| "wheeldown"
---| "NONE"

local down = {}
local pressed = {}
local released = {}

local fullscreen = false
local setFullscreen = love.window.setFullscreen
function love.keypressed(key)
    if key == "f11" then
        fullscreen = not fullscreen
        setFullscreen(fullscreen)
        return
    end
    if key == "f2" then
        love.graphics.captureScreenshot("screenShot.png")
        SCREEN_LOG("screenshot taken!", { 0,0,1 })
        return
    end

    down[key] = true
    pressed[key] = true
end
function love.keyreleased(key)
    down[key] = nil
    released[key] = true
end

function love.mousepressed(_, _, btn)
    down["mouse"..btn] = true
    pressed["mouse"..btn] = true
end
function love.mousereleased(_, _, btn)
    down["mouse"..btn] = nil
    released["mouse"..btn] = true
end
function love.wheelmoved(_, y)
    pressed["wheel"..((y > 0) and "up" or "down")] = true
end

---@param key inputId
---@return boolean
function INPUT_CHECK_PRESSED(key)
    return pressed[key] or false
end
---@param key inputId
---@return boolean
function INPUT_CHECK_RELEASED(key)
    return released[key] or false
end
---@param key inputId
---@return boolean
function INPUT_CHECK(key)
    return down[key] or false
end
---@param neg inputId
---@param pos inputId
---@return number
function INPUT_AXIS(neg, pos)
    return ((down[pos] or pressed[pos]) and 1 or 0)-((down[neg] or pressed[neg]) and 1 or 0)
end
---@return {[inputId]:true}
function INPUT_PRESSED_KEYS()
    return pressed
end

return function ()
    pressed = {}
    released = {}
end