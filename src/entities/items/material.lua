---@class class.material: instance.item
local Material = setmetatable({}, Item)
Material.__index = Material

local images = {
    Entity.constructImg("assets/items/wood.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 60),
    Entity.constructImg("assets/items/silver.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 60)
}
local names = {
    "wood",
    "silver"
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

EDITOR_ADD_TILESET(Material, 3, 12, 96+18, 1, 1)
Item:register(Material)

return Material