local Katana = require("src.swords.katana")

local image = Entity.constructImg("assets/characters/8bit.png", {
    { x = 10*0, y = 0, width = 8, height = 8 },
    { x = 10*1, y = 0, width = 8, height = 8 },
    { x = 10*2, y = 0, width = 8, height = 8 },
    { x = 10*3, y = 0, width = 8, height = 8 }
}, 12, 12, 100)

---@class class.8bit: instance.player
local Character = setmetatable({}, Player)
Character.__index = Character

Character.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Character.new(x, y, r, sx, sy, subType)
    ---@class instance.8bit: class.8bit
    local self = setmetatable(Player.new(x, y, r, sx, sy, 6, 6, image, {
        left = "a", right = "d", up = "w", down = "s",
        jump = "space", run = "lshift", sword = "mouse1", item = "mouse2",
        nextItem = "wheelup", prevItem = "wheeldown", dropItem = "q",
        craft = "mouse3"
    }, {
        baseAcceleration = 10000,
        airAcceleration = 10000,
        turnAccelerationAdd = 0,
        airTurnAccelerationAdd = 0,
        jumpPeakAccelerationAdd = 0.5,
        friction = 10000,
        airFriction = 10000,
        walkSpeed = 1,
        runSpeed = 1,
        deceleration = 10000,

        slideSpeed = 1.5,
        slideFriction = 0,
        slideJumpBoost = 0,

        baseGravity = 0.01,
        fallGravityAdd = 10000,
        stopJumpGravityAdd = 10000,
        jumpPeakGravityDecrease = -10000,
        maxFallSpeed = 1.5,

        jumpForce = 1.5,
        stompForce = 1.5,
        stompBoost = 0.5,
        jumpPeakWindow = 1.0,
        coyoteTime = 20,
        jumpBuffer = 20,

        wallSlideGravity = 10000,
        downwardsWallSlideGravity = 10000,
        fallingWallSlideGravityAdd = 0,
        wallSlideSpeed = 0,
        wallSlideDeceleration = 100000,
        wallRunForce = 0,

        wallJumpForce = 1.5,
        wallJumpAwayForce = 1,
        wallClimbForce = 0,
        wallClimbForceAddFall = 0,
        wallClimbLedgeBoost = 0,

        wallStick = 1,
        wallLeave = 0,

        slideWallLoss = 0,
        slideWallBoostUp = 0,

        wallJumpMargin = 1,
        wallJumpCoyoteTime = 120,
        preWallJumpGravity = 0,
        wallSlideAwayForce = 1.5,

        crawlFriction = 10000,
        crawlAcceleration = 10000,
        crawlSpeed = 1,
        crawlTurnAccelerationAdd = 10000
    }, {
        idle = 1,
        fall = 2, jump = 2,
        walk = { frames = {1, 2}, speed = 0.08 },
        wallrun = { frames = {1, 2}, speed = 0.08 },
        slide = 4,
        wallslide = 3,
        wallclimb = 3,
        crawlidle = 1,
        crawl = { frames = {1, 2}, speed = 0.08 }
    }, subType), Character)
    ---@type instance.rapier | instance.katana
    self.sword = Katana.new(self)

    self.sprOffY = -1
    CAMERA_POSITION.x, CAMERA_POSITION.y = self.x, self.y
    return self
end
---@param self instance.character
function Character:onUpdate()
    Player.onUpdate(self)
    CAMERA_POSITION.x, CAMERA_POSITION.y = self.x, self.y
end

EDITOR_ADD_TILESET(Character, 0, 32, 24, 1, 1)

return Character