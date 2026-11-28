local grid = require("src.sim.grid")
local unit = {}

local classes = { VANGUARD = true, STRIKER = true, ARTILLERY = true, SUPPORT = true }
local factions = { TITAN = true, PHANTOM = true, NEXUS = true, SWARM = true, LEGION = true }

local function finite(value)
    return type(value) == "number" and value == value
        and value > -math.huge and value < math.huge
end

function unit.validateDefinition(definition)
    assert(type(definition) == "table", "Definizione obbligatoria")
    assert(type(definition.id) == "string" and definition.id:match("%S"), "ID definizione non valido")
    assert(type(definition.name) == "string" and definition.name:match("%S"), "Nome non valido")
    assert(classes[definition.class], "Classe non valida")
    assert(factions[definition.faction], "Fazione non valida")
    assert(finite(definition.maxHp) and definition.maxHp > 0, "HP massimi non validi")
    assert(finite(definition.damage) and definition.damage >= 0, "Danno non valido")
    assert(finite(definition.attacksPerSecond) and definition.attacksPerSecond > 0,
        "Velocità di attacco non valida")
    assert(finite(definition.range) and definition.range >= 0, "Gittata non valida")
    return true
end

-- Gli ID sono locali allo scenario e seguono l'array denso dello schieramento.
-- Nessun contatore globale e nessuna risoluzione degli attacchi in questo step.
function unit.createDeployment(definitions, deployment)
    assert(type(definitions) == "table", "Catalogo obbligatorio")
    for key, definition in pairs(definitions) do
        unit.validateDefinition(definition)
        assert(key == definition.id, "Chiave del catalogo diversa dall'ID")
    end
    assert(type(deployment) == "table", "Schieramento obbligatorio")
    local count = 0
    for key in pairs(deployment) do
        assert(type(key) == "number" and key >= 1 and key % 1 == 0
            and key < math.huge, "Lo schieramento deve essere un array denso")
        count = count + 1
    end
    local instances, board = {}, grid.new()
    for id = 1, count do
        local placement = deployment[id]
        assert(type(placement) == "table", "Lo schieramento deve essere un array denso")
        local definition = definitions[placement.definitionId]
        assert(definition, "Definizione sconosciuta")
        local instance = {
            id = id,
            definition = definition,
            team = placement.team,
            column = placement.column,
            row = placement.row,
            hp = definition.maxHp,
            attackElapsed = 0,
        }
        grid.place(board, instance.team, instance.column, instance.row, instance)
        instances[id] = instance
    end
    return instances, board
end

return unit
