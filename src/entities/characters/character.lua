local Katana = require("src.swords.katana")

local image = Entity.constructImg("assets/characters/character.png", {
    { x = 18*0, y = 0, width = 16, height = 16 },
    { x = 18*1, y = 0, width = 16, height = 16 },
    { x = 18*2, y = 0, width = 16, height = 16 },
    { x = 18*3, y = 0, width = 16, height = 16 },
    { x = 18*4, y = 0, width = 16, height = 16 },
    { x = 18*5, y = 0, width = 16, height = 16 },
    { x = 18*6, y = 0, width = 16, height = 16 },
    { x = 18*7, y = 0, width = 16, height = 16 },
    { x = 18*8, y = 0, width = 16, height = 16 },
    { x = 18*9, y = 0, width = 16, height = 16 }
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
        left = "a", right = "d", up = "w", down = "s",
        jump = "space", run = "lshift", sword = "mouse1", item = "mouse2",
        nextItem = "wheelup", prevItem = "wheeldown", dropItem = "q",
        craft = "mouse3"
    }, {
        baseAcceleration = 0.02,
        airAcceleration = 0.04,
        turnAccelerationAdd = 0.04,
        airTurnAccelerationAdd = 0.02,
        jumpPeakAccelerationAdd = 0.007,
        friction = 0.15,
        airFriction = 0,
        walkSpeed = 0.6,
        runSpeed = 1.2,
        deceleration = 0.06,

        slideSpeed = 1.8,
        slideFriction = 0.015,
        slideJumpBoost = 0,

        baseGravity = 0.04,
        fallGravityAdd = 0.025,
        stopJumpGravityAdd = 0.12,
        jumpPeakGravityDecrease = 0.02,
        maxFallSpeed = 8.0,

        jumpForce = 1.8,
        stompForce = 2.6,
        stompBoost = 0.6,
        jumpPeakWindow = 0.6,
        coyoteTime = 20,
        jumpBuffer = 20,

        wallSlideGravity = 0.02,
        downwardsWallSlideGravity = 0.02,
        fallingWallSlideGravityAdd = 0.05,
        wallSlideSpeed = 1.2,
        wallSlideDeceleration = 0.12,
        wallRunForce = 0.4,

        wallJumpForce = 1.6,
        wallJumpAwayForce = 1.4,
        wallClimbForce = 1.2,
        wallClimbForceAddFall = 0.2,
        wallClimbLedgeBoost = 1.6,

        wallStick = 0.5,
        wallLeave = 0.5,

        slideWallLoss = 0.2,
        slideWallBoostUp = 0.8,

        wallJumpMargin = 1,
        wallJumpCoyoteTime = 40,
        preWallJumpGravity = 0.03,
        wallSlideAwayForce = 2.4,

        crawlFriction = 0.2,
        crawlAcceleration = 0.1,
        crawlSpeed = 0.3,
        crawlTurnAccelerationAdd = 0.05
    }, {
        idle = 1,
        fall = 4, jump = 4,
        walk = { frames = {2, 3}, speed = 0.08 },
        wallrun = { frames = {2, 3}, speed = 0.08 },
        slide = 7,
        wallslide = 5,
        wallclimb = 6,
        crawlidle = 8,
        crawl = { frames = {9, 10}, speed = 0.08 }
    }, subType), Character)
    ---@type instance.rapier | instance.katana
    self.sword = Katana.new(self)

    self.sprOffY = -1
    self.camAddX, self.camAddY = math.sign(self.sx)*16, 0
    self.camGround = self.y-32
    self.camShift = false
    CAMERA_POSITION.x, CAMERA_POSITION.y = self.x+self.camAddX, self.y
    return self
end
---@param self instance.character
function Character:onUpdate()
    Player.onUpdate(self)

    self.camAddX = self.camAddX + (math.sign(self.sx)*16 + ((math.sign(self.vx)==math.sign(self.sx)) and self.vx*12 or 0) - self.camAddX) * 0.03
    CAMERA_POSITION.x = self.x+self.camAddX
    if self.y > self.groundLevel+16 then
        if not self.camShift then
            self.camShift = true
            self.camAddY = CAMERA_POSITION.y-self.y
        end
        self.camAddY = self.camAddY + (self.vy*6 - self.camAddY) * 0.03
        CAMERA_POSITION.y = self.y+self.camAddY
    else
        if self.camShift then
            self.camShift = false
            self.camGround = CAMERA_POSITION.y
        end
        self.camGround = self.camGround + (self.groundLevel-48-self.camGround)*0.02
        CAMERA_POSITION.y = (self.y+self.camGround)/2
    end
end

EDITOR_ADD_TILESET(Character, 0, 12, 24, 1, 1)

return Character