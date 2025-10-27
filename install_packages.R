# =====================================================
# Package Installation Script
# Predictive Model Builder
# =====================================================
# This script installs all required R packages for the predictive model builder

# Auto-fix working directory if needed
current_dir <- getwd()
if (!file.exists("predictive_model_builder.R")) {
  cat("Note: Script not in project directory. Attempting to find it...\n")

  possible_paths <- c(
    "predictive_model_builder",
    "C:/Users/MSI_Z97/predictive_model_builder",
    file.path(current_dir, "predictive_model_builder")
  )

  found <- FALSE
  for (path in possible_paths) {
    if (dir.exists(path) && file.exists(file.path(path, "predictive_model_builder.R"))) {
      setwd(path)
      cat("✓ Working directory set to:", getwd(), "\n\n")
      found <- TRUE
      break
    }
  }

  if (!found) {
    cat("\n⚠ ERROR: Could not find predictive_model_builder directory!\n")
    cat("Please set your working directory manually:\n")
    cat("  setwd('C:/Users/MSI_Z97/predictive_model_builder')\n")
    cat("Then run this script again.\n\n")
    stop("Working directory must be set to the predictive_model_builder folder")
  }
}

cat("=== Installing Required Packages for Predictive Model Builder ===\n\n")

# List of required packages
required_packages <- c(
  # Tidymodels ecosystem
  "tidymodels",    # Meta-package for modeling
  "tidyverse",     # Data manipulation and visualization
  "yardstick",     # Model metrics

  # Model engines
  "ranger",        # Random Forest implementation
  "rpart",         # Decision Tree implementation

  # Visualization
  "patchwork",     # Combining plots
  "ggplot2",       # Core plotting (included in tidyverse, but explicit)

  # Data manipulation
  "dplyr",         # Data manipulation (included in tidyverse, but explicit)
  "tidyr",         # Data tidying (included in tidyverse, but explicit)

  # Model workflow
  "recipes",       # Feature engineering (included in tidymodels, but explicit)
  "parsnip",       # Model specification (included in tidymodels, but explicit)
  "rsample",       # Resampling (included in tidymodels, but explicit)
  "tune",          # Hyperparameter tuning (included in tidymodels, but explicit)
  "workflows"      # Model workflows (included in tidymodels, but explicit)
)

# Function to install packages if not already installed
install_if_missing <- function(package_name) {
  if (!requireNamespace(package_name, quietly = TRUE)) {
    cat(paste("Installing package:", package_name, "...\n"))
    install.packages(package_name, dependencies = TRUE, repos = "https://cran.r-project.org")
    cat(paste("✓", package_name, "installed successfully\n\n"))
  } else {
    cat(paste("✓", package_name, "is already installed\n"))
  }
}

# Install all required packages
for (pkg in required_packages) {
  tryCatch({
    install_if_missing(pkg)
  }, error = function(e) {
    cat(paste("✗ Error installing", pkg, ":", e$message, "\n\n"))
  })
}

# Verify installations
cat("\n=== Verifying Package Installations ===\n\n")

all_installed <- TRUE
for (pkg in required_packages) {
  if (requireNamespace(pkg, quietly = TRUE)) {
    cat(paste("✓", pkg, "- OK\n"))
  } else {
    cat(paste("✗", pkg, "- NOT INSTALLED\n"))
    all_installed <- FALSE
  }
}

if (all_installed) {
  cat("\n✓ All required packages are installed successfully!\n")
  cat("You can now use the Predictive Model Builder.\n\n")
  cat("To get started, run:\n")
  cat("  source('predictive_model_builder.R')\n")
  cat("  \n")
  cat("Quick test with synthetic data:\n")
  cat("  data <- generate_classification_data(n_samples = 300)\n")
  cat("  results <- build_predictive_models(data)\n\n")
} else {
  cat("\n✗ Some packages failed to install.\n")
  cat("Please install them manually using:\n")
  cat("  install.packages(c('package1', 'package2', ...))\n\n")
}

# Display R session information
cat("\n=== R Session Information ===\n")
print(sessionInfo())

cat("\n=== Additional Notes ===\n")
cat("- tidymodels is a meta-package that includes many modeling packages\n")
cat("- ranger provides fast Random Forest implementation\n")
cat("- rpart provides decision tree implementation\n")
cat("- This tool uses 5-fold cross-validation by default\n")
cat("- Models are automatically saved as .rds files\n")
cat("\nFor documentation, see README.md\n")
cat("For examples, run scripts in the examples/ directory\n")
