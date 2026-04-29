
# -------- IMport libraries and set WD ------ 
import os
import subprocess
import sys
from pathlib import Path

# Set working directory to the directory of this run_all script
os.chdir(Path(__file__).parent.absolute())

# -------- Define paths --------
# Output directory. Make sure it's in the DB data folder if it produces any data output
output_dir = "output"

# Path to scripts
scripts_dir = Path("scripts")

# Ensure output directory exists
os.makedirs(output_dir, exist_ok=True)

# List and sort all Python scripts in sequential order
scripts = sorted(scripts_dir.glob("[0-9][0-9]_*.py"))


# --------- Execute each script sequentially ---------
for script in scripts:
    print(f"Running script: {script.name}")

    # Prepare command and arguments
    cmd = [sys.executable, str(script), "--output", output_dir]

    # Run script and wait for completion
    result = subprocess.run(cmd, capture_output=True, text=True)

    # Output handling
    if result.returncode != 0:
        print(f"Error running {script.name}: {result.stderr}")
        break
    else:
        print(f"Successfully ran {script.name}:\n{result.stdout}\n")

print("All scripts completed.")