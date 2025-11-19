/*
=============================================================================
GLB Importer with Bounding Box System
=============================================================================
Description: Import GLB files and create bounding boxes for easy placement
Author: AI Assistant
Date: 2025-11-19
=============================================================================
*/

-- Furniture object structure
struct FurnitureObject (
    modelGroup,          -- Group containing the 3D model
    boundingBox,         -- Box helper for placement
    metadata,            -- Custom attributes (size, name, etc.)
    gridPosition = [0,0] -- Current grid position [row, col]
)

-- Import single GLB file with bounding box
fn importGLBWithBoundingBox glbFilePath furnitureName:unsupplied =
(
    if not doesFileExist glbFilePath then
    (
        print ("ERROR: File not found: " + glbFilePath)
        return undefined
    )

    print ("Importing GLB: " + glbFilePath)

    -- Get object count before import
    local objCountBefore = objects.count

    -- Import GLB file
    -- Note: 3ds Max 2021+ supports glTF/GLB natively
    local importSuccess = importFile glbFilePath \
                                     #noPrompt \
                                     using:GLTF_Import

    if not importSuccess then
    (
        print "ERROR: Failed to import GLB file"
        print "Make sure you have glTF plugin installed or use 3ds Max 2021+"
        return undefined
    )

    -- Get newly imported objects
    local importedObjects = #()
    for i = (objCountBefore + 1) to objects.count do
    (
        append importedObjects objects[i]
    )

    if importedObjects.count == 0 then
    (
        print "ERROR: No objects were imported"
        return undefined
    )

    print ("✓ Imported " + importedObjects.count as string + " objects")

    -- Create group for imported objects
    local groupName = if furnitureName != unsupplied then furnitureName else (getFilenameFile glbFilePath)
    local modelGroup = group importedObjects name:(groupName + "_Model")

    -- Calculate bounding box
    local bbox = nodeLocalBoundingBox modelGroup
    local bboxMin = bbox[1]
    local bboxMax = bbox[2]
    local bboxSize = bboxMax - bboxMin
    local bboxCenter = (bboxMin + bboxMax) / 2

    print ("  Bounding Box Size: [" + bboxSize.x as string + ", " + bboxSize.y as string + ", " + bboxSize.z as string + "]")

    -- Create bounding box helper (wireframe box)
    local helperBox = Box length:bboxSize.y \
                          width:bboxSize.x \
                          height:bboxSize.z \
                          pos:modelGroup.pos \
                          wirecolor:(color 0 255 0)
    helperBox.name = groupName + "_BBox"
    helperBox.boxMode = true  -- Wireframe only
    helperBox.renderable = false

    -- Add custom attributes to store metadata
    custAttributes.add helperBox \
        (attributes "FurnitureMetadata"
            parameters main rollout:params
            (
                originalFile type:#string default:glbFilePath
                furnitureName type:#string default:groupName
                sizeX type:#float default:bboxSize.x
                sizeY type:#float default:bboxSize.y
                sizeZ type:#float default:bboxSize.z
                gridRow type:#integer default:0
                gridCol type:#integer default:0
            )
            rollout params "Furniture Info"
            (
                label lbl1 "Original File:"
                edittext txt1 "" text:originalFile readonly:true
                label lbl2 "Name:"
                edittext txt2 "" text:furnitureName readonly:true
                label lbl3 ("Size: [" + (sizeX as string) + ", " + (sizeY as string) + ", " + (sizeZ as string) + "]")
                label lbl4 ("Grid Position: [" + (gridRow as string) + ", " + (gridCol as string) + "]")
            )
        )

    -- Group model and bounding box together
    local furnitureGroup = group #(modelGroup, helperBox) name:(groupName + "_Furniture")

    -- Create FurnitureObject struct
    local furnitureObj = FurnitureObject \
        modelGroup:modelGroup \
        boundingBox:helperBox \
        metadata:helperBox.FurnitureMetadata \
        gridPosition:[0, 0]

    print ("✓ Created bounding box helper: " + helperBox.name)
    print ("✓ Furniture object ready: " + furnitureGroup.name)
    print ""

    return furnitureObj
)

-- Import multiple GLB files from a directory
fn importGLBBatch folderPath pattern:"*.glb" =
(
    if folderPath == undefined or not doesFileExist folderPath then
    (
        print "ERROR: Invalid folder path"
        return #()
    )

    -- Get all GLB files in folder
    local glbFiles = getFiles (folderPath + "\\" + pattern)

    if glbFiles.count == 0 then
    (
        print ("No GLB files found in: " + folderPath)
        return #()
    )

    print "======================================"
    print ("Batch Importing " + glbFiles.count as string + " GLB files")
    print "======================================"
    print ""

    local furnitureObjects = #()
    local spacing = 200  -- Space between imported objects

    for i = 1 to glbFiles.count do
    (
        print ("Processing [" + i as string + "/" + glbFiles.count as string + "]: " + (filenameFromPath glbFiles[i]))

        local furnitureObj = importGLBWithBoundingBox glbFiles[i]

        if furnitureObj != undefined then
        (
            -- Offset position for visibility
            furnitureObj.modelGroup.parent.pos = [i * spacing, 0, 0]

            append furnitureObjects furnitureObj
        )
    )

    print ""
    print "======================================"
    print ("Batch Import Complete: " + furnitureObjects.count as string + "/" + glbFiles.count as string + " succeeded")
    print "======================================"
    print ""

    return furnitureObjects
)

-- Get bounding box dimensions
fn getFurnitureDimensions furnitureObj =
(
    if furnitureObj == undefined or furnitureObj.boundingBox == undefined then
        return [0, 0, 0]

    local meta = furnitureObj.metadata
    return [meta.sizeX, meta.sizeY, meta.sizeZ]
)

-- Calculate grid cells occupied by furniture
fn calculateGridOccupancy furnitureObj gridSize:100 =
(
    local dims = getFurnitureDimensions furnitureObj
    local cellsX = ceil (dims.x / gridSize)
    local cellsY = ceil (dims.y / gridSize)

    return [cellsY, cellsX]  -- [rows, cols]
)

-- Helper: Show/Hide bounding boxes
fn toggleBoundingBoxes show:true =
(
    local bboxes = for obj in objects where matchPattern obj.name pattern:"*_BBox" collect obj

    for bbox in bboxes do
    (
        bbox.isHidden = not show
    )

    print ((if show then "Shown" else "Hidden") + " " + bboxes.count as string + " bounding boxes")
)

-- Interactive GLB import dialog
fn importGLBDialog =
(
    local glbFile = getOpenFileName caption:"Select GLB File" \
                                     types:"glTF Binary (*.glb)|*.glb|All Files (*.*)|*.*"

    if glbFile != undefined then
    (
        local nameInput = dotNetObject "System.Windows.Forms.InputBox"
        local furnitureName = getFilenameFile glbFile

        local result = importGLBWithBoundingBox glbFile furnitureName:furnitureName

        if result != undefined then
        (
            messageBox ("Successfully imported: " + furnitureName) title:"Import Complete"
            max tool zoomextents sel
        )
        else
        (
            messageBox "Failed to import GLB file. Check listener for errors." title:"Import Failed"
        )
    )
)

-- Batch import dialog
fn importGLBBatchDialog =
(
    local folderPath = getSavePath caption:"Select Folder with GLB Files"

    if folderPath != undefined then
    (
        local result = importGLBBatch folderPath

        if result.count > 0 then
        (
            messageBox (result.count as string + " furniture items imported successfully!") title:"Batch Import Complete"
            max tool zoomextents all
        )
    )
)

print "GLB Importer Script Loaded"
print "--------------------------------"
print "Functions:"
print "  importGLBWithBoundingBox <filepath> furnitureName:<name>"
print "  importGLBBatch <folderpath> pattern:\"*.glb\""
print "  importGLBDialog()  -- Interactive single file import"
print "  importGLBBatchDialog()  -- Interactive batch import"
print "  toggleBoundingBoxes show:true"
print "  getFurnitureDimensions <furnitureObj>"
print "  calculateGridOccupancy <furnitureObj> gridSize:100"
print ""

-- Example usage:
-- importGLBDialog()
-- importGLBBatchDialog()
