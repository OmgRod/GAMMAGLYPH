# we love scratch!

import argparse
import os
from pathlib import Path
from PIL import Image

def downscale_images(target_dir: Path, dry_run: bool = False) -> None:
    if not target_dir.exists() or not target_dir.is_dir():
        print(f"Error: '{target_dir}' is not a valid directory.")
        return

    png_files = list(target_dir.rglob("*.png"))
    if not png_files:
        print(f"No .png files found in '{target_dir}'.")
        return

    count = 0
    for img_path in png_files:
        with Image.open(img_path) as img:
            w, h = img.size
            new_w = max(1, w // 2)
            new_h = max(1, h // 2)

            if dry_run:
                print(f"[DRY RUN] {img_path}: {w}x{h} -> {new_w}x{new_h}")
            else:
                resized = img.resize((new_w, new_h), resample=Image.Resampling.NEAREST)
                resized.save(img_path)
                print(f"Resized {img_path}: {w}x{h} -> {new_w}x{new_h}")
            count += 1

    action = "Would resize" if dry_run else "Resized"
    print(f"\nDone! {action} {count} image(s).")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Recursively downscale Scratch-exported 2x pixel art PNGs to 1x."
    )
    parser.add_argument(
        "path",
        type=str,
        help="Path to the folder containing images (e.g. assets/costumes/fight-select)"
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Preview what will be resized without modifying any files"
    )

    args = parser.parse_args()
    downscale_images(Path(args.path), dry_run=args.dry_run)