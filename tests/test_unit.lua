local lu = require("vendor.luaunit")
local unit = require("src.sim.unit")
local grid = require("src.sim.grid")
local definitions = require("src.data.units")
local demo = require("src.data.demo")
local test = {}

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, item in pairs(value) do result[key] = copy(item) end
    return result
end

function test.testDefinizioniValide()
    for _, definition in pairs(definitions) do
        lu.assertTrue(unit.validateDefinition(definition))
    end
end

function test.testCampiObbligatori()
    for _, field in ipairs({ "id", "name", "class", "faction", "maxHp",
        "damage", "attacksPerSecond", "range" }) do
        local definition = copy(definitions.bastion)
        definition[field] = nil
        lu.assertError(unit.validateDefinition, definition)
    end
    lu.assertError(unit.validateDefinition, nil)
end

function test.testIdentitaClasseEFazioneInvalide()
    for _, field in ipairs({ "id", "name", "class", "faction" }) do
        for _, value in ipairs({ "", " ", false, 42, {} }) do
            local definition = copy(definitions.bastion)
            definition[field] = value
            lu.assertError(unit.validateDefinition, definition)
        end
    end
end

function test.testNumeriNonFinitiETipiErrati()
    for _, field in ipairs({ "maxHp", "damage", "attacksPerSecond", "range" }) do
        for _, value in ipairs({ math.huge, -math.huge, 0/0, "1", false, -1 }) do
            local definition = copy(definitions.bastion)
            definition[field] = value
            lu.assertError(unit.validateDefinition, definition)
        end
    end
end

function test.testZeroESoglie()
    for _, field in ipairs({ "maxHp", "attacksPerSecond" }) do
        local definition = copy(definitions.bastion)
        definition[field] = 0
        lu.assertError(unit.validateDefinition, definition)
    end
    local definition = copy(definitions.bastion)
    definition.damage, definition.range = 0, 0
    lu.assertTrue(unit.validateDefinition(definition))
end

function test.testCatalogoCoerente()
    local catalog = copy(definitions)
    catalog.ripper.id = "bastion"
    lu.assertError(unit.createDeployment, catalog, demo)
end

function test.testIdUnivociEOrdine()
    local instances = unit.createDeployment(definitions, demo)
    local seen = {}
    for index, instance in ipairs(instances) do
        lu.assertEquals(instance.id, index)
        lu.assertNil(seen[instance.id])
        seen[instance.id] = true
        lu.assertIs(instance.definition, definitions[demo[index].definitionId])
        lu.assertEquals(instance.hp, instance.definition.maxHp)
        lu.assertEquals(instance.attackElapsed, 0)
    end
end

function test.testIstanzeIndipendenti()
    local instances = unit.createDeployment(definitions, demo)
    instances[1].hp = 1
    instances[1].attackElapsed = 10
    lu.assertEquals(instances[5].hp, definitions.bastion.maxHp)
    lu.assertEquals(instances[5].attackElapsed, 0)
    lu.assertNotIs(instances[1], instances[5])
end

function test.testDatiNonMutati()
    local beforeDefinitions, beforeDemo = copy(definitions), copy(demo)
    local instances = unit.createDeployment(definitions, demo)
    instances[1].hp = 0
    lu.assertEquals(definitions, beforeDefinitions)
    lu.assertEquals(demo, beforeDemo)
end

function test.testSchieramentiInvalidi()
    lu.assertError(unit.createDeployment, definitions, { { definitionId = "missing" } })
    lu.assertError(unit.createDeployment, definitions, { demo[1], demo[1] })
    lu.assertError(unit.createDeployment, definitions, { [2] = demo[1] })
    lu.assertError(unit.createDeployment, definitions, { extra = demo[1] })
    local invalid = copy(demo)
    invalid[1].team = "other"
    lu.assertError(unit.createDeployment, definitions, invalid)
    invalid = copy(demo)
    invalid[1].row = 4
    lu.assertError(unit.createDeployment, definitions, invalid)
end

function test.testLimiteNoveIstanze()
    for _, team in ipairs({ "enemy", "player" }) do
        local deployment = {}
        for index = 1, 9 do
            deployment[index] = { definitionId = "bastion", team = team,
                column = (index - 1) % 8 + 1,
                row = (team == "enemy" and 1 or 4) + math.floor((index - 1) / 8) }
        end
        lu.assertError(unit.createDeployment, definitions, deployment)
    end
end

function test.testScenarioDeterministicoEValido()
    local a, boardA = unit.createDeployment(definitions, demo)
    local b, boardB = unit.createDeployment(definitions, demo)
    lu.assertEquals(a, b)
    lu.assertEquals(boardA.counts, { enemy = 4, player = 4 })
    lu.assertEquals(boardA.counts, boardB.counts)
    for _, instance in ipairs(a) do
        lu.assertTrue(grid.isInZone(instance.team, instance.column, instance.row))
        lu.assertIs(grid.get(boardA, instance.column, instance.row), instance)
    end
    lu.assertNotIs(a[1], b[1])
end

function test.testCoppieAvversarieInGittata()
    local instances = unit.createDeployment(definitions, demo)
    local pairsInRange = 0
    for _, a in ipairs(instances) do
        for _, b in ipairs(instances) do
            if a.team ~= b.team then
                local distance = grid.manhattan(a.column, a.row, b.column, b.row)
                if distance <= a.definition.range and distance <= b.definition.range then
                    pairsInRange = pairsInRange + 1
                end
            end
        end
    end
    lu.assertTrue(pairsInRange > 0)
end

function test.testModuliPuriSenzaLove()
    -- Ambiente isolato per i quattro moduli: nessuna API love disponibile.
    local loaded = {}
    local function pureRequire(name)
        if loaded[name] then return loaded[name] end
        local path = assert(package.searchpath(name, package.path))
        local chunk = assert(loadfile(path))
        local environment = setmetatable({ require = pureRequire }, {
            __index = function(_, key)
                assert(key ~= "love", "Dipendenza LÖVE non ammessa")
                return _G[key]
            end,
        })
        setfenv(chunk, environment)
        loaded[name] = chunk()
        return loaded[name]
    end
    local pureUnit = pureRequire("src.sim.unit")
    local instances = pureUnit.createDeployment(pureRequire("src.data.units"),
        pureRequire("src.data.demo"))
    lu.assertEquals(#instances, 8)
end

return test
