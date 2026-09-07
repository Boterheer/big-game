---@class class.player: instance.entity
Player = setmetatable({}, Entity)
Player.__index = Player

---@class player.controls
---@field left keyboardKey
---@field right keyboardKey
---@field up keyboardKey
---@field down keyboardKey
---@field jump keyboardKey
---@field run keyboardKey

---@class player.stats
---@field speed number

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param image entityImage
---@param controls player.controls
---@param stats player.stats
function Player.new(x, y, r, sx, sy, width, height, image, controls, stats)
    ---@class instance.player: class.player
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image), Player)

    self.controls = controls
    self.stats = stats

    self:enableVisible(true)
    self:enableHitbox(true)
    self:enableUpdate(true)

    return self
end
---@param self instance.player
function Player:onUpdate()
    self.vx, self.vy = INPUT_KEYAXIS(self.controls.left, self.controls.right)*self.stats.speed, INPUT_KEYAXIS(self.controls.up, self.controls.down)*self.stats.speed
    self:physicsTick()

    CAMERA_POSITION.x, CAMERA_POSITION.y = self.x, self.y
end