---@class class.pickaxe: instance.item
local Pickaxe = setmetatable({}, Item)
Pickaxe.__index = Pickaxe

local images = {
    Entity.constructImg("assets/pickaxe/iron.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 60)
}

Pickaxe.editorImages = images
Pickaxe.name = "pickaxe"

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Pickaxe.new(x, y, r, sx, sy, subType)
    ---@class instance.pickaxe: class.pickaxe
    local self = setmetatable(Item.new(x, y, r, sx, sy, 14, 14, images[subType], subType), Pickaxe)

    self.logUses = false
    self.used = -math.huge
    self.pointToMouse = true
    self.heal = 0
    self.uses = -1
    self.hover = nil

    return self
end
---@param self instance.pickaxe
function Pickaxe:playerHold(ply)
    self.hover = nil
    self.changeCursor = nil
    local mx, my = WORLD_MOUSE_POSITION.X, WORLD_MOUSE_POSITION.Y
    local cols = Entity:getEntitiesAt(mx, my)
    for col in pairs(cols) do
        local dx, dy = ply.x-col.x, ply.y-col.y
        if col.flags.block and (dx*dx+dy*dy < 96*96) then
            self.changeCursor = "mine"
            self.hover = col
            break
        end
    end
end
---@param self instance.pickaxe
function Pickaxe:onUsed(by)
    if Item.onUsed(self, by) then return true end
    if not self.hover then return end
    self.used = TIME
    self.hover:hurt(by, 10)
end
---@param self instance.pickaxe
function Pickaxe:playerDraw(ply)
    local o1 = 1-math.min((TIME-self.used)/20, 1)
    Item.draw(self, nil, nil, o1*math.sign(self.sy)*1.1, 0.5, 0.5)
end

Item:register(Pickaxe)

return Pickaxe