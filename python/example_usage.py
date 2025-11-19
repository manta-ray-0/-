"""
Example usage of the Furniture Pipeline
========================================

This script demonstrates how to use the furniture pipeline
to process images and generate 3D models.
"""

import os
from pathlib import Path
from furniture_pipeline import FurniturePipeline


def example_single_image():
    """Example: Process a single furniture image"""
    print("="*60)
    print("Example 1: Single Image Processing")
    print("="*60)

    pipeline = FurniturePipeline(output_dir="./output")

    # Process single image
    image_path = "path/to/your/chair.png"

    # Skip ComfyUI for this example (assuming image is already processed)
    glb_path = pipeline.image_to_3d_replicate(
        image_path,
        furniture_name="ModernChair"
    )

    if glb_path:
        print(f"\n✓ Success! 3D model saved to: {glb_path}")
        print(f"  Import this in 3ds Max using:")
        print(f"  importGLBWithBoundingBox \"{glb_path}\"")
    else:
        print("\n✗ Failed to generate 3D model")


def example_batch_processing():
    """Example: Process multiple furniture images"""
    print("\n" + "="*60)
    print("Example 2: Batch Processing")
    print("="*60)

    pipeline = FurniturePipeline(output_dir="./output")

    # List of furniture images
    image_paths = [
        "furniture_images/chair_1.png",
        "furniture_images/chair_2.png",
        "furniture_images/table_1.png",
        "furniture_images/sofa_1.png",
    ]

    # Check which images actually exist
    existing_images = [img for img in image_paths if os.path.exists(img)]

    if not existing_images:
        print("\n⚠ No images found. Please update image_paths with valid paths.")
        print("  Create a 'furniture_images' folder and add some images.")
        return

    # Process all images
    results = pipeline.process_furniture_batch(
        image_paths=existing_images,
        use_comfyui=False,  # Set to True if ComfyUI is running
        api_provider="replicate"
    )

    # Generate MAXScript for automatic import
    if results:
        script_path = pipeline.generate_maxscript_import(results)
        print(f"\n✓ Batch processing complete!")
        print(f"  {len(results)} 3D models generated")
        print(f"\nNext step:")
        print(f"  1. Open 3ds Max")
        print(f"  2. Press F11 (MAXScript Listener)")
        print(f"  3. Run: filein \"{script_path}\"")
    else:
        print("\n✗ No models were generated")


def example_with_comfyui():
    """Example: Full pipeline with ComfyUI preprocessing"""
    print("\n" + "="*60)
    print("Example 3: Full Pipeline with ComfyUI")
    print("="*60)

    pipeline = FurniturePipeline(
        output_dir="./output",
        comfyui_url="http://127.0.0.1:8188"
    )

    image_paths = [
        "raw_furniture_images/chair_raw.jpg",
        "raw_furniture_images/table_raw.jpg",
    ]

    # Note: ComfyUI integration requires additional setup
    print("\n⚠ ComfyUI integration requires:")
    print("  1. ComfyUI running at http://127.0.0.1:8188")
    print("  2. Workflow with crop, upscale, and background removal")
    print("  3. ComfyUI API client configured")
    print("\nFor now, this is a placeholder. Manual processing recommended.")

    # When ComfyUI is ready:
    # results = pipeline.process_furniture_batch(
    #     image_paths=image_paths,
    #     use_comfyui=True,
    #     api_provider="replicate"
    # )


def example_custom_workflow():
    """Example: Custom workflow with fine control"""
    print("\n" + "="*60)
    print("Example 4: Custom Workflow")
    print("="*60)

    pipeline = FurniturePipeline(output_dir="./custom_output")

    # Step 1: Process image through ComfyUI (if available)
    # processed_image = pipeline.process_image_comfyui("raw_image.jpg")

    # For this example, use an already processed image
    processed_image = "processed/chair_nobg.png"

    if not os.path.exists(processed_image):
        print(f"\n⚠ Image not found: {processed_image}")
        print("  Please provide a processed image (cropped, upscaled, no background)")
        return

    # Step 2: Convert to 3D
    print(f"\nConverting to 3D: {processed_image}")
    glb_path = pipeline.image_to_3d_replicate(
        processed_image,
        furniture_name="CustomChair"
    )

    if not glb_path:
        print("✗ Failed to generate 3D model")
        return

    # Step 3: Generate MAXScript with custom parameters
    print("\nGenerating custom MAXScript...")

    custom_script = f"""
-- Custom import script
filein "maxscripts/03_GridPlacementSystem.ms"

-- Setup larger grid for this furniture
setupGridSystem gridSize:150 rows:15 cols:15

-- Import the model
furnitureObj = importGLBWithBoundingBox "{os.path.abspath(glb_path).replace(chr(92), chr(92)*2)}" furnitureName:"CustomChair"

-- Place at specific location with rotation
placeFurnitureAtGrid furnitureObj 5 5 rotation:45

print "Custom import complete!"
"""

    script_path = Path("./custom_output/custom_import.ms")
    script_path.parent.mkdir(exist_ok=True)

    with open(script_path, "w") as f:
        f.write(custom_script)

    print(f"✓ Custom script saved: {script_path}")


def setup_test_environment():
    """Create test directories and sample files"""
    print("\n" + "="*60)
    print("Setting up test environment")
    print("="*60)

    # Create directories
    dirs = [
        "furniture_images",
        "raw_furniture_images",
        "processed",
        "output"
    ]

    for dir_path in dirs:
        Path(dir_path).mkdir(exist_ok=True)
        print(f"✓ Created: {dir_path}/")

    print("\nTest environment ready!")
    print("\nNext steps:")
    print("  1. Add furniture images to 'furniture_images/' folder")
    print("  2. Set up API keys in .env file")
    print("  3. Run: python example_usage.py")


def check_configuration():
    """Check if everything is configured correctly"""
    print("\n" + "="*60)
    print("Configuration Check")
    print("="*60)

    checks = []

    # Check Python packages
    try:
        import requests
        checks.append(("✓", "requests library installed"))
    except ImportError:
        checks.append(("✗", "requests library missing (pip install requests)"))

    try:
        import replicate
        checks.append(("✓", "replicate library installed"))
    except ImportError:
        checks.append(("✗", "replicate library missing (pip install replicate)"))

    # Check environment variables
    replicate_token = os.getenv("REPLICATE_API_TOKEN")
    if replicate_token:
        checks.append(("✓", "REPLICATE_API_TOKEN configured"))
    else:
        checks.append(("⚠", "REPLICATE_API_TOKEN not set (.env file)"))

    hf_token = os.getenv("HUGGINGFACE_TOKEN")
    if hf_token:
        checks.append(("✓", "HUGGINGFACE_TOKEN configured"))
    else:
        checks.append(("⚠", "HUGGINGFACE_TOKEN not set (optional)"))

    # Check directories
    if Path("maxscripts").exists():
        checks.append(("✓", "maxscripts directory found"))
    else:
        checks.append(("✗", "maxscripts directory missing"))

    # Print results
    for status, message in checks:
        print(f"  {status} {message}")

    print("\n" + "="*60)

    # Summary
    errors = sum(1 for s, _ in checks if s == "✗")
    warnings = sum(1 for s, _ in checks if s == "⚠")

    if errors == 0 and warnings == 0:
        print("✓ All checks passed! Ready to go.")
    elif errors > 0:
        print(f"✗ {errors} error(s) found. Please fix before proceeding.")
    else:
        print(f"⚠ {warnings} warning(s). Some features may not work.")


if __name__ == "__main__":
    print("""
╔═══════════════════════════════════════════════════════════╗
║      Furniture Image to 3D Pipeline - Examples            ║
╚═══════════════════════════════════════════════════════════╝
""")

    # Run configuration check first
    check_configuration()

    # Uncomment the example you want to run:

    # example_single_image()
    # example_batch_processing()
    # example_with_comfyui()
    # example_custom_workflow()
    # setup_test_environment()

    print("\n" + "="*60)
    print("To run an example, uncomment it in the __main__ section")
    print("="*60)
