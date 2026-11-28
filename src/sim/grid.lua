local grid = { columns = 8, rows = 6, maxUnitsPerTeam = 8 }

local function integer(value)
    return type(value) == "number" and value == value
        and value > -math.huge and value < math.huge and value % 1 == 0
end

function grid.isValidCoordinate(column, row)
    return integer(column) and integer(row)
        and column >= 1 and column <= grid.columns
        and row >= 1 and row <= grid.rows
end

function grid.isValidTeam(team)
    return team == "enemy" or team == "player"
end

function grid.isInZone(team, column, row)
    return grid.isValidCoordinate(column, row) and grid.isValidTeam(team)
        and ((team == "enemy" and row <= 3) or (team == "player" and row >= 4))
end

function grid.manhattan(columnA, rowA, columnB, rowB)
    assert(grid.isValidCoordinate(columnA, rowA), "Prima coordinata non valida")
    assert(grid.isValidCoordinate(columnB, rowB), "Seconda coordinata non valida")
    return math.abs(columnA - columnB) + math.abs(rowA - rowB)
end

function grid.new()
    return { cells = {}, counts = { enemy = 0, player = 0 } }
end

function grid.get(board, column, row)
    assert(grid.isValidCoordinate(column, row), "Coordinate non valide")
    return board.cells[(row - 1) * grid.columns + column]
end

function grid.place(board, team, column, row, occupant)
    assert(grid.isValidTeam(team), "Squadra non valida")
    assert(grid.isInZone(team, column, row), "Coordinate o zona non valide")
    assert(occupant ~= nil and occupant ~= false, "Occupante obbligatorio")
    assert(not grid.get(board, column, row), "Casella già occupata")
    assert(board.counts[team] < grid.maxUnitsPerTeam, "Limite della squadra superato")
    board.cells[(row - 1) * grid.columns + column] = occupant
    board.counts[team] = board.counts[team] + 1
    return occupant
end

return grid
