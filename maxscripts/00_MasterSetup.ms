/*
=============================================================================
Master Setup Script - Furniture Placement System
=============================================================================
Description: One-click setup for the entire furniture placement system
Author: AI Assistant
Date: 2025-11-19

Usage: Just run this script in 3ds Max to set up everything!
=============================================================================
*/

(
    -- Clear listener
    clearListener()

    print "╔═══════════════════════════════════════════════════════════╗"
    print "║   Furniture Grid Placement System - Master Setup         ║"
    print "╚═══════════════════════════════════════════════════════════╝"
    print ""

    -- Get script directory
    local scriptDir = getFilenamePath (getThisScriptFilename())
    print ("Script directory: " + scriptDir)
    print ""

    -- Load all modules
    print "Loading modules..."
    print "-------------------"

    local modules = #(
        "01_CreateGridFloor.ms",
        "02_ImportGLBWithBoundingBox.ms",
        "03_GridPlacementSystem.ms"
    )

    local loadedModules = 0

    for moduleName in modules do
    (
        local modulePath = scriptDir + moduleName

        if doesFileExist modulePath then
        (
            try
            (
                fileIn modulePath
                print ("  ✓ Loaded: " + moduleName)
                loadedModules += 1
            )
            catch
            (
                print ("  ✗ Error loading: " + moduleName)
                print ("    " + (getCurrentException()))
            )
        )
        else
        (
            print ("  ✗ Not found: " + moduleName)
            print ("    Expected at: " + modulePath)
        )
    )

    print ""

    if loadedModules == modules.count then
    (
        print "✓ All modules loaded successfully!"
        print ""

        -- Interactive setup
        rollout setupDialog "Furniture System Setup" width:300
        (
            group "Grid Configuration"
            (
                spinner spnGridSize "Cell Size:" range:[10, 500, 100] type:#integer fieldwidth:60
                spinner spnRows "Rows:" range:[5, 50, 20] type:#integer fieldwidth:60
                spinner spnCols "Columns:" range:[5, 50, 20] type:#integer fieldwidth:60
            )

            group "Options"
            (
                checkbox chkGridLines "Show Grid Lines" checked:true
                checkbox chkLabels "Show Coordinate Labels" checked:false
                checkbox chkSnapping "Enable Grid Snapping" checked:true
            )

            button btnCreate "Create Grid System" width:260 height:40

            label lblStatus "" width:260 height:30

            group "Quick Actions"
            (
                button btnImportSingle "Import Single GLB..." width:260
                button btnImportBatch "Import Folder of GLBs..." width:260
                button btnClearGrid "Clear Grid" width:260
            )

            group "Statistics"
            (
                button btnStats "Show Statistics" width:125
                button btnVisualize "Visualize Occupancy" width:125 across:2
            )

            on btnCreate pressed do
            (
                try
                (
                    lblStatus.text = "Creating grid..."

                    -- Create grid with settings
                    local config = GridConfig \
                        gridSize:spnGridSize.value \
                        gridRows:spnRows.value \
                        gridCols:spnCols.value \
                        showGridLines:chkGridLines.checked \
                        snapEnabled:chkSnapping.checked

                    createGridFloor config:config

                    -- Set global variables
                    g_gridSize = spnGridSize.value
                    g_gridRows = spnRows.value
                    g_gridCols = spnCols.value

                    -- Initialize occupancy
                    initializeGridOccupancy g_gridRows g_gridCols

                    lblStatus.text = "✓ Grid created successfully!"

                    max tool zoomextents all
                )
                catch
                (
                    lblStatus.text = "✗ Error creating grid"
                    messageBox ("Error: " + (getCurrentException()))
                )
            )

            on btnImportSingle pressed do
            (
                importGLBDialog()
            )

            on btnImportBatch pressed do
            (
                importGLBBatchDialog()
            )

            on btnClearGrid pressed do
            (
                if queryBox "Clear grid and delete all furniture?" title:"Confirm Clear" then
                (
                    clearGrid deleteObjects:true
                    lblStatus.text = "Grid cleared"
                )
            )

            on btnStats pressed do
            (
                getGridStatistics()
            )

            on btnVisualize pressed do
            (
                visualizeGridOccupancy()
                lblStatus.text = "Occupancy visualized"
            )
        )

        createDialog setupDialog

        print "═══════════════════════════════════════════════════════════"
        print "Setup Complete!"
        print "═══════════════════════════════════════════════════════════"
        print ""
        print "Available Functions:"
        print "  setupGridSystem()            - Quick grid setup"
        print "  importGLBDialog()            - Import single GLB"
        print "  importGLBBatchDialog()       - Import multiple GLBs"
        print "  autoPlaceFurniture <obj>     - Auto-place furniture"
        print "  getGridStatistics()          - Show grid stats"
        print "  visualizeGridOccupancy()     - Visualize occupancy"
        print ""
        print "Examples:"
        print "  obj = importGLBWithBoundingBox \"C:\\\\models\\\\chair.glb\""
        print "  autoPlaceFurniture obj"
        print ""
        print "Happy modeling! 🎨"
        print "═══════════════════════════════════════════════════════════"
    )
    else
    (
        print "═══════════════════════════════════════════════════════════"
        print "✗ Setup Failed!"
        print "═══════════════════════════════════════════════════════════"
        print ""
        print ("Loaded " + loadedModules as string + " of " + modules.count as string + " modules")
        print "Please check that all script files are in the correct location."
        print ""
    )
)
