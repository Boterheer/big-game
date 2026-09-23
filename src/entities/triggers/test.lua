---@class class.test: instance.trigger
local Test = setmetatable({}, Trigger)
Test.__index = Test

local image = Entity.constructImg("assets/particles/pixel.png", {
    { x=0, y=0, width=1, height=1 }
}, 4, 4, 250)

Test.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Test.new(x, y, r, sx, sy, subType)
    ---@class instance.test: class.test
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, image), Test)
    self.width, self.height = 16*sx, 16*sy
    self:enableUpdate(true)
    return self
end
---@param self instance.area
function Test:releaseFromContainer(container)
    for ply in pairs(Player.players) do
        ply.vy = -4
    end
end

return Test