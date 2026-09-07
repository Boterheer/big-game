local image = Entity.constructImg("assets/character.png", {
    { x = 18*0, y = 0, width = 16, height = 16 },
    { x = 18*1, y = 0, width = 16, height = 16 },
    { x = 18*2, y = 0, width = 16, height = 16 },
    { x = 18*3, y = 0, width = 16, height = 16 },
    { x = 18*4, y = 0, width = 16, height = 16 },
    { x = 18*5, y = 0, width = 16, height = 16 }
}, 24, 24, 100)

---@class class.character: instance.player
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
    ---@class instance.character: class.character
    local self = setmetatable(Player.new(x, y, r, sx, sy, 14, 14, image, {
        left = "left", right = "right", up = "up", down = "down",
        jump = "z", run = "x"
    }, {
        baseAcceleration = 0.02,
        airAcceleration = 0.04,
        turnAccelerationAdd = 0.04,
        airTurnAccelerationAdd = 0.02,
        jumpPeakAccelerationAdd = 0.02,
        friction = 0.15,
        walkSpeed = 1.0,
        runSpeed = 1.7,
        deceleration = 0.06,

        baseGravity = 0.04,
        fallGravityAdd = 0.05,
        stopJumpGravityAdd = 0.12,
        jumpPeakGravityDecrease = 0.02,
        maxFallSpeed = 8.0,

        jumpForce = 2.0,
        stompForce = 2.6,
        stompBoost = 0.6,
        jumpPeakWindow = 0.6,
        coyoteTime = 20,
        jumpBuffer = 20,

        wallSlideGravity = 0.03,
        downwardsWallSlideGravity = 0.04,
        fallingWallSlideGravityAdd = 0.04,
        wallSlideSpeed = 0.6,
        wallSlideDeceleration = 0.2,
        wallRunForce = 0.4,

        wallJumpForce = 1.6,
        wallJumpAwayForce = 1.4,
        perfectWallJumpAwayForce = 2.5,
        wallClimbForce = 1.6,
        wallClimbForceAddFall = 0.2,
        wallClimbLedgeBoost = 1.6,

        wallStick = 0.5,
        wallLeave = 0.5,
        wallBoost = 2,
        upWallBoost = 0.4,

        wallJumpMargin = 1
    }), Character)
    self.sprOffY = -1
    return self
end

return Character