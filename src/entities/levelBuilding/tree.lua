local images = {
    Entity.constructImg("assets/trees/oak.png", {
        { x = 0, y = 0, width = 48, height = 80 }
    }, 52, 84, 1),
    Entity.constructImg("assets/trees/birch.png", {
        { x = 0, y = 0, width = 48, height = 80 }
    }, 52, 84, 1)
}

---@class class.tree: instance.resource
local Foliage = setmetatable({}, Resource)
Foliage.__index = Foliage

Foliage.editorImages = images

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Foliage.new(x, y, r, sx, sy, subType)
    ---@class instance.tree: class.tree
    local self = setmetatable(Resource.new(x, y, r, sx, sy, 16, 64, images[subType], subType), Foliage)
    self.sprOffY = -2
    self.drops = { { "material",1 }, { "material",1 }, { "material",1 } }
    self.y = self.y + 8
    return self
end

return Foliage