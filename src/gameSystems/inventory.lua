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
    local y = INPUT_AXIS("wheelup", "wheeldown")
    if y ~= 0 then
        for i = 1, #hovering do
            local slot = hovering[i]
            if y == 1 then
                table.insert(slot, 1, slot[#slot])
                table.remove(slot)
            else
                table.insert(slot, slot[1])
                table.remove(slot, 1)
            end
        end
    elseif anyInput then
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
    local recipes = element.recipes
    if recipes then
        local rx, ry = (GAME_SIZE.WIDTH/-2)+12, (GAME_SIZE.HEIGHT/-2)+40
        element.hoveredRecipes = (math.abs(MOUSE_POSITION.X-rx)<8)and(math.abs(MOUSE_POSITION.Y-ry)<8)
        if element.hoveredRecipes then
            element.selectedRecipe = (element.selectedRecipe + y - 1)%#recipes+1
            local recipe = recipes[element.selectedRecipe]
            if INPUT_CHECK_PRESSED("mouse1") then
                local ingredients = recipe.ingredients
                local remove = {}
                local canCraft = true
                for i = 1, #ingredients do
                    local ingredient = ingredients[i]
                    local unsatisfied = true
                    for rowI = 1, #slots do
                        local row = slots[rowI]
                        for j = 1, #row do
                            local slot = row[j]
                            ---@type instance.item
                            local item = slot[1]
                            local name = getmetatable(item).name
                            if (name == ingredient[1]) and (item.subType == ingredient[2]) then
                                unsatisfied = false
                                remove[slot] = remove[slot] and remove[slot] + 1 or 1
                            end
                        end
                    end
                    if unsatisfied then canCraft = false break end
                end
                if canCraft then
                    for toRemove, amt in pairs(remove) do
                        for _ = 1, amt do
                            for rowI = 1, #slots do
                                local row = slots[rowI]
                                for j = 1, #row do
                                    local slot = row[j]
                                    if slot == toRemove then
                                        table.remove(slot)
                                        if #slot == 0 then table.remove(row, j) end
                                        goto continue
                                    end
                                end
                            end
                            ::continue::
                        end
                    end
                    local result = recipe.result
                    for i = 1, #result do
                        local add = result[i]
                        ---@diagnostic disable-next-line: missing-parameter
                        local item = Item.registered[add[1]].new(0, 0, 0, 1, 1, add[2])
                        item:enableHitbox(false)
                        item:enableUpdate(false)
                        item:enableVisible(false)
                        element:add(item)
                    end
                end
            end
        end
    end

    if INPUT_CHECK_PRESSED(element.closeKey) then
        UI_CLOSE()
    end
end
local heartIcon = love.graphics.newImage("assets/particles/heart.png")
local lgPrint = love.graphics.print
local setColor = love.graphics.setColor
local draw = love.graphics.draw
local rect = love.graphics.rectangle
local function drawInfoBox(item, x, y)
    local text1 = item.name
    local text2 = item.health.."/"..item.maxHealth

    local w1 = FONT:getWidth(text1)
    local w2 = FONT:getWidth(text2)+12
    local fontH = FONT:getHeight()
    local h = (fontH+2)*2

    setColor(0, 0, 0)
    rect("fill", x, y, math.max(w1, w2) + 4, h+2)
    setColor(1, 1, 1)

    lgPrint(text1, x+2, y+2)
    lgPrint(text2, x+2, y+4+fontH)
    draw(heartIcon, x-8+w2, y+3+fontH, 0, 2, 2)
end
local arrow = love.graphics.newImage("assets/arrow.png")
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
            local hov = element.hoveredId[y..","..i]
            local size = hov and 1.5 or 1
            slot:inventoryDraw(tlX+2+i*18, tlY+20+y*28, size, size)
        end
    end
    for k in pairs(element.hoveredId) do
        local y, i = k:match("^(%d+),(%d+)$")
        y, i = tonumber(y), tonumber(i)
        local row = slots[y]
        if not row then goto continue end
        local col = row[i]
        if not col then goto continue end
        local item = col[1]
        if not item then goto continue end
        drawInfoBox(item, MOUSE_POSITION.X, MOUSE_POSITION.Y)
        ::continue::
    end

    local recipes = element.recipes
    if recipes then
        local rx, ry = (GAME_SIZE.WIDTH/-2) + 4, (GAME_SIZE.HEIGHT/-2) + 32
        rect("fill", rx, ry, 16, 16)
        if element.hoveredRecipes then
            local drawRecipes = {}
            local maxWidth = 0
            local height = 0
            for i = 1, #recipes do
                local recipe = recipes[i]
                local ingredients = {}
                local result = {}
                local width = 18
                height = height + 18
                for j = 1, #recipe.ingredients do
                    local ingredient = recipe.ingredients[j]
                    local key = ingredient[1]..","..ingredient[2]
                    if not ingredients[key] then
                        ingredients[#ingredients+1] = { ingredient,1 }
                        ingredients[key] = #ingredients
                        width = width + 18
                    else
                        local idx = ingredients[key]
                        local increment = ingredients[idx]
                        increment[2] = increment[2] + 1
                    end
                end
                width = width + 18
                for j = 1, #recipe.result do
                    local ingredient = recipe.result[j]
                    local key = ingredient[1]..","..ingredient[2]
                    if not result[key] then
                        result[#result+1] = { ingredient,1 }
                        result[key] = #result
                        width = width + 18
                    else
                        local idx = result[key]
                        local increment = result[idx]
                        increment[2] = increment[2] + 1
                    end
                end

                maxWidth = math.max(width, maxWidth)
                drawRecipes[#drawRecipes+1] = {
                    ingredients = ingredients, result = result
                }
            end
            setColor(0, 0, 0)
            rect("fill", rx, ry, maxWidth, height)
            setColor(1, 1, 1)
            for i = 1, #drawRecipes do
                local recipe = drawRecipes[i]
                local recipeY = ry+9+(i-1)*18
                if i == element.selectedRecipe then draw(arrow, rx+8, recipeY, 0, 1, 1, 4, 4) end
                local arrowX = -math.huge
                for j = 1, #recipe.ingredients do
                    local ingredientData = recipe.ingredients[j]
                    local amt = ingredientData[2]
                    local imgKey = ingredientData[1]
                    local itemClass = Item.registered[imgKey[1]]
                    local imgData = itemClass.editorImages[imgKey[2]]
                    local img = imgData.image
                    local quadData = imgData.quads[1]
                    local quad = quadData.quad
                    local imgX = rx+24+(j-1)*18
                    if imgX > arrowX then arrowX = imgX end
                    draw(img, quad, imgX, recipeY, 0, 1, 1, quadData.width/2, quadData.height/2)
                    lgPrint(amt, imgX+4, recipeY)
                end
                arrowX = arrowX + 14
                draw(arrow, arrowX, recipeY, 0, 1, 1, 4, 4)
                for j = 1, #recipe.result do
                    local ingredientData = recipe.result[j]
                    local amt = ingredientData[2]
                    local imgKey = ingredientData[1]
                    local itemClass = Item.registered[imgKey[1]]
                    local imgData = itemClass.editorImages[imgKey[2]]
                    local img = imgData.image
                    local quadData = imgData.quads[1]
                    local quad = quadData.quad
                    local imgX = arrowX+18+(j-1)*18
                    if imgX > arrowX then arrowX = imgX end
                    draw(img, quad, imgX, recipeY, 0, 1, 1, quadData.width/2, quadData.height/2)
                    lgPrint(amt, imgX+4, recipeY)
                end
            end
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

    self.recipes = nil
    self.hoveredRecipes = false
    self.craftingRecipe = nil
    self.selectedRecipe = 1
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
---@param recipes table?
function UI_OPEN(ui, recipes)
    ui.recipes = recipes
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