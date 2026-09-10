---@class class.katana
local Katana = {}
Katana.__index = Katana

local katana = love.graphics.newImage("assets/katana.png")
local Blood = require("src.entities.blood")
local glint = love.graphics.newImage("assets/particles/glint.png")

---@param player instance.player
function Katana.new(player)
    ---@class instance.katana: class.katana
    local self = setmetatable({}, Katana)

    self.parry = 0
    self.parried = 0
    self.parryCd = 0
    self.player = player

    return self
end
---@param self instance.katana
function Katana:onUpdate()
    self.parry = self.parry - 1
    self.parryCd = self.parryCd - 1
    self.parried = self.parried - 1
    if (self.parry == 0) and (self.parried < 0) then
        self.parryCd = 120
    end
end
---@param self instance.katana
function Katana:attack()
    if self.parryCd > 0 then return end
    self.parry = 20
    self.parryCd = 20
end
---@param self instance.katana
---@param source instance.entity
function Katana:onHit(source)
    local ply = self.player
    if source.flags.projectile and (self.parry >= 0) then
        self.parried = 15
        self.parry = 5
        self.parryCd = 0
        ---@diagnostic disable-next-line: inject-field
        source.direction = -source.direction
        ---@diagnostic disable-next-line: inject-field
        source.fromPlayer = true
        FreezeFrames = 4
        PARTICLE_SPAWN(ply.x + 6*math.sign(ply.sx) + math.random(-2, 2), ply.y - 2 + math.random(-2, 2), math.randomfloat(0, math.pi*2), 0.2, 0.6, glint, { 1,1,1 }, false, 128, 128, {
            rotationSpeed = math.randomfloat(-0.04, 0.04),
            shrinkMultX=1.02, shrinkMultY=0.88, shrinkDespawnScale=0.01
        })
        return true
    end
    if source.flags.npc and (self.parry >= 0) then
        self.parried = 15
        self.parry = 5
        self.parryCd = 0
        source.vy = -4
        ---@diagnostic disable-next-line: inject-field
        source.dontHit = 30
        FreezeFrames = 4
        PARTICLE_SPAWN(ply.x + 6*math.sign(ply.sx) + math.random(-2, 2), ply.y - 2 + math.random(-2, 2), math.randomfloat(0, math.pi*2), 0.2, 0.6, glint, { 1,1,1 }, false, 128, 128, {
            rotationSpeed = math.randomfloat(-0.04, 0.04),
            shrinkMultX=1.02, shrinkMultY=0.88, shrinkDespawnScale=0.01
        })
        for _ = 1, 5 do
            Blood.new(source.x, source.y, math.randomfloat(-1.5, 1.5), math.randomfloat(-3, 0.5))
        end
        return true
    end
end
local draw = love.graphics.draw
---@param self instance.katana
function Katana:draw()
    local ply = self.player
    if self.parry > 0 then
        local parryRad = self.parry/20 * math.pi*2
        local facing = math.sign(ply.sx)
        local sin, cos = math.sin(parryRad/2*facing), math.cos(parryRad/2*facing)
        draw(katana, (ply.x+sin*8)*GAME_SCALE, (ply.y+cos*8)*GAME_SCALE, -parryRad*facing, GAME_SCALE, GAME_SCALE, 2, 32)
    elseif self.parried > 0 then
        local parryRad = self.parried/15 * math.pi*2
        local facing = math.sign(ply.sx)
        local sin, cos = math.sin(parryRad*facing), math.cos(parryRad*facing)
        draw(katana, (ply.x+sin*8)*GAME_SCALE, (ply.y-cos*8)*GAME_SCALE, parryRad*facing, GAME_SCALE, GAME_SCALE, 2, 32)
    end
end
function Katana:recharge(source) end

return Katana