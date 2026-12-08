#!/usr/bin/env python3
"""Compress a Minecraft Bedrock world folder into a .mcworld file.

A .mcworld is just a ZIP archive whose root contains the world's files
(level.dat, levelname.txt, db/, etc.), NOT a single wrapping folder.

Usage:
    python export.py <world_folder>


"""

import sys
import os
import zipfile
from pathlib import Path
import time


def make_mcworld(world_dir, output):

    if not world_dir.is_dir():
        raise NotADirectoryError(f"Not a folder: {world_dir}")
    
    # Sanity check: a Bedrock world has level.dat at its root
    if not (world_dir / "level.dat").exists():
        print(
            "Warning: level.dat not found in the folder root. "
            "Make sure you selected the world folder itself, not its parent.",
            file=sys.stderr,
        )
    
    if output.suffix.lower() != ".mcworld":
        output = output.with_suffix(".mcworld")
    
    count = 0
    with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for path in sorted(world_dir.rglob("*")):
            if path == output:  # don't include the archive itself
                continue
            # Paths are stored relative to the world folder so the
            # contents sit at the archive root, as Minecraft expects.
            arcname = path.relative_to(world_dir).as_posix()
            if path.is_dir():
                zf.write(path, arcname + "/")
            else:
                zf.write(path, arcname)
                count += 1

    size_mb = output.stat().st_size / (1024 * 1024)
    print(f"Created {output} ({count} files, {size_mb:.2f} MB)")
    return output


if __name__ == "__main__":

    server_name = os.environ.get("NAME", "")

    server_world_dir = Path(f"endstone/data/{server_name}/worlds/{server_name}-world").resolve()
    output_dir = Path(f"exports/{server_name}").resolve()
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / f"{server_name}-world {time.strftime('%Y-%m-%d %H.%M.%S')}.mcworld"
    
    make_mcworld(server_world_dir, output_path)