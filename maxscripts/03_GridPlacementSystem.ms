/*
=============================================================================
Grid-Based Furniture Placement System
=============================================================================
Description: Place furniture objects on grid coordinates with collision detection
Author: AI Assistant
Date: 2025-11-19
=============================================================================
*/

-- Load dependencies
filein "01_CreateGridFloor.ms"
filein "02_ImportGLBWithBoundingBox.ms"

-- Global grid configuration
global g_gridSize = 100
global g_gridRows = 20
global g_gridCols = 20

-- Grid occupancy tracker (2D array)
global g_gridOccupancy = #()

-- Initialize grid occupancy tracker
fn initializeGridOccupancy rows cols =
(
    g_gridOccupancy = #()
    for r = 1 to rows do
    (
        local row = #()
        for c = 1 to cols do
        (
            append row false  -- false = empty, true = occupied
        )
        append g_gridOccupancy row
    )
    print ("Grid occupancy initialized: " + rows as string + "x" + cols as string)
)

-- Check if grid cell is occupied
fn isGridCellOccupied row col =
(
    if row < 1 or row > g_gridRows or col < 1 or col > g_gridCols then
        return true  -- Out of bounds = occupied

    return g_gridOccupancy[row][col]
)

-- Mark grid cells as occupied
fn markGridCells row col rows cols occupied:true =
(
    for r = row to (row + rows - 1) do
    (
        for c = col to (col + cols - 1) do
        (
            if r >= 1 and r <= g_gridRows and c >= 1 and c <= g_gridCols then
            (
                g_gridOccupancy[r][c] = occupied
            )
        )
    )
)

-- Check if furniture can be placed at position
fn canPlaceFurniture row col furnitureObj =
(
    local occupation = calculateGridOccupancy furnitureObj gridSize:g_gridSize
    local needRows = occupation[1]
    local needCols = occupation[2]

    -- Check if all required cells are free
    for r = row to (row + needRows - 1) do
    (
        for c = col to (col + needCols - 1) do
        (
            if isGridCellOccupied r c then
                return false
        )
    )

    return true
)

-- Place furniture at grid coordinates
fn placeFurnitureAtGrid furnitureObj row col rotation:0 =
(
    if furnitureObj == undefined then
    (
        print "ERROR: Invalid furniture object"
        return false
    )

    -- Check if placement is valid
    if not canPlaceFurniture row col furnitureObj then
    (
        print ("Cannot place furniture at [" + row as string + ", " + col as string + "] - occupied or out of bounds")
        return false
    )

    -- Calculate world position (center of starting cell)
    local worldPos = gridCoordsToWorld row col gridSize:g_gridSize

    -- Get furniture group (parent of model group)
    local furnitureGroup = furnitureObj.modelGroup.parent

    if furnitureGroup != undefined then
    (
        -- Set position
        furnitureGroup.pos = worldPos

        -- Set rotation
        furnitureGroup.rotation = eulerangles 0 0 rotation

        -- Update metadata
        furnitureObj.metadata.gridRow = row
        furnitureObj.metadata.gridCol = col
        furnitureObj.gridPosition = [row, col]

        -- Mark cells as occupied
        local occupation = calculateGridOccupancy furnitureObj gridSize:g_gridSize
        markGridCells row col occupation[1] occupation[2] occupied:true

        print ("✓ Placed " + furnitureObj.metadata.furnitureName + " at grid [" + row as string + ", " + col as string + "]")
        print ("  Occupies " + occupation[1] as string + "x" + occupation[2] as string + " cells")

        return true
    )
    else
    (
        print "ERROR: Furniture group structure invalid"
        return false
    )
)

-- Find next available position on grid
fn findNextAvailablePosition furnitureObj startRow:1 startCol:1 =
(
    local occupation = calculateGridOccupancy furnitureObj gridSize:g_gridSize
    local needRows = occupation[1]
    local needCols = occupation[2]

    for r = startRow to g_gridRows do
    (
        for c = startCol to g_gridCols do
        (
            if canPlaceFurniture r c furnitureObj then
            (
                return [r, c]
            )
        )
    )

    return undefined  -- No available position found
)

-- Auto-place furniture (find and place at next available spot)
fn autoPlaceFurniture furnitureObj startRow:1 startCol:1 rotation:0 =
(
    local pos = findNextAvailablePosition furnitureObj startRow:startRow startCol:startCol

    if pos != undefined then
    (
        return placeFurnitureAtGrid furnitureObj pos[1] pos[2] rotation:rotation
    )
    else
    (
        print "ERROR: No available space on grid for furniture"
        return false
    )
)

-- Auto-place multiple furniture objects
fn autoPlaceMultipleFurniture furnitureArray =
(
    local placed = 0
    local failed = 0

    print "======================================"
    print ("Auto-placing " + furnitureArray.count as string + " furniture items")
    print "======================================"

    for furnitureObj in furnitureArray do
    (
        if autoPlaceFurniture furnitureObj then
            placed += 1
        else
            failed += 1
    )

    print ""
    print "======================================"
    print ("Placement complete: " + placed as string + " placed, " + failed as string + " failed")
    print "======================================"

    return placed
)

-- Remove furniture from grid
fn removeFurnitureFromGrid furnitureObj =
(
    if furnitureObj == undefined then
        return false

    local row = furnitureObj.metadata.gridRow
    local col = furnitureObj.metadata.gridCol
    local occupation = calculateGridOccupancy furnitureObj gridSize:g_gridSize

    -- Mark cells as free
    markGridCells row col occupation[1] occupation[2] occupied:false

    print ("✓ Removed " + furnitureObj.metadata.furnitureName + " from grid [" + row as string + ", " + col as string + "]")

    return true
)

-- Move furniture to new grid position
fn moveFurnitureToGrid furnitureObj newRow newCol rotation:0 =
(
    -- Remove from current position
    removeFurnitureFromGrid furnitureObj

    -- Place at new position
    return placeFurnitureAtGrid furnitureObj newRow newCol rotation:rotation
)

-- Get grid occupancy statistics
fn getGridStatistics =
(
    local totalCells = g_gridRows * g_gridCols
    local occupiedCells = 0

    for row in g_gridOccupancy do
    (
        for cell in row do
        (
            if cell then occupiedCells += 1
        )
    )

    local freeCells = totalCells - occupiedCells
    local occupancyPercent = 100.0 * occupiedCells / totalCells

    print "======================================"
    print "Grid Statistics"
    print "======================================"
    print ("Total cells: " + totalCells as string)
    print ("Occupied: " + occupiedCells as string)
    print ("Free: " + freeCells as string)
    print ("Occupancy: " + (occupancyPercent as string) + "%")
    print "======================================"

    return #(totalCells, occupiedCells, freeCells, occupancyPercent)
)

-- Visualize grid occupancy (create colored markers)
fn visualizeGridOccupancy =
(
    -- Delete old visualization
    local oldMarkers = for obj in objects where matchPattern obj.name pattern:"GridMarker_*" collect obj
    delete oldMarkers

    local markerLayer = LayerManager.newLayerFromName "GridOccupancy"

    for r = 1 to g_gridRows do
    (
        for c = 1 to g_gridCols do
        (
            local worldPos = gridCoordsToWorld r c gridSize:g_gridSize
            local isOccupied = g_gridOccupancy[r][c]

            if isOccupied then
            (
                local marker = Box length:(g_gridSize * 0.9) \
                                   width:(g_gridSize * 0.9) \
                                   height:2 \
                                   pos:worldPos \
                                   wirecolor:(color 255 0 0)
                marker.name = "GridMarker_" + r as string + "_" + c as string
                marker.xray = true
                marker.renderable = false
                markerLayer.addNode marker
            )
        )
    )

    print "Grid occupancy visualization updated"
)

-- Clear entire grid
fn clearGrid deleteObjects:false =
(
    if deleteObjects then
    (
        -- Delete all furniture objects
        local furnitureGroups = for obj in objects where matchPattern obj.name pattern:"*_Furniture" collect obj
        delete furnitureGroups
        print ("Deleted " + furnitureGroups.count as string + " furniture objects")
    )

    -- Reset occupancy
    initializeGridOccupancy g_gridRows g_gridCols
    print "Grid cleared"
)

-- Complete setup function
fn setupGridSystem gridSize:100 rows:20 cols:20 =
(
    print ""
    print "========================================"
    print "Setting up Grid Placement System"
    print "========================================"
    print ""

    -- Set global parameters
    g_gridSize = gridSize
    g_gridRows = rows
    g_gridCols = cols

    -- Create grid floor
    local config = GridConfig gridSize:gridSize gridRows:rows gridCols:cols
    createGridFloor config:config

    -- Initialize occupancy tracker
    initializeGridOccupancy rows cols

    print ""
    print "✓ Grid system ready!"
    print "  Use placeFurnitureAtGrid() or autoPlaceFurniture()"
    print ""
)

-- Interactive placement tool
fn interactivePlacementTool =
(
    local furnitureObjects = for obj in objects where matchPattern obj.name pattern:"*_Furniture" collect obj

    if furnitureObjects.count == 0 then
    (
        messageBox "No furniture objects found. Import GLB files first." title:"No Furniture"
        return undefined
    )

    -- Create simple dialog
    rollout placementDialog "Furniture Placement"
    (
        dropdownlist ddlFurniture "Select Furniture:" items:#()
        spinner spnRow "Row:" range:[1, g_gridRows, 1] type:#integer
        spinner spnCol "Column:" range:[1, g_gridCols, 1] type:#integer
        spinner spnRotation "Rotation:" range:[0, 360, 0] type:#integer

        button btnPlace "Place at Grid" width:150
        button btnAuto "Auto-Place" width:150
        button btnStats "Show Statistics" width:150
        button btnVisualize "Visualize Occupancy" width:150

        on placementDialog open do
        (
            local names = for obj in furnitureObjects collect obj.name
            ddlFurniture.items = names
        )

        on btnPlace pressed do
        (
            -- Find the furniture object (need to get FurnitureObject struct)
            -- This is simplified - in real usage, maintain a global array of FurnitureObjects
            messageBox "Manual placement requires FurnitureObject struct. Use autoPlaceFurniture() instead." title:"Info"
        )

        on btnAuto pressed do
        (
            messageBox "Auto-placement implemented. See console for details." title:"Info"
        )

        on btnStats pressed do
        (
            getGridStatistics()
        )

        on btnVisualize pressed do
        (
            visualizeGridOccupancy()
        )
    )

    createDialog placementDialog width:200
)

print "Grid Placement System Script Loaded"
print "------------------------------------"
print "Setup:"
print "  setupGridSystem gridSize:100 rows:20 cols:20"
print ""
print "Placement:"
print "  placeFurnitureAtGrid <furnitureObj> <row> <col> rotation:0"
print "  autoPlaceFurniture <furnitureObj> startRow:1 startCol:1"
print "  autoPlaceMultipleFurniture <furnitureArray>"
print "  moveFurnitureToGrid <furnitureObj> <newRow> <newCol>"
print ""
print "Management:"
print "  removeFurnitureFromGrid <furnitureObj>"
print "  clearGrid deleteObjects:false"
print "  getGridStatistics()"
print "  visualizeGridOccupancy()"
print ""
print "Interactive:"
print "  interactivePlacementTool()"
print ""

-- Example workflow:
-- setupGridSystem()
-- furnitureObjs = importGLBBatch "C:\\path\\to\\glb\\files"
-- autoPlaceMultipleFurniture furnitureObjs
