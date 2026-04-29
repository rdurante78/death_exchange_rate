"""
The first section should explain the purpose of the script, along with its inputs and outputs. 
Be as verbose as needed in this section
"""

# --------- Libraries ---------
import os 
import sys
import pandas as pd
import numpy as np

# --------- Set Working Directory ---------
wd = "Path/to/PROJECTXXX_Repo"
os.chdir(wd)

# --------- Define All Functions ---------
def function1():
    """
    Function 1 description
    """
    pass

def function2():
    """
    Function 2 description
    """
    pass 

# --------- Paths ---------
# Define the paths for input and output

# input paths (relative, navigates to data folder on DB)
data_path1  = "../data/01_clean/01_RawData/data1.csv"
data_path2  = "../data/01_clean/01_RawData/data2.csv"

# output
output_path_intermediate = "../data/01_clean/01_Interim/output.csv"
output_path             = "../data/01_clean/02_ProcessedData/output.csv"

# --------- Processing ---------



# --------- Write Output ---------
output.to_csv(output_path)
