local openedUi = {}

---@param element ui.instance
local function updateUi(element)
    local pressed = INPUT_PRESSED_KEYS()
    local anyInput = false
    for _ in pairs(pressed) do anyInput = true break end
    local hoveringId = {}
    local hovering = {}
    local mx, my = MOUSE_POSITION.X, MOUSE_POSITION.Y
    local w, h = (GAME_SIZE.WIDTH-64)*element.scale, (GAME_SIZE.HEIGHT-64)*element.scale
    local tlX, tlY = -w/2, -h/2
    local slots = element.slots
    for y = 1, #slots do
        local row = slots[y]
        for i = 1, #row do
            local slot = row[i]
            local slx, sly = tlX+2+i*18, tlY+20+y*28
            local l, r, t, b = slx-8, slx+8, sly-8, sly+8
            if (mx > l) and (mx < r) and (my > t) and (my < b) then
                hoveringId[y..","..i] = true
                hovering[#hovering+1] = slot
            end
        end
    end
    element.hoveredId = hoveringId
    if anyInput then
        for i = 1, #hovering do
            local slot = hovering[i]
            element.itemClick(slot[1], pressed)
        end
    else
        for i = 1, #hovering do
            local slot = hovering[i]
            element.itemHover(slot[1])
        end
    end

    if INPUT_CHECK_PRESSED(element.closeKey) then
        UI_CLOSE()
    end
end
local lgPrint = love.graphics.print
local setColor = love.graphics.setColor
local rect = love.graphics.rectangle
---@param element ui.instance
local function drawUi(element)
    setColor(unpack(element.color))
    local w, h = (GAME_SIZE.WIDTH-64)*element.scale, (GAME_SIZE.HEIGHT-64)*element.scale
    local tlX, tlY = -w/2, -h/2
    rect("fill", tlX, tlY, w, h)
    setColor(1, 1, 1, 1)
    lgPrint(element.uiBase.title, tlX+8, tlY+8)

    local slots = element.slots
    for y = 1, #slots do
        local row = slots[y]
        lgPrint(row.name, tlX+8, tlY+2+y*28)
        for i = 1, #row do
            local slot = row[i][1]
            local hov = element.hoveredId[y..","..i] and 1.5 or 1
            slot:inventoryDraw(tlX+2+i*18, tlY+20+y*28, hov, hov)
        end
    end
end

---@class ui.class
local mt = {}
mt.__index = mt

---@param self ui.instance
---@param item instance.item
function mt:add(item)
    local slots = self.slots
    local row = slots[item.category]
    if not row then return end
    for i = 1, #row do
        local r = row[i]
        local it = r[1]
        if it.name == item.name then
            r[#r+1] = item
            return
        end
    end
    row[#row+1] = {item}
end
---@param self ui.instance
---@param item instance.item
function mt:remove(item)
    local row = self.slots[item.category]
    if not row then return end
    local rowI, itemI
    for i = 1, #row do
        for j = 1, #row[i] do
            if row[i][j] == item then rowI = i itemI = j end
        end
    end
    if not rowI then return end

    table.remove(row[rowI], itemI)
    if #row[rowI] == 0 then table.remove(row, rowI) end
end

---@param from table
---@return ui.instance
function UI_CREATE(from)
    ---@class ui.instance: ui.class
    local self = setmetatable({}, mt)
    self.uiBase = from

    local slotIds = {}
    local slots = {}

    for i = 1, #from do
        local name = from[i].name
        slots[#slots+1] = { name = name }
        slotIds[name] = #slots
    end

    self.hoveredId = {}
    self.slotIds = slotIds
    self.slots = slots
    self.closeKey = "NONE"
    self.scale = from.scale
    self.color = from.color
    ---@type fun(item: instance.item, input: {[inputId]:true}): boolean
    self.itemClick = function (item, input) return false end
    ---@type fun(item: instance.item)
    self.itemHover = function (item) end

    return self
end
---@param ui ui.instance
function UI_OPEN(ui)
    openedUi[#openedUi+1] = ui
end
function UI_CLOSE()
    table.remove(openedUi)
end
---@return boolean
function UI_ISOPEN()
    return #openedUi > 0
end
function UI_UPDATE()
    updateUi(openedUi[#openedUi])
end
function UI_DRAW()
    for i = 1, #openedUi do
        drawUi(openedUi[i])
    end
end
function UI_CLEAR()
    openedUi = {}
end