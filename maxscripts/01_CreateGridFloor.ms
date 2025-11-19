/*
=============================================================================
Grid Floor System for 3ds Max
=============================================================================
Description: Creates a parametric grid floor for furniture placement
Author: AI Assistant
Date: 2025-11-19
=============================================================================
*/

-- Configuration Parameters
struct GridConfig (
    gridSize = 100,          -- Size of each grid cell (cm)
    gridRows = 20,           -- Number of rows
    gridCols = 20,           -- Number of columns
    floorHeight = 0,         -- Z height of floor
    showGridLines = true,    -- Show visual grid lines
    gridColor = color 150 150 150,  -- Grid line color
    snapEnabled = true       -- Enable grid snapping
)

-- Create Grid Floor Function
fn createGridFloor config: =
(
    local cfg = if config != unsupplied then config else GridConfig()

    -- Calculate total dimensions
    local totalWidth = cfg.gridSize * cfg.gridCols
    local totalLength = cfg.gridSize * cfg.gridRows

    print "======================================"
    print "Creating Grid Floor System"
    print "======================================"
    print ("Grid Cell Size: " + cfg.gridSize as string + " units")
    print ("Grid Dimensions: " + cfg.gridRows as string + " x " + cfg.gridCols as string)
    print ("Total Size: " + totalLength as string + " x " + totalWidth as string)
    print ""

    -- Create main floor plane
    local floorPlane = Plane length:totalLength width:totalWidth \
                            lengthsegs:1 widthsegs:1 \
                            pos:[totalWidth/2, totalLength/2, cfg.floorHeight]
    floorPlane.name = "GridFloor_Main"

    -- Apply material to floor
    local floorMat = StandardMaterial name:"FloorMaterial"
    floorMat.diffuse = color 200 200 200
    floorMat.specular = color 50 50 50
    floorMat.glossiness = 20
    floorPlane.material = floorMat

    print ("✓ Main floor created: " + floorPlane.name)

    -- Create grid lines layer
    local gridLayer = LayerManager.newLayerFromName "GridLines"

    if cfg.showGridLines then
    (
        -- Create vertical lines (columns)
        for col = 0 to cfg.gridCols do
        (
            local xPos = col * cfg.gridSize
            local line = Line pos:[xPos, 0, cfg.floorHeight + 0.1]

            addNewSpline line
            addKnot line 1 #corner #line [0, 0, 0]
            addKnot line 1 #corner #line [0, totalLength, 0]
            updateShape line

            line.name = "GridLine_V_" + col as string
            line.wirecolor = cfg.gridColor
            line.render_displayRenderMesh = false
            gridLayer.addNode line
        )

        -- Create horizontal lines (rows)
        for row = 0 to cfg.gridRows do
        (
            local yPos = row * cfg.gridSize
            local line = Line pos:[0, yPos, cfg.floorHeight + 0.1]

            addNewSpline line
            addKnot line 1 #corner #line [0, 0, 0]
            addKnot line 1 #corner #line [totalWidth, 0, 0]
            updateShape line

            line.name = "GridLine_H_" + row as string
            line.wirecolor = cfg.gridColor
            line.render_displayRenderMesh = false
            gridLayer.addNode line
        )

        print ("✓ Grid lines created: " + (cfg.gridRows + cfg.gridCols + 2) as string + " lines")
    )

    -- Create grid helper text (optional - for small grids)
    if cfg.gridRows <= 10 and cfg.gridCols <= 10 then
    (
        for row = 0 to cfg.gridRows - 1 do
        (
            for col = 0 to cfg.gridCols - 1 do
            (
                local xPos = col * cfg.gridSize + cfg.gridSize / 2
                local yPos = row * cfg.gridSize + cfg.gridSize / 2

                local coordText = Text text:((row as string) + "," + (col as string)) \
                                      size:5 \
                                      pos:[xPos, yPos, cfg.floorHeight + 0.5]
                coordText.name = "GridCoord_" + row as string + "_" + col as string
                coordText.wirecolor = color 100 100 100
                gridLayer.addNode coordText
            )
        )
        print ("✓ Grid coordinates labeled")
    )

    -- Set grid spacing for viewport snapping
    if cfg.snapEnabled then
    (
        gridSpacing = cfg.gridSize
        snapMode.type = #grid
        snapMode.active = true
        print ("✓ Grid snapping enabled: " + cfg.gridSize as string + " units")
    )

    -- Center viewport on grid
    max tool zoomextents all

    print ""
    print "======================================"
    print "Grid Floor System Created Successfully!"
    print "======================================"
    print ""
    print "Usage:"
    print "  - Grid coordinates: [row, col]"
    print "  - Each cell: " + cfg.gridSize as string + " x " + cfg.gridSize as string + " units"
    print "  - Snapping: " + (if cfg.snapEnabled then "ENABLED" else "DISABLED")
    print ""

    return floorPlane
)

-- Grid Coordinate Conversion Functions
fn gridCoordsToWorld row col gridSize:100 =
(
    -- Convert grid [row, col] to world [x, y, z] position (center of cell)
    local x = col * gridSize + gridSize / 2
    local y = row * gridSize + gridSize / 2
    local z = 0
    return [x, y, z]
)

fn worldCoordsToGrid pos gridSize:100 =
(
    -- Convert world position to grid [row, col]
    local col = floor (pos.x / gridSize)
    local row = floor (pos.y / gridSize)
    return [row, col]
)

-- Test if grid position is valid
fn isValidGridPosition row col maxRows maxCols =
(
    return (row >= 0 and row < maxRows and col >= 0 and col < maxCols)
)

-- Main execution when script is run
print "Grid Floor System Script Loaded"
print "--------------------------------"
print "Usage:"
print "  createGridFloor()  -- Create default 20x20 grid"
print "  createGridFloor config:(GridConfig gridSize:50 gridRows:10 gridCols:10)"
print ""
print "Functions:"
print "  gridCoordsToWorld row col gridSize:100"
print "  worldCoordsToGrid pos gridSize:100"
print "  isValidGridPosition row col maxRows maxCols"
print ""

-- Uncomment to auto-create grid when script runs:
-- createGridFloor()
