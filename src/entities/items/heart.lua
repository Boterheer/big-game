---@class class.heart: instance.item
local Heart = setmetatable({}, Item)
Heart.__index = Heart

local heart = love.graphics.newImage("assets/particles/heart.png")

local images = {
    Entity.constructImg("assets/items/heart.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 60),
    Entity.constructImg("assets/items/silverHeart.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 60)
}

Heart.editorImages = images
Heart.name = "heart"

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Heart.new(x, y, r, sx, sy, subType)
    ---@class instance.heart: class.heart
    local self = setmetatable(Item.new(x, y, r, sx, sy, 14, 14, images[subType], subType), Heart)
    if subType == 2 then
        self.increaseMaxHealth = 1
        self.name = "silver heart"
    end
    return self
end
---@param self instance.heart
function Heart:onUsed(by)
    if Item.onUsed(self, by) then return true end
    if self.uses == 1 then self:poof() end
    for _ = 1, 5 do
        local scale = math.randomfloat(1, 2)
        PARTICLE_SPAWN(math.random(-by.width/2, by.width/2), math.random(-by.height/2, by.height/2), 0, scale, scale, heart, { 1,1,1 }, false, 2.5, 2.5, {
            startVy = -math.randomfloat(0.2, 0.4),
            shrinkMultX = 0.96, shrinkMultY = 0.96, shrinkDespawnScale = 0.02,
            bound = by
        })
    end
end

EDITOR_ADD_TILESET(Heart, 3, 12, 96, 1, 1)
Item:register(Heart)

return Heart