"""Prepare a standalone web project without the desktop-only C# editor plugin."""
from pathlib import Path
import shutil
import subprocess
import sys

target = Path(sys.argv[1]).resolve()
target.mkdir(parents=True, exist_ok=False)
files = subprocess.check_output(["git", "ls-files", "-z"]).decode().split("\0")
for name in files:
    path = Path(name)
    if not name or name.startswith((".", "addons/godot_mcp/")) or path.suffix in {".sln", ".csproj"}:
        continue
    destination = target / path
    destination.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(path, destination)

project = target / "project.godot"
settings = project.read_text().replace(', "C#"', "").replace(
    '"res://addons/godot_mcp/plugin.cfg"', ""
).replace('renderer/rendering_method="mobile"', 'renderer/rendering_method="gl_compatibility"')
project.write_text(settings)
