---@class class.fireCannon: instance.item
local FireCannon = setmetatable({}, Item)
FireCannon.__index = FireCannon

local Fireball = require("src.entities.projectiles.fireball")

local image = Entity.constructImg("assets/items/fireCannon.png", {
    { x = 0, y = 0, width = 16, height = 8 }
}, 24, 24, 60)

FireCannon.editorImages = { image }
FireCannon.name = "firecannon"

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function FireCannon.new(x, y, r, sx, sy, subType)
    ---@class instance.fireCannon: class.fireCannon
    local self = setmetatable(Item.new(x, y, r, sx, sy, 14, 14, image, subType), FireCannon)

    self.logUses = false
    self.heal = 0
    self.pointToMouse = true
    self.changeCursor = "shoot"

    self.category = 2

    self.uses = -1

    return self
end
---@param self instance.fireCannon
function FireCannon:onUsed(by)
    if Item.onUsed(self, by) then return true end
    if self.uses == 1 then self:poof() end

    local fire = Fireball.new(self.x, self.y, math.sign(self.sy), by)
    local diff = math.angledifference(self.rotation, (self.sy < 0) and math.pi or 0)*math.sign(self.sy)
    fire.vy = fire.vy + diff*3 + by.vy
    fire.vx = ((math.pi/2-math.abs(diff))/(math.pi/2))*fire.moveSpeed*2*fire.direction + by.vx
end

Item:register(FireCannon)

return FireCannon