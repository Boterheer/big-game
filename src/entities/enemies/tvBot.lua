---@class class.tvBot: instance.npc
local TvBot = setmetatable({}, Npc)
TvBot.__index = TvBot

local image = Entity.constructImg("assets/enemies/tvBot.png", {
    { x = 0, y = 0, width = 16, height = 16 },
    { x = 18, y = 0, width = 16, height = 16 },
}, 24, 24, 50)

TvBot.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function TvBot.new(x, y, r, sx, sy, subType)
    ---@class instance.tvBot: class.tvBot
    local self = setmetatable(Npc.new(x, y, r, sx, sy, 14, 14, image, subType), TvBot)

    self.bloodColor = { 0,0,0, 1 }
    self.health = 50
    self.maxHealth = 50
    self.damage = 100

    self.animations = {
        idle = 1,
        walk = { frames={ 1,2 }, speed = 0.08 }
    }

    self.moveType = "leftRight"

    self.flags.diesToProjectile = true
    self.flags.turnsOthers = true
    self.flags.stompable = true
    self.flags.hurts = true

    return self
end

EDITOR_ADD_TILESET(TvBot, 2, 12, 48, 1, 1)

return TvBot