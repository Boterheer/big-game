---@class class.piranhaBot: instance.npc
local PiranhaBot = setmetatable({}, Npc)
PiranhaBot.__index = PiranhaBot

local image = Entity.constructImg("assets/enemies/piranhaBot.png", {
    { x = 0, y = 0, width = 16, height = 16 },
    { x = 18, y = 0, width = 16, height = 16 },
    { x = 18*2, y = 0, width = 6, height = 3 },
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
    self.stump.quad = 3

    self.idleAnim = 0

    self.stump:summonChain(8, self, 48, chain)

    self.bloodColor = { 0,0,0, 1 }
    self.health = 50
    self.maxHealth = 50
    self.damage = 100

    self.bounceChain = 0.7
    self.bounceX = 0.5
    self.bounceY = 0.5

    self.moveSpeed = 2
    self.acceleration = 0.1
    self.friction = 0.3
    self.moveType = "chase"

    self.flags.diesToProjectile = true
    self.flags.hurts = true
    self.damage = 30
    ---@type instance.player
    self.attacking = nil

    self.stopAttack = 0

    self.rotateFromChain = math.pi/2

    return self
end
---@param self instance.piranhaBot
function PiranhaBot:onUpdate()
    Npc.onUpdate(self)
    if not self.spawned then return end

    self.idleAnim = (self.idleAnim + 0.1) % 2
    self.quad = math.floor(self.idleAnim)+1

    local ply = self.attacking
    if ply then
        self.quad = 2
        self.vx = self.vx * 1.02
        self.vy = self.vy * 1.02
        ply.x, ply.y = self.x, self.y
        self.stopAttack = self.stopAttack - 1
        if ply.jumpPressed then
            self.stopAttack = self.stopAttack + 60
            self.vx, self.vy = self.vx * 0.8, self.vy * 0.8
        end
        if self.stopAttack > 60*10 then
            self.attacking = nil
            self.dontHit = 240
            self.moveType = "chase"
            ply:exitDash()
            ply.vx = 0
            ply.vy = 0
            self.stopAttack = 0
        end
    end

    self.stump.vy = self.stump.vy + 0.1
    self.stump:physicsTick()
    self.stump:updateChains()
end
---@param self instance.piranhaBot
function PiranhaBot:onHurtPlayer(ply)
    if self.attacking then
        self.vy = self.vy + 0.6
        self.vx = self.vx * 1.1
    end
    self.vy = self.vy - 1
    self.vx = self.vx * 2
    self.attacking = ply
    ply.state = "custom"
    self.moveType = "custom"
end
---@param self instance.piranhaBot
function PiranhaBot:draw(x, y, r, sx, sy, ox, oy)
    Npc.draw(self, x, y, r, sx, sy, ox, oy)
    self.stump:draw()
end
---@param self instance.piranhaBot
function PiranhaBot:onDestroy(source)
    local ply = self.attacking
    if ply then
        ply:exitDash()
        ply.vx = 0
        ply.vy = 0
    end
    for destroyChain in pairs(self.stump.chains) do
        for i = 1, #destroyChain.visual do
            local segment = destroyChain.visual[i]
            segment:spawnParticle({
                startVx = math.randomfloat(-1, 1),
                startVy = -1.4,
                gravity = 0.1
            })
        end
    end
    self.stump:destroy(source)
    if not source then return end
end

return PiranhaBot