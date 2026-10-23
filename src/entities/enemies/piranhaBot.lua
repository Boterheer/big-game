---@class class.piranhaBot: instance.npc
local PiranhaBot = setmetatable({}, Npc)
PiranhaBot.__index = PiranhaBot

local image = Entity.constructImg("assets/enemies/piranhaBot.png", {
    { x = 0, y = 0, width = 16, height = 16 },
    { x = 18, y = 0, width = 6, height = 3 },
}, 24, 24, 50)
local chain = Entity.constructImg("assets/chains/bot.png", {
    { x = 0, y = 0, width = 6, height = 6 }
}, 8, 8, 0)

PiranhaBot.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function PiranhaBot.new(x, y, r, sx, sy, subType)
    ---@class instance.piranhaBot: class.piranhaBot
    local self = setmetatable(Npc.new(x, y, r, sx, sy, 14, 14, image, subType), PiranhaBot)

    self.stump = Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(6, 3), image, 1)
    self.stump.quad = 2

    self.stump:summonChain(8, self, 48, chain)

    self.bloodColor = { 0,0,0, 1 }
    self.health = 50
    self.maxHealth = 50
    self.damage = 100

    self.moveType = "chase"

    self.flags.diesToProjectile = true
    self.flags.hurts = true

    return self
end
---@param self instance.piranhaBot
function PiranhaBot:onUpdate()
    Npc.onUpdate(self)
    if not self.spawned then return end

    self.stump.vy = self.stump.vy + 0.1
    self.stump:physicsTick()
    self.stump:updateChains()
end
---@param self instance.piranhaBot
function PiranhaBot:draw(x, y, r, sx, sy, ox, oy)
    Npc.draw(self, x, y, r, sx, sy, ox, oy)
    self.stump:draw()
end

return PiranhaBot