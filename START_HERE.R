# =========================================================
# PREDICTIVE MODEL BUILDER - START HERE
# =========================================================
#
# This script will automatically set up everything you need!
#
# EASIEST WAY TO USE THIS TOOL:
# 1. Double-click "predictive_model_builder.Rproj" to open in RStudio
# 2. Then run this script
#
# OR if you're already here:
# Just click "Source" button above, or press Ctrl+Shift+S
#
# =========================================================

cat("\n")
cat("============================================\n")
cat("  PREDICTIVE MODEL BUILDER - SETUP WIZARD\n")
cat("============================================\n\n")

# Step 1: Fix working directory if needed
cat("[Step 1/4] Checking working directory...\n")
current_dir <- getwd()
cat("Current directory:", current_dir, "\n")

# Detect if we're in the right place
if (!file.exists("predictive_model_builder.R")) {
  # Try to find and set the correct directory
  possible_paths <- c(
    "predictive_model_builder",
    "C:/Users/MSI_Z97/predictive_model_builder",
    file.path(current_dir, "predictive_model_builder")
  )

  found <- FALSE
  for (path in possible_paths) {
    if (file.exists(file.path(path, "predictive_model_builder.R"))) {
      setwd(path)
      cat("✓ Automatically set working directory to:", path, "\n")
      found <- TRUE
      break
    }
  }

  if (!found) {
    cat("\n")
    cat("⚠ WARNING: Could not find predictive_model_builder.R\n")
    cat("Please manually set your working directory:\n")
    cat("  Session > Set Working Directory > Choose Directory\n")
    cat("  Then select the 'predictive_model_builder' folder\n\n")
    stop("Working directory needs to be set manually.")
  }
} else {
  cat("✓ Already in correct directory\n")
}

cat("\n")

# Step 2: Check if packages are installed
cat("[Step 2/4] Checking if packages are installed...\n")
required_packages <- c("tidymodels", "tidyverse", "yardstick", "ranger",
                      "rpart", "patchwork")

missing_packages <- c()
for (pkg in required_packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    missing_packages <- c(missing_packages, pkg)
  }
}

if (length(missing_packages) > 0) {
  cat("✗ Missing packages:", paste(missing_packages, collapse = ", "), "\n")
  cat("\n")
  cat("[Step 3/4] Installing packages (this may take a few minutes)...\n")
  source("install_packages.R")
  cat("\n✓ Packages installed successfully!\n")
} else {
  cat("✓ All packages already installed!\n")
  cat("\n[Step 3/4] Skipping package installation\n")
}

cat("\n")

# Step 3: Load the tool
cat("[Step 4/4] Loading Predictive Model Builder...\n")
source("predictive_model_builder.R")
cat("✓ Tool loaded successfully!\n\n")

# Success message
cat("============================================\n")
cat("  SETUP COMPLETE! ✓\n")
cat("============================================\n\n")

cat("You're all set! Here's how to use the tool:\n\n")

cat("QUICK TEST - Classification:\n")
cat("-----------------------------\n")
cat("data <- generate_classification_data(n_samples = 300)\n")
cat("results <- build_predictive_models(data)\n")
cat("print(results$comparison$comparison)\n\n")

cat("QUICK TEST - Regression:\n")
cat("-------------------------\n")
cat("data <- generate_regression_data(n_samples = 300)\n")
cat("results <- build_predictive_models(data)\n")
cat("print(results$comparison$comparison)\n\n")

cat("RUN FULL EXAMPLES:\n")
cat("------------------\n")
cat("source('examples/example_classification.R')  # Classification demos\n")
cat("source('examples/example_regression.R')      # Regression demos\n")
cat("source('examples/synthetic_data_examples.R') # Data generation\n\n")

cat("USE YOUR OWN DATA:\n")
cat("------------------\n")
cat("my_data <- read.csv('your_file.csv')\n")
cat("results <- build_predictive_models(\n")
cat("  data = my_data,\n")
cat("  target_col = 'your_target_column'\n")
cat(")\n\n")

cat("NEED HELP?\n")
cat("----------\n")
cat("- Read README.md for full documentation\n")
cat("- Check examples/ folder for working examples\n")
cat("- See PROJECT_SUMMARY.txt for technical details\n\n")

cat("TIP: Next time, just double-click 'predictive_model_builder.Rproj'\n")
cat("     and everything will be ready to go!\n\n")

# Offer to run quick test
cat("Would you like to run a quick classification test? (y/n): ")
response <- readline()

if (tolower(trimws(response)) == "y") {
  cat("\nGenerating synthetic data and building models...\n\n")
  test_data <- generate_classification_data(n_samples = 300, seed = 42)
  test_results <- build_predictive_models(
    data = test_data,
    output_dir = "test_output",
    seed = 42
  )
  cat("\n\nTest complete! Check the test_output/ directory for results.\n")
  cat("Best model:", test_results$best_model_name, "\n\n")
} else {
  cat("\nOkay! You can run tests anytime. Happy modeling!\n\n")
}
