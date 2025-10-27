# =====================================================
# Example: Regression with Predictive Model Builder
# =====================================================

# Load the model builder
source("../predictive_model_builder.R")

cat("\n=== REGRESSION EXAMPLE ===\n\n")

# =====================================================
# Example 1: Linear Regression
# =====================================================

cat("Example 1: Linear Relationship\n")
cat("-------------------------------\n")

# Generate synthetic regression data
data_linear <- generate_regression_data(
  n_samples = 500,
  n_features = 10,
  n_informative = 5,
  noise_level = 0.1,
  nonlinear = FALSE,
  seed = 42
)

# Build and compare models
results_linear <- build_predictive_models(
  data = data_linear,
  target_col = "target",
  test_split = 0.2,
  n_folds = 5,
  models_to_train = c("baseline", "tree", "random_forest"),
  output_dir = "../results_regression_linear",
  save_models = TRUE,
  seed = 42
)

cat("\n--- Results Summary ---\n")
print(results_linear$comparison$comparison)
cat("\nBest Model:", results_linear$best_model_name, "\n")

# =====================================================
# Example 2: Non-linear Regression
# =====================================================

cat("\n\nExample 2: Non-linear Relationship\n")
cat("-----------------------------------\n")

# Generate non-linear regression data
data_nonlinear <- generate_regression_data(
  n_samples = 500,
  n_features = 10,
  n_informative = 5,
  noise_level = 0.15,
  nonlinear = TRUE,  # Non-linear patterns
  seed = 123
)

# Build and compare models
results_nonlinear <- build_predictive_models(
  data = data_nonlinear,
  target_col = "target",
  test_split = 0.2,
  n_folds = 5,
  models_to_train = c("baseline", "tree", "random_forest"),
  output_dir = "../results_regression_nonlinear",
  save_models = TRUE,
  seed = 123
)

cat("\n--- Results Summary ---\n")
print(results_nonlinear$comparison$comparison)
cat("\nBest Model:", results_nonlinear$best_model_name, "\n")

# =====================================================
# Example 3: Comparing Linear vs Non-linear Data
# =====================================================

cat("\n\nExample 3: Comparison Insights\n")
cat("-------------------------------\n")

cat("\nLinear Data Performance:\n")
cat("Linear Regression RMSE:",
    results_linear$comparison$comparison %>%
      filter(model == "baseline") %>%
      pull(rmse), "\n")
cat("Random Forest RMSE:",
    results_linear$comparison$comparison %>%
      filter(model == "random_forest") %>%
      pull(rmse), "\n")

cat("\nNon-linear Data Performance:\n")
cat("Linear Regression RMSE:",
    results_nonlinear$comparison$comparison %>%
      filter(model == "baseline") %>%
      pull(rmse), "\n")
cat("Random Forest RMSE:",
    results_nonlinear$comparison$comparison %>%
      filter(model == "random_forest") %>%
      pull(rmse), "\n")

cat("\nInsight: For non-linear data, tree-based models should significantly\n")
cat("outperform linear regression, while for linear data, the difference\n")
cat("should be smaller.\n")

# =====================================================
# Example 4: Using Saved Model for Predictions
# =====================================================

cat("\n\nExample 4: Making Predictions with Saved Model\n")
cat("-----------------------------------\n")

# Generate new test data (same distribution)
new_data <- generate_regression_data(
  n_samples = 100,
  n_features = 10,
  n_informative = 5,
  noise_level = 0.1,
  nonlinear = FALSE,
  seed = 999
)

# Remove target column for prediction
new_data_features <- new_data %>% select(-target)
true_values <- new_data$target

# Make predictions using best model
predictions <- quick_predict(
  fitted_model = results_linear$best_model,
  new_data = new_data_features,
  problem_type = "regression"
)

cat("\nFirst 10 predictions vs actual:\n")
comparison_df <- data.frame(
  Predicted = round(predictions$.pred[1:10], 2),
  Actual = round(true_values[1:10], 2),
  Error = round(predictions$.pred[1:10] - true_values[1:10], 2)
)
print(comparison_df)

# Calculate RMSE on new data
rmse <- sqrt(mean((predictions$.pred - true_values)^2))
cat("\nRMSE on new data:", round(rmse, 3), "\n")

# =====================================================
# Example 5: Examining Cross-Validation Stability
# =====================================================

cat("\n\nExample 5: Cross-Validation Stability Analysis\n")
cat("-----------------------------------------------\n")

# Extract CV metrics for analysis
cv_metrics <- results_linear$cv_metrics

# Summary by model
cv_summary <- cv_metrics %>%
  group_by(model, .metric) %>%
  summarize(
    mean = mean(mean),
    std_err = mean(std_err),
    cv_stability = std_err / mean,  # Lower is more stable
    .groups = "drop"
  ) %>%
  filter(.metric == "rmse")

cat("\nCV Stability (lower = more stable):\n")
print(cv_summary %>% select(model, mean, std_err, cv_stability))

# =====================================================
# Example 6: Load Saved Model
# =====================================================

cat("\n\nExample 6: Loading a Saved Model\n")
cat("----------------------------------\n")

# Load the best model from disk
model_path <- paste0("../results_regression_linear/models/",
                     make.names(results_linear$best_model_name), ".rds")

if (file.exists(model_path)) {
  loaded_model <- readRDS(model_path)
  cat("Model loaded successfully from:", model_path, "\n")

  # Make predictions with loaded model
  test_predictions <- quick_predict(loaded_model, new_data_features, "regression")
  cat("Predictions made with loaded model (first 5):\n")
  print(head(test_predictions, 5))
} else {
  cat("Model file not found. Ensure models were saved.\n")
}

# =====================================================
# Viewing Results
# =====================================================

cat("\n\n=== How to View Results ===\n")
cat("1. View plots in the plots/ directory:\n")
cat("   - regression_diagnostics_*.png (Predicted vs Actual, Residuals)\n")
cat("   - feature_importance_*.png\n")
cat("   - model_comparison.png\n")
cat("   - cv_stability.png\n")
cat("2. Check results/ directory for CSV files:\n")
cat("   - metrics_comparison.csv (test set performance)\n")
cat("   - cv_results.csv (cross-validation results)\n")
cat("   - model_report.txt (text summary)\n")
cat("3. Saved models are in models/ directory (.rds files)\n")

cat("\n=== Regression Examples Complete ===\n")
