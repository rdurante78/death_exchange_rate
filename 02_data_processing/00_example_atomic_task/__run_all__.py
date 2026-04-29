"""
Script: run_all_scripts.py

Purpose:
    This script sequentially executes all Python scripts located in a specified folder that adhere to a sequential naming convention 
    (e.g., 01_xxx.py, 02_xxx.py, etc.). It establishes the required working environment by setting the project directory and 
    defining the input data paths along with designated output folders. Each sub-script is expected to process data and write its results 
    (for example, saving CSV outputs) to a pre-determined output folder. This wrapper script ensures that all processing steps are 
    executed in order, facilitating an automated data pipeline.

Inputs:
    - Working directory: The root location of the project repository.
    - Input data paths: Relative paths pointing to the raw or cleaned data.
    - Script folder: The folder containing all sequentially named Python scripts.
    
Outputs:
    - Each executed script produces its own outputs, such as intermediate CSV files or processed data, which are saved to specified 
      output directories (e.g., one for interim results and one for final processed data).

Usage:
    1. Place your sequentially named scripts (e.g., 01_extract.py, 02_transform.py, etc.) into the designated "script_folder".
    2. Adjust the paths below to match your project's structure (working directory, input data, and output directories).
    3. Run this script (e.g., `python run_all_scripts.py`) to execute each processing script in order.
"""

# --------- Libraries ---------
import os
import sys
import glob
import subprocess

# --------- Set Working Directory ---------
# Set the working directory to your project repository
wd = "Path/to/PROJECTXXX_Repo"
os.chdir(wd)

# --------- Paths ---------
# Define the paths for input and output

# Input paths (relative, navigates to the data folder within the repository)
data_path1 = "../data/01_clean/01_RawData/data1.csv"
data_path2 = "../data/01_clean/01_RawData/data2.csv"

# Output directories
output_folder_intermediate = "../data/01_clean/01_Interim/"
output_folder_final = "../data/01_clean/02_ProcessedData/"

# Folder containing the sequentially-named scripts
script_folder = "./scripts"  # Adjust this path if your scripts are located elsewhere

# --------- Execute Sequential Scripts ---------
# Find all Python scripts in the folder that follow a sequential naming convention (e.g., "01_xxx.py")
script_files = sorted(glob.glob(os.path.join(script_folder, "[0-9][0-9]_*.py")))

if not script_files:
    print("No sequential scripts found in the folder:", script_folder)
    sys.exit(1)

for script in script_files:
    print(f"Running script: {script}")
    
    # Execute the script using the same Python interpreter
    result = subprocess.run([sys.executable, script], capture_output=True, text=True)
    
    # If an error occurs in the executed script, print the error and optionally halt further execution
    if result.returncode != 0:
        print(f"Error running {script}:")
        print(result.stderr)
        # Uncomment the following line to halt on error
        # break
    else:
        print(f"Output from {script}:\n{result.stdout}")
    
    # Optionally, if each script writes an output file to a temporary location,
    # you can include additional logic here to move that file to the desired output directory.
    # For example:
    #
    # temp_output = "./temp_output/output.csv"
    # if os.path.exists(temp_output):
    #     destination = os.path.join(output_folder_intermediate, os.path.basename(temp_output))
    #     os.replace(temp_output, destination)
    #     print(f"Moved output to {destination}")

print("All scripts executed successfully.")
