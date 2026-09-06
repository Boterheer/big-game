local image = Entity.constructImg("assets/character.png", {
    { x = 18*0, y = 0, width = 16, height = 16 },
    { x = 18*1, y = 0, width = 16, height = 16 },
    { x = 18*2, y = 0, width = 16, height = 16 },
    { x = 18*3, y = 0, width = 16, height = 16 },
    { x = 18*4, y = 0, width = 16, height = 16 },
    { x = 18*5, y = 0, width = 16, height = 16 }
}, 24, 24, 100)

---@class class.character: instance.player
local Character = setmetatable({}, Player)
Character.__index = Character

Character.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Character.new(x, y, r, sx, sy, subType)
    ---@class instance.character: class.character
    local self = setmetatable(Player.new(x, y, r, sx, sy, 14, 14, image, {
        left = "left", right = "right", up = "up", down = "down",
        jump = "z", run = "x"
    }, {
        speed = 1.2
    }), Character)
    self.sprOffY = -1
    return self
end

return Character