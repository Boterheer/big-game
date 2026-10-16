---@class class.stationaryEnemy: instance.npc
local StationaryEnemy = setmetatable({}, Npc)
StationaryEnemy.__index = StationaryEnemy

local image = Entity.constructImg("assets/enemies/tvBot.png", {
    { x = 0, y = 0, width = 16, height = 16 },
    { x = 18, y = 0, width = 16, height = 16 },
}, 24, 24, 50)

StationaryEnemy.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function StationaryEnemy.new(x, y, r, sx, sy, subType)
    ---@class instance.stationaryEnemy: class.stationaryEnemy
    local self = setmetatable(Npc.new(x, y, r, sx, sy, 14, 14, image, subType), StationaryEnemy)

    self.bloodColor = { 0,0,0, 1 }
    self.health = 50
    self.maxHealth = 50
    self.damage = 100

    self.moveType = "idle"

    self.flags.diesToProjectile = true
    self.flags.turnsOthers = true
    self.flags.stompable = true
    self.flags.hurts = true

    return self
end

EDITOR_ADD_TILESET(StationaryEnemy, 2, 12, 64, 1, 1)

return StationaryEnemy