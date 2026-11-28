local lu = require("vendor.luaunit")
local state = require("src.states.combat")
local test = {}

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, item in pairs(value) do result[key] = copy(item) end
    return result
end

local function recordingRenderer()
    local lines, labels, currentFont = {}, {}, nil
    local order = 0
    local noop = function() end
    local graphics = {
        newFont = function(size) return { height = size } end,
        setFont = function(font) currentFont = font end,
        setColor = noop, rectangle = noop, push = noop, pop = noop,
        translate = noop, scale = noop, setLineWidth = noop,
        getDimensions = function() return 960, 640 end,
        printf = function(value, x, y, width)
            order = order + 1
            labels[#labels + 1] = { value=value, x=x, y=y, width=width,
                height=currentFont.height, order=order }
        end,
        line = function(x1, y1, x2, y2)
            order = order + 1
            lines[#lines + 1] = {x1=x1, y1=y1, x2=x2, y2=y2, order=order}
        end,
    }
    local chunk = assert(loadfile(assert(package.searchpath("src.render.combat",package.path))))
    setfenv(chunk, setmetatable({love={graphics=graphics}}, {__index=_G}))
    local renderer = chunk()
    renderer.load()
    return renderer, lines, labels
end

function test.testEliminateSenzaLineeSulleEtichette()
    local scene = state.new()
    for _=1,68 do state.update(scene,0.25) end
    local renderer, lines, labels = recordingRenderer()
    renderer.draw(scene)
    local names = {Bastion=true,Ripper=true,Longshot=true,Medic=true,ELIMINATA=true}
    local checked = 0
    for _, label in ipairs(labels) do
        if names[label.value] then
            checked = checked + 1
            for _, line in ipairs(lines) do
                -- Le linee d'attacco precedenti sono coperte dalle schede unità.
                local overlaps = line.order > label.order
                    and math.max(line.x1,line.x2) > label.x
                    and math.min(line.x1,line.x2) < label.x + label.width
                    and math.max(line.y1,line.y2) > label.y
                    and math.min(line.y1,line.y2) < label.y + label.height
                lu.assertFalse(overlaps, "Una linea oscura l'etichetta " .. label.value)
            end
        end
    end
    lu.assertEquals(checked,16)
end

function test.testRenderingNonModificaLoStato()
    local scene = state.new()
    for _=1,4 do state.update(scene,0.25) end
    local before = copy(scene)
    local renderer = recordingRenderer()
    renderer.draw(scene)
    lu.assertEquals(scene,before)
end

return test
