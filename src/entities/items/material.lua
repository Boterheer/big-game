---@class class.material: instance.item
local Material = setmetatable({}, Item)
Material.__index = Material

local images = {
    Entity.constructImg("assets/items/materials/wood.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 60),
    Entity.constructImg("assets/items/materials/silver.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 60),
    Entity.constructImg("assets/items/materials/shatteredFire.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 60),
    Entity.constructImg("assets/items/materials/iron.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 60)
}
local names = {
    "wood",
    "silver",
    "shattered fire",
    "iron"
}

Material.editorImages = images
Material.name = "material"

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Material.new(x, y, r, sx, sy, subType)
    ---@class instance.heart: class.heart
    local self = setmetatable(Item.new(x, y, r, sx, sy, 14, 14, images[subType], subType), Material)
    self.name = names[subType]
    self.useable = false
    return self
end

Item:register(Material)

return Material