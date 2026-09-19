---@class class.heart: instance.item
local Heart = setmetatable({}, Item)
Heart.__index = Heart

local heart = love.graphics.newImage("assets/particles/heart.png")
local circle = love.graphics.newImage("assets/particles/circle.png")

local image = Entity.constructImg("assets/items/heart.png", {
    { x = 0, y = 0, width = 16, height = 16 }
}, 24, 24, 50)

Heart.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Heart.new(x, y, r, sx, sy, subType)
    ---@class instance.heart: class.heart
    local self = setmetatable(Item.new(x, y, r, sx, sy, 14, 14, image), Heart)

    self.name = "heart"

    return self
end
---@param self instance.heart
function Heart:onUsed(by)
    if Item.onUsed(self, by) then return true end
    local bounds = self:getBounds()
    for _ = 1, 30 do
        local scale = math.randomfloat(0.02, 0.06)
        local shrink = math.randomfloat(0.9, 0.94)
        PARTICLE_SPAWN(math.random(bounds.left, bounds.right), math.random(bounds.top, bounds.bottom), 0, scale, scale, circle, { 1,1,1 }, false, 128, 128, {
            shrinkMultX = shrink, shrinkMultY = shrink, shrinkDespawnScale = 0.003
        })
    end
    for _ = 1, 5 do
        local scale = math.randomfloat(1, 2)
        PARTICLE_SPAWN(math.random(bounds.left, bounds.right), math.random(bounds.top, bounds.bottom), 0, scale, scale, heart, { 1,1,1 }, false, 2.5, 2.5, {
            startVy = -math.randomfloat(0.2, 0.4),
            shrinkMultX = 0.96, shrinkMultY = 0.96, shrinkDespawnScale = 0.02
        })
    end
end

return Heart