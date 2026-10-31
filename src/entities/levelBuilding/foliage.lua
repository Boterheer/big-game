local images = {
    Entity.constructImg("assets/decos/vine.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, -10),
    Entity.constructImg("assets/decos/flower1.png", {
        { x = 0, y = 0, width = 3, height = 3 }
    }, 8, 8, 10),
    Entity.constructImg("assets/decos/flower2.png", {
        { x = 0, y = 0, width = 3, height = 3 }
    }, 8, 8, 10),
    Entity.constructImg("assets/decos/verity.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 10)
}

---@class class.foliage: instance.deco
local Foliage = setmetatable({}, Deco)
Foliage.__index = Foliage

Foliage.editorImages = images

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Foliage.new(x, y, r, sx, sy, subType)
    ---@class instance.foliage: class.foliage
    local self = setmetatable(Deco.new(x, y, r, sx, sy, 16, 16, images[subType], subType), Foliage)
    return self
end

return Foliage