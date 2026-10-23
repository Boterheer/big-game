---@class class.sword: instance.item
local Sword = setmetatable({}, Item)
Sword.__index = Sword

local images = {
    Entity.constructImg("assets/katana.png", {
        { x = 0, y = 0, width = 4, height = 32 }
    }, 48, 48, 60),
    Entity.constructImg("assets/rapier.png", {
        { x = 0, y = 0, width = 10, height = 32 }
    }, 48, 48, 60)
}

Sword.editorImages = images
Sword.name = "sword"

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Sword.new(x, y, r, sx, sy, subType)
    ---@class instance.sword: class.sword
    local self = setmetatable(Item.new(x, y, r, sx, sy, 14, 24, images[subType], subType), Sword)

    self.destroyCollect = true
    self.heal = 0

    return self
end
---@param self instance.sword
function Sword:onCollected(by)
    by:collectSword(self)
end

Item:register(Sword)

return Sword