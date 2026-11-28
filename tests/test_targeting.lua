local lu = require("vendor.luaunit")
local unit = require("src.sim.unit")
local targeting = require("src.sim.targeting")
local definitions = require("src.data.units")
local demo = require("src.data.demo")
local test = {}

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, item in pairs(value) do result[key] = copy(item) end
    return result
end

local function scenario(range, tied)
    local catalog = copy(definitions)
    catalog.longshot.range = range or 5
    return unit.createDeployment(catalog, {
        { definitionId = "longshot", team = "player", column = 4, row = 4 },
        { definitionId = "bastion", team = "enemy", column = tied and 3 or 4, row = 3 },
        { definitionId = "ripper", team = "enemy", column = 5, row = 3 },
        { definitionId = "medic", team = "enemy", column = 6, row = 3 },
        { definitionId = "bastion", team = "player", column = 5, row = 4 },
    })
end

function test.testNemicoPiuVicino()
    local units = scenario()
    lu.assertIs(targeting.selectTarget(units[1], units), units[2])
end

function test.testEscludeAlleati()
    local units = scenario()
    lu.assertNil(targeting.selectTarget(units[1], { units[5] }))
end

function test.testEscludeAttaccante()
    local units = scenario()
    lu.assertNil(targeting.selectTarget(units[1], { units[1] }))
end

function test.testEscludeMorti()
    local units = scenario()
    units[2].hp, units[3].hp = 0, -1
    lu.assertIs(targeting.selectTarget(units[1], units), units[4])
end

function test.testLimiteIncluso()
    local units = scenario(2)
    lu.assertIs(targeting.selectTarget(units[1], { units[3] }), units[3])
end

function test.testOltreGittata()
    local units = scenario(1)
    lu.assertNil(targeting.selectTarget(units[1], { units[3], units[4] }))
end

function test.testNessunNemico()
    local units = scenario()
    lu.assertNil(targeting.selectTarget(units[1], {}))
    lu.assertNil(targeting.selectTarget(units[1], { units[1], units[5] }))
end

function test.testSpareggioIdMinore()
    local units = scenario(5, true)
    lu.assertIs(targeting.selectTarget(units[1], { units[3], units[2] }), units[2])
end

function test.testOrdineDiversoEChiaviNonSequenziali()
    local units = scenario(5, true)
    local lists = {
        { units[2], units[3], units[4] },
        { units[4], units[3], units[2] },
        { units[3], units[2], units[4] },
        { first = units[3], second = units[2], [100] = units[4] },
    }
    for _, candidates in ipairs(lists) do
        lu.assertIs(targeting.selectTarget(units[1], candidates), units[2])
    end
end

function test.testNessunaMutazione()
    local units = scenario(5, true)
    local before = copy(units)
    local references = {}
    for index, instance in ipairs(units) do references[index] = instance.definition end
    for _, attacker in ipairs(units) do targeting.selectTarget(attacker, units) end
    lu.assertEquals(units, before)
    for index, instance in ipairs(units) do lu.assertIs(instance.definition, references[index]) end
end

function test.testScenarioDimostrativo()
    local units = unit.createDeployment(definitions, demo)
    local expected = { 5, 6, 5, 5, 1, 2, 1, 1 }
    for index, attacker in ipairs(units) do
        local selected = targeting.selectTarget(attacker, units)
        lu.assertNotNil(selected)
        lu.assertEquals(selected.id, expected[index])
    end
end

function test.testAttaccanteMorto()
    local units = scenario()
    for _, hp in ipairs({ 0, -1 }) do
        units[1].hp = hp
        lu.assertNil(targeting.selectTarget(units[1], units))
    end
end

function test.testAdiacenzaGittataUno()
    local units = scenario(1)
    lu.assertIs(targeting.selectTarget(units[1], units), units[2])
    -- La diagonale ha distanza Manhattan 2.
    lu.assertNil(targeting.selectTarget(units[1], { units[3] }))
end

function test.testPiuNemiciConDistanzeDiverse()
    local units = scenario(5)
    lu.assertIs(targeting.selectTarget(units[1], { units[4], units[3], units[2] }), units[2])
    -- La distanza prevale sull'ID: il nemico con ID 1 è più lontano.
    lu.assertIs(targeting.selectTarget(units[4], { units[1], units[5] }), units[5])
end

function test.testGittataZeroNonSeleziona()
    local units = scenario(0)
    lu.assertNil(targeting.selectTarget(units[1], units))
end

function test.testModuloSenzaLove()
    local chunk = assert(loadfile(assert(package.searchpath("src.sim.targeting", package.path))))
    setfenv(chunk, setmetatable({}, { __index = function(_, key)
        assert(key ~= "love", "Dipendenza LÖVE non ammessa")
        return _G[key]
    end }))
    local pureTargeting = chunk()
    local units = scenario()
    lu.assertIs(pureTargeting.selectTarget(units[1], units), units[2])
end

return test
