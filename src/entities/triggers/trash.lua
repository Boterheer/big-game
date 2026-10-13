---@class class.trash: instance.trigger
local Trash = setmetatable({}, Trigger)
Trash.__index = Trash

local image = Entity.constructImg("assets/triggers/trash.png", {
    { x=0, y=0, width=16, height=16 }
}, 24, 24, 250)

Trash.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Trash.new(x, y, r, sx, sy, subType)
    ---@class instance.trash: class.trash
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, image), Trash)
    self:enableVisible(true)
    return self
end
---@param self instance.extract
function Trash:onTriggered(by)
    for i = 1, #self.triggeredBy do
        local t = self.triggeredBy[i]
        ---@diagnostic disable-next-line: undefined-field
        if type(t.value) == "table" then t.value:destroy(self) end
    end
end

EDITOR_ADD_TILESET(Trash, 4, 256+18*2, 80+18*3, 1, 1)