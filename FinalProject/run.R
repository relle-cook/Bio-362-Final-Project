# ------------------------------------------------------------------------------
# run.R
# Hormone Use and Cancer Risk: A Computational Analysis of NHANES 1999-2016
# BIO 362 Final Project — Relle Cook and Samantha John
#
#   Reproduces the full analysis pipeline. Downloads data, cleans and joins
#   treatment and cancer diagnosis data, runs all assocation analyses and 
#   survey-weighted regression, and generates plots.
#
# Usage:
#   From the repository root or the FinalProject/ folder, run:
#       Rscript run.R
#
# Requirements:
#   - R (with internet access, to download data from NHANES)
#   - Jupyter with nbconvert
#   - R packages: nhanesA, tidyverse, survey, IRkernel (installed automatically if missing)
#
# Outputs:
#   - Cleaned and joined data: cancer_data/, cancer_age_data/,
#     hormone_vs_cancer_data/, joined_age_data/, joined_age_data_with_weights/
#   - Figures: plots/ (birth control) and hormone_plots/ (hormone therapy)
# ------------------------------------------------------------------------------

# set working directory

if (!file.exists("join_data.ipynb")){
    if (file.exists("FinalProject/join_data.ipynb")) {
        setwd("FinalProject")
    } else {
    stop("Please set working directory to the repository root or FinalProject before running this script.")
    }
}

# check packages, install missing ones

packages = c("nhanesA",
            "tidyverse",
            "survey",
            "IRkernel")
missing_packages = setdiff(packages, rownames(installed.packages()))
 
if (length(missing_packages) > 0) {
    install.packages(missing_packages, repos = "https://cloud.r-project.org")
}

missing_packages = setdiff(packages, rownames(installed.packages()))

if (length(missing_packages) > 0) {
    stop(paste0("Required package install failed. Still missing: ", paste(missing_packages, collapse = ", ")))
}

# check jupyter is available

jupyter_nbconvert_available = system2("jupyter", c("nbconvert", "--version"), stdout = FALSE, stderr = FALSE)
if (jupyter_nbconvert_available != 0){
    stop("Jupyter and/or nbconvert is not available. Please install before continuing.")
}
IRkernel::installspec()

# list the notebooks in order

notebook_order = c("birth_control_and_hormone_data_collection",
                    "cancer_data",
                    "cancer_age_data",
                    "join_data",
                    "association_analysis",
                    "weighted_association_analysis",
                    "join_age_data",
                    "add_weights_to_age_data",
                    "explanatory_analysis_birth_control",
                    "explanatory_analysis_hormone")

# define function to run one notebook

run_notebook = function(notebook_name) {
    print(paste0("Running: ", notebook_name))
    status = system2("jupyter", c("nbconvert", 
                        "--to", 
                        "notebook",
                        "--execute", 
                        "--inplace", 
                        "--ExecutePreprocessor.timeout=-1",
                        paste0(notebook_name, ".ipynb"))
    )
    if (status != 0){
        stop(paste0(notebook_name, " failed to execute."))
    }
    print(paste0("Finished Running: ", notebook_name))
}

# loop over the list of notebooks, run each notebook

Sys.setenv(PYTHONWARNINGS = "ignore:Proactor event loop:RuntimeWarning")
for (notebook in notebook_order){
    run_notebook(notebook)
}

# check that expected outputs exist, print done message

expected_output_files = c("cancer_data/",
                    "cancer_age_data/",
                    "joined_age_data_with_weights/",
                    "hormone_vs_cancer_data/join_bc_data/",
                    "hormone_vs_cancer_data/join_ht_data/",
                    "hormone_vs_cancer_data/join_e_data/",
                    "plots/forest_plot_bc.png",
                    "hormone_plots/forest_plot_ht.png")

for (expected_file in expected_output_files) {
    if (!file.exists(expected_file)){
        stop(paste0(expected_file, " is missing from output."))
    }
}

print("Done")
print(sessionInfo())