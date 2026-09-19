---@class class.jumpcoil: instance.item
local Jumpcoil = setmetatable({}, Item)
Jumpcoil.__index = Jumpcoil

local heart = love.graphics.newImage("assets/particles/heart.png")
local circle = love.graphics.newImage("assets/particles/circle.png")

local image = Entity.constructImg("assets/items/jumpcoil.png", {
    { x = 0, y = 0, width = 16, height = 16 }
}, 24, 24, 50)

Jumpcoil.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Jumpcoil.new(x, y, r, sx, sy, subType)
    ---@class instance.jumpcoil: class.jumpcoil
    local self = setmetatable(Item.new(x, y, r, sx, sy, 14, 14, image), Jumpcoil)

    self.name = "jumpcoil"
    self.heal = 0

    return self
end
---@param self instance.heart
function Jumpcoil:onUsed(by)
    if Item.onUsed(self, by) then return true end
    by.vy = -1.6
    by.falling = false
    by.groundLevel = by.y
end

return Jumpcoil