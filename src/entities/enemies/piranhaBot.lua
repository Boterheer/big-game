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

function PiranhaBot:onDestroy(source)
    Npc.onDestroy(self, source)
    if not source then return end

    local ply = self.attacking
    if ply then
        ply:exitDash()
        ply.vx = 0
        ply.vy = 0
    end
    for destroyChain in pairs(self.chains) do
        for i = 1, #destroyChain.visual do
            local segment = destroyChain.visual[i]
            segment:spawnParticle({
                startVx = math.randomfloat(-1, 1),
                startVy = -1.4,
                gravity = 0.1
            })
        end
    end
end
---@param self instance.piranhaBot
function PiranhaBot:onPostDestroy(source)
    self:destroy(source);
    ---@diagnostic disable-next-line: undefined-field
    (self.chomp or self.stump):destroy(source)
end
---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function PiranhaBot.new(x, y, r, sx, sy, subType)
    ---@class instance.piranhaBot: class.piranhaBot
    local self = setmetatable(Npc.new(x, y, r, sx, sy, 6, 12, image, subType), PiranhaBot)
    self.sprOffY = 4.5
    self.chainOffY = 4.5

    self.quad = 3

    self.moveType = "idle"

    local chomp = Npc.new(x, y, r, sx, sy, 14, 14, image, 1)
    chomp.parent = self
    chomp.onPostDestroy = self.onPostDestroy
    chomp:removeFromRows()
    chomp.onHurtPlayer = self.onHurtPlayer
    ---@diagnostic disable-next-line: inject-field
    chomp.stump = self
    self.chomp = chomp
    self:summonChain(8, chomp, 48, chain)

    chomp.bloodColor = { 0,0,0, 1 }
    chomp.health = 50
    chomp.maxHealth = 50
    chomp.damage = 50

    chomp.bounceChain = 0.7
    chomp.bounceX = 0.5
    chomp.bounceY = 0.5

    chomp.moveSpeed = 2
    chomp.acceleration = 0.1
    chomp.friction = 0.3
    chomp.moveType = "chase"

    chomp.flags.diesToProjectile = true
    chomp.flags.hurts = true
    chomp.damage = 30
    ---@type instance.player
    self.attacking = nil
    self.stopAttack = 0
    self.idleAnim = 0
    chomp.rotateFromChain = math.pi/2

    return self
end
---@param self instance.piranhaBot
function PiranhaBot:onHurt(source, amount)
    return 0
end
---@param self instance.piranhaBot
function PiranhaBot:onSpawned()
    self.chomp.x, self.chomp.y = self.x, self.y
    self.chomp.spawned = true
    self.chomp:enableHitbox(true)
    self.chomp:enableVisible(true)
end
---@param self instance.piranhaBot
function PiranhaBot:onDespawned()
    self.chomp.spawned = false
    self.chomp:enableHitbox(false)
    self.chomp:enableVisible(false)
end
---@param self instance.piranhaBot
function PiranhaBot:onUpdate()
    Npc.onUpdate(self)
    if not self.spawned then return end
    local chomp = self.chomp
    chomp:processNearestPlayer()
    chomp:processMovement()

    self.idleAnim = (self.idleAnim + 0.1) % 2
    chomp.quad = math.floor(self.idleAnim)+1

    local ply = self.attacking
    if ply then
        chomp.quad = 2
        chomp.vx = chomp.vx * 1.02
        chomp.vy = chomp.vy * 1.02
        ply.x, ply.y = chomp.x, chomp.y
        self.stopAttack = self.stopAttack - 1
        if ply.jumpPressed then
            self.stopAttack = self.stopAttack + 60
            chomp.vx, chomp.vy = chomp.vx * 0.8, chomp.vy * 0.8
        end
        if self.stopAttack > 60*10 then
            self.attacking = nil
            ply.invincible = 240
            chomp.moveType = "chase"
            ply:exitDash()
            ply.vx = 0
            ply.vy = 0
            self.stopAttack = 0
        end
    end

    self:updateChains()
    chomp:updateSprite()
end
---@param self instance.piranhaBot
function PiranhaBot:onHurtPlayer(ply)
    ---@diagnostic disable-next-line: undefined-field
    local stump = self.stump
    if stump.attacking then
        self.vy = self.vy + 0.6
        self.vx = self.vx * 1.1
    end
    self.vy = self.vy - 1
    self.vx = self.vx * 2
    stump.attacking = ply
    ply.state = "custom"
    self.moveType = "custom"
end

return PiranhaBot