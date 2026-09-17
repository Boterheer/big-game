---@class class.enemy: instance.npc
local Enemy = setmetatable({}, Npc)
Enemy.__index = Enemy

local image = Entity.constructImg("assets/enemy.png", {
    { x = 0, y = 0, width = 16, height = 16 }
}, 24, 24, 50)

Enemy.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Enemy.new(x, y, r, sx, sy, subType)
    ---@class instance.enemy: class.enemy
    local self = setmetatable(Npc.new(x, y, r, sx, sy, 14, 14, image), Enemy)

    self.bloodColor = { 0,0,0, 1 }
    self.health = 50
    self.maxHealth = 50
    self.damage = 100

    self.moveType = "leftRight"

    self.flags.diesToProjectile = true
    self.flags.turnsOthers = true
    self.flags.stompable = true
    self.flags.hurts = true

    return self
end

return Enemy