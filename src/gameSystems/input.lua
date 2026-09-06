---@alias keyboardKey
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

local keysDown = {}
local keysPressed = {}
local keysReleased = {}

local fullscreen = false
local setFullscreen = love.window.setFullscreen
function love.keypressed(key)
    if key == "f11" then
        fullscreen = not fullscreen
        setFullscreen(fullscreen)
        return
    end

    keysDown[key] = true
    keysPressed[key] = true
end
function love.keyreleased(key)
    keysDown[key] = nil
    keysReleased[key] = true
end

---@alias mouseButton
---| `1`
---| `2`
---| `3`

local buttonsDown = {}
local buttonsPressed = {}
local buttonsReleased = {}
local wheel = 0

function love.mousepressed(_, _, btn)
    buttonsDown[btn] = true
    buttonsPressed[btn] = true
end
function love.mousereleased(_, _, btn)
    buttonsDown[btn] = nil
    buttonsReleased[btn] = true
end
function love.wheelmoved(_, y)
    wheel = y
end

---@param key keyboardKey
---@return boolean
function INPUT_KEYPRESSED(key)
    return keysPressed[key] or false
end
---@param key keyboardKey
---@return boolean
function INPUT_KEYRELEASED(key)
    return keysReleased[key] or false
end
---@param key keyboardKey
---@return boolean
function INPUT_KEYDOWN(key)
    return keysDown[key] or false
end
---@param neg keyboardKey
---@param pos keyboardKey
---@return number
function INPUT_KEYAXIS(neg, pos)
    return (keysDown[pos] and 1 or 0)-(keysDown[neg] and 1 or 0)
end

---@param button mouseButton
---@return boolean
function INPUT_MOUSEPRESSED(button)
    return buttonsPressed[button] or false
end
---@param button mouseButton
---@return boolean
function INPUT_MOUSERELEASED(button)
    return buttonsReleased[button] or false
end
---@param button mouseButton
---@return boolean
function INPUT_MOUSEDOWN(button)
    return buttonsDown[button] or false
end
---@return number
function INPUT_WHEELMOVED()
    return wheel
end

return function ()
    keysPressed = {}
    keysReleased = {}
    buttonsPressed = {}
    buttonsReleased = {}
    wheel = 0
end