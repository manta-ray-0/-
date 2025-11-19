"""
=============================================================================
Furniture Image to 3D Pipeline
=============================================================================
Description: Process furniture images through ComfyUI and HunyuanGD-2 API
             to generate 3D models for 3ds Max placement
Author: AI Assistant
Date: 2025-11-19

Pipeline:
  1. ComfyUI: Crop + Upscale + Background Removal
  2. HunyuanGD-2 API: 2D Image → 3D GLB Model
  3. Download GLB files
  4. (Optional) Trigger 3ds Max import
=============================================================================
"""

import os
import json
import time
import requests
from pathlib import Path
from typing import Optional, List, Dict
import logging

# Setup logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)


class FurniturePipeline:
    """Main pipeline orchestrator"""

    def __init__(
        self,
        output_dir: str = "./output",
        comfyui_url: str = "http://127.0.0.1:8188",
        replicate_api_token: Optional[str] = None
    ):
        """
        Initialize the pipeline

        Args:
            output_dir: Directory to save processed images and 3D models
            comfyui_url: ComfyUI server URL
            replicate_api_token: Replicate API token for HunyuanGD-2
        """
        self.output_dir = Path(output_dir)
        self.output_dir.mkdir(exist_ok=True, parents=True)

        self.processed_images_dir = self.output_dir / "processed_images"
        self.glb_models_dir = self.output_dir / "glb_models"

        self.processed_images_dir.mkdir(exist_ok=True)
        self.glb_models_dir.mkdir(exist_ok=True)

        self.comfyui_url = comfyui_url
        self.replicate_api_token = replicate_api_token or os.getenv("REPLICATE_API_TOKEN")

        logger.info(f"Pipeline initialized")
        logger.info(f"  Output dir: {self.output_dir}")
        logger.info(f"  ComfyUI URL: {self.comfyui_url}")
        logger.info(f"  Replicate API: {'✓ Configured' if self.replicate_api_token else '✗ Not configured'}")

    def process_image_comfyui(
        self,
        image_path: str,
        workflow_path: Optional[str] = None
    ) -> Optional[str]:
        """
        Process image through ComfyUI workflow

        Args:
            image_path: Path to input furniture image
            workflow_path: Path to ComfyUI workflow JSON (optional)

        Returns:
            Path to processed image (cropped, upscaled, background removed)
        """
        logger.info(f"Processing image through ComfyUI: {image_path}")

        # This is a placeholder - actual implementation depends on your ComfyUI workflow
        # You would typically:
        # 1. Upload image to ComfyUI
        # 2. Trigger workflow via API
        # 3. Wait for completion
        # 4. Download result

        try:
            # Example ComfyUI API call structure
            # Adjust based on your actual workflow

            # For now, we'll assume the image is already processed by ComfyUI
            # and just copy it to the output directory

            image_name = Path(image_path).stem
            output_path = self.processed_images_dir / f"{image_name}_processed.png"

            # TODO: Implement actual ComfyUI API integration
            # For now, just note that this step should be done
            logger.warning("ComfyUI integration not fully implemented - using placeholder")
            logger.info("  Please ensure your ComfyUI workflow includes:")
            logger.info("    - Image cropping")
            logger.info("    - Upscaling")
            logger.info("    - Background removal")

            # Copy or reference the processed image
            # In real usage, this would be the output from ComfyUI

            return str(output_path)

        except Exception as e:
            logger.error(f"Error processing image in ComfyUI: {e}")
            return None

    def image_to_3d_replicate(
        self,
        image_path: str,
        furniture_name: str
    ) -> Optional[str]:
        """
        Convert 2D image to 3D model using HunyuanGD-2 via Replicate

        Args:
            image_path: Path to processed furniture image
            furniture_name: Name for the furniture item

        Returns:
            Path to downloaded GLB file
        """
        if not self.replicate_api_token:
            logger.error("Replicate API token not configured")
            logger.info("Set REPLICATE_API_TOKEN environment variable or pass to constructor")
            return None

        logger.info(f"Converting to 3D: {furniture_name}")

        try:
            import replicate

            # Read image file
            with open(image_path, "rb") as f:
                image_data = f.read()

            # Call HunyuanGD-2 API
            # Note: Adjust model version and parameters as needed
            logger.info("  Calling HunyuanGD-2 API...")

            output = replicate.run(
                "ndreca/hunyuan3d-2",
                input={
                    "image": image_data,
                    # Add other parameters as needed
                }
            )

            # Download GLB file
            glb_url = output  # Assuming output is a URL to GLB file
            glb_path = self.glb_models_dir / f"{furniture_name}.glb"

            logger.info(f"  Downloading GLB from: {glb_url}")
            response = requests.get(glb_url)
            response.raise_for_status()

            with open(glb_path, "wb") as f:
                f.write(response.content)

            logger.info(f"  ✓ 3D model saved: {glb_path}")
            return str(glb_path)

        except ImportError:
            logger.error("Replicate library not installed. Install with: pip install replicate")
            return None
        except Exception as e:
            logger.error(f"Error converting to 3D: {e}")
            return None

    def image_to_3d_huggingface(
        self,
        image_path: str,
        furniture_name: str,
        hf_token: Optional[str] = None
    ) -> Optional[str]:
        """
        Convert 2D image to 3D using HunyuanGD-2 via Hugging Face Inference API

        Alternative to Replicate if you prefer Hugging Face

        Args:
            image_path: Path to processed furniture image
            furniture_name: Name for the furniture item
            hf_token: Hugging Face API token

        Returns:
            Path to downloaded GLB file
        """
        hf_token = hf_token or os.getenv("HUGGINGFACE_TOKEN")

        if not hf_token:
            logger.error("Hugging Face token not configured")
            return None

        logger.info(f"Converting to 3D via Hugging Face: {furniture_name}")

        try:
            # Hugging Face Inference API endpoint
            API_URL = "https://api-inference.huggingface.co/models/ndreca/hunyuan3d-2"
            headers = {"Authorization": f"Bearer {hf_token}"}

            with open(image_path, "rb") as f:
                data = f.read()

            logger.info("  Calling Hugging Face API...")
            response = requests.post(API_URL, headers=headers, data=data)
            response.raise_for_status()

            # Save GLB response
            glb_path = self.glb_models_dir / f"{furniture_name}.glb"

            with open(glb_path, "wb") as f:
                f.write(response.content)

            logger.info(f"  ✓ 3D model saved: {glb_path}")
            return str(glb_path)

        except Exception as e:
            logger.error(f"Error converting to 3D via Hugging Face: {e}")
            return None

    def process_furniture_batch(
        self,
        image_paths: List[str],
        use_comfyui: bool = True,
        api_provider: str = "replicate"
    ) -> List[Dict[str, str]]:
        """
        Process multiple furniture images through the full pipeline

        Args:
            image_paths: List of paths to furniture images
            use_comfyui: Whether to process through ComfyUI first
            api_provider: "replicate" or "huggingface"

        Returns:
            List of results with image and GLB paths
        """
        results = []

        logger.info("="*60)
        logger.info(f"Processing {len(image_paths)} furniture images")
        logger.info("="*60)

        for i, image_path in enumerate(image_paths, 1):
            logger.info(f"\n[{i}/{len(image_paths)}] Processing: {image_path}")

            furniture_name = Path(image_path).stem

            # Step 1: ComfyUI processing (optional)
            if use_comfyui:
                processed_image = self.process_image_comfyui(image_path)
                if not processed_image:
                    logger.error(f"  Failed to process image in ComfyUI")
                    continue
            else:
                processed_image = image_path

            # Step 2: 2D → 3D conversion
            if api_provider == "replicate":
                glb_path = self.image_to_3d_replicate(processed_image, furniture_name)
            elif api_provider == "huggingface":
                glb_path = self.image_to_3d_huggingface(processed_image, furniture_name)
            else:
                logger.error(f"  Unknown API provider: {api_provider}")
                continue

            if glb_path:
                results.append({
                    "name": furniture_name,
                    "original_image": image_path,
                    "processed_image": processed_image,
                    "glb_path": glb_path
                })
                logger.info(f"  ✓ Success: {furniture_name}")
            else:
                logger.error(f"  ✗ Failed: {furniture_name}")

        logger.info("\n" + "="*60)
        logger.info(f"Batch processing complete: {len(results)}/{len(image_paths)} succeeded")
        logger.info("="*60)

        # Save results manifest
        manifest_path = self.output_dir / "processing_manifest.json"
        with open(manifest_path, "w") as f:
            json.dump(results, f, indent=2)
        logger.info(f"\nManifest saved: {manifest_path}")

        return results

    def generate_maxscript_import(
        self,
        results: List[Dict[str, str]],
        output_script: str = "auto_import.ms"
    ) -> str:
        """
        Generate MAXScript to automatically import and place all GLB files

        Args:
            results: List of processing results with GLB paths
            output_script: Output MAXScript filename

        Returns:
            Path to generated script
        """
        script_path = self.output_dir / output_script

        glb_paths = [r["glb_path"] for r in results]

        script_content = f'''-- Auto-generated import script
-- Generated: {time.strftime("%Y-%m-%d %H:%M:%S")}

-- Load the grid placement system
filein "{os.path.abspath("maxscripts/03_GridPlacementSystem.ms")}"

-- Setup grid
setupGridSystem gridSize:100 rows:20 cols:20

-- Import GLB files
glbFiles = #(
{chr(10).join(f'    "{os.path.abspath(path).replace(chr(92), chr(92)*2)}"' for path in glb_paths)}
)

furnitureObjects = #()

for glbFile in glbFiles do
(
    print ("Importing: " + glbFile)
    furnitureObj = importGLBWithBoundingBox glbFile
    if furnitureObj != undefined then
    (
        append furnitureObjects furnitureObj
    )
)

print ("Imported " + furnitureObjects.count as string + " furniture items")

-- Auto-place all furniture on grid
autoPlaceMultipleFurniture furnitureObjects

-- Show statistics
getGridStatistics()

-- Visualize occupancy
visualizeGridOccupancy()

print "Import and placement complete!"
'''

        with open(script_path, "w") as f:
            f.write(script_content)

        logger.info(f"\n✓ MAXScript generated: {script_path}")
        logger.info(f"  To use: Run this script in 3ds Max")

        return str(script_path)


def main():
    """Example usage"""

    # Initialize pipeline
    pipeline = FurniturePipeline(
        output_dir="./output",
        comfyui_url="http://127.0.0.1:8188"
    )

    # Example: Process a batch of furniture images
    image_paths = [
        "path/to/chair1.png",
        "path/to/table1.png",
        "path/to/sofa1.png",
    ]

    # Process images
    results = pipeline.process_furniture_batch(
        image_paths,
        use_comfyui=False,  # Set to True if ComfyUI is set up
        api_provider="replicate"  # or "huggingface"
    )

    # Generate MAXScript for import
    if results:
        script_path = pipeline.generate_maxscript_import(results)
        print(f"\n✓ Ready for 3ds Max import!")
        print(f"  Run this script in 3ds Max: {script_path}")


if __name__ == "__main__":
    main()
