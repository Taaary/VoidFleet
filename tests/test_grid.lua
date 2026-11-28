local lu = require("vendor.luaunit")
local grid = require("src.sim.grid")
local test = {}

function test.testDimensioni()
    lu.assertEquals({ grid.columns, grid.rows, grid.maxUnitsPerTeam }, { 8, 6, 8 })
end

function test.testCoordinateValide()
    for column = 1, 8 do
        for row = 1, 6 do lu.assertTrue(grid.isValidCoordinate(column, row)) end
    end
end

function test.testLimiti()
    for _, position in ipairs({ {0,1}, {9,1}, {1,0}, {1,7} }) do
        lu.assertFalse(grid.isValidCoordinate(unpack(position)))
    end
end

function test.testCoordinateNonIntereENonFinite()
    for _, value in ipairs({ 1.5, "1", false, math.huge, -math.huge, 0/0 }) do
        lu.assertFalse(grid.isValidCoordinate(value, 1))
        lu.assertFalse(grid.isValidCoordinate(1, value))
    end
    lu.assertFalse(grid.isValidCoordinate(nil, 1))
end

function test.testZoneESquadre()
    for row = 1, 6 do
        lu.assertEquals(grid.isInZone("enemy", 1, row), row <= 3)
        lu.assertEquals(grid.isInZone("player", 8, row), row >= 4)
    end
    lu.assertFalse(grid.isInZone("other", 1, 1))
    lu.assertFalse(grid.isInZone(nil, 1, 1))
    lu.assertFalse(grid.isInZone("enemy", 9, 1))
end

function test.testOccupazione()
    local board, occupant = grid.new(), {}
    lu.assertNil(grid.get(board, 1, 1))
    lu.assertIs(grid.place(board, "enemy", 1, 1, occupant), occupant)
    lu.assertIs(grid.get(board, 1, 1), occupant)
    lu.assertError(grid.place, board, "enemy", 1, 1, {})
    lu.assertEquals(board.counts.enemy, 1)
end

function test.testInserimentiInvalidiNonMutanoGriglia()
    local board = grid.new()
    for _, placement in ipairs({ {"other",1,1}, {"enemy",1,4},
        {"player",1,3}, {"enemy",1.5,1}, {"enemy",9,1} }) do
        lu.assertError(grid.place, board, placement[1], placement[2], placement[3], {})
    end
    lu.assertError(grid.place, board, "enemy", 1, 1, nil)
    lu.assertEquals(board, grid.new())
end

function test.testLimitePerEntrambeLeSquadre()
    local board = grid.new()
    for column = 1, 8 do
        grid.place(board, "enemy", column, 1, {})
        grid.place(board, "player", column, 4, {})
    end
    lu.assertError(grid.place, board, "enemy", 1, 2, {})
    lu.assertError(grid.place, board, "player", 1, 5, {})
    lu.assertEquals(board.counts, { enemy = 8, player = 8 })
    lu.assertNil(grid.get(board, 1, 2))
end

function test.testGriglieIndipendenti()
    local a, b = grid.new(), grid.new()
    grid.place(a, "enemy", 1, 1, {})
    lu.assertNil(grid.get(b, 1, 1))
end

function test.testManhattan()
    lu.assertEquals(grid.manhattan(1, 1, 8, 6), 12)
    lu.assertEquals(grid.manhattan(3, 3, 3, 4), 1)
    lu.assertEquals(grid.manhattan(2, 2, 2, 2), 0)
    lu.assertEquals(grid.manhattan(8, 6, 1, 1), 12)
    lu.assertError(grid.manhattan, 0, 1, 1, 1)
end

return test
