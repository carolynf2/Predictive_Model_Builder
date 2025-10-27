# =====================================================
# Example: Classification with Predictive Model Builder
# =====================================================

# Load the model builder
source("../predictive_model_builder.R")

cat("\n=== CLASSIFICATION EXAMPLE ===\n\n")

# =====================================================
# Example 1: Linear Classification
# =====================================================

cat("Example 1: Linearly Separable Data\n")
cat("-----------------------------------\n")

# Generate synthetic classification data
data_linear <- generate_classification_data(
  n_samples = 500,
  n_features = 10,
  n_informative = 5,
  n_classes = 2,
  class_separation = 1.5,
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
  output_dir = "../results_classification_linear",
  save_models = TRUE,
  seed = 42
)

cat("\n--- Results Summary ---\n")
print(results_linear$comparison$comparison)
cat("\nBest Model:", results_linear$best_model_name, "\n")

# =====================================================
# Example 2: Non-linear Classification
# =====================================================

cat("\n\nExample 2: Non-linear Decision Boundary\n")
cat("-----------------------------------\n")

# Generate non-linear classification data
data_nonlinear <- generate_classification_data(
  n_samples = 500,
  n_features = 10,
  n_informative = 5,
  n_classes = 2,
  class_separation = 1.0,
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
  output_dir = "../results_classification_nonlinear",
  save_models = TRUE,
  seed = 123
)

cat("\n--- Results Summary ---\n")
print(results_nonlinear$comparison$comparison)
cat("\nBest Model:", results_nonlinear$best_model_name, "\n")

# =====================================================
# Example 3: Multi-class Classification
# =====================================================

cat("\n\nExample 3: Multi-class Classification\n")
cat("-----------------------------------\n")

# Generate multi-class data
data_multiclass <- generate_classification_data(
  n_samples = 600,
  n_features = 12,
  n_informative = 6,
  n_classes = 3,  # 3 classes
  class_separation = 1.2,
  noise_level = 0.1,
  nonlinear = FALSE,
  seed = 456
)

# Build and compare models
results_multiclass <- build_predictive_models(
  data = data_multiclass,
  target_col = "target",
  test_split = 0.2,
  n_folds = 5,
  models_to_train = c("baseline", "tree", "random_forest"),
  output_dir = "../results_classification_multiclass",
  save_models = TRUE,
  seed = 456
)

cat("\n--- Results Summary ---\n")
print(results_multiclass$comparison$comparison)
cat("\nBest Model:", results_multiclass$best_model_name, "\n")

# =====================================================
# Example 4: Using Saved Model for Predictions
# =====================================================

cat("\n\nExample 4: Making Predictions with Saved Model\n")
cat("-----------------------------------\n")

# Generate new test data (same distribution)
new_data <- generate_classification_data(
  n_samples = 100,
  n_features = 10,
  n_informative = 5,
  n_classes = 2,
  class_separation = 1.5,
  noise_level = 0.1,
  nonlinear = FALSE,
  seed = 999
)

# Remove target column for prediction
new_data_features <- new_data %>% select(-target)

# Make predictions using best model
predictions <- quick_predict(
  fitted_model = results_linear$best_model,
  new_data = new_data_features,
  problem_type = "classification"
)

cat("\nFirst 10 predictions:\n")
print(head(predictions, 10))

# Calculate accuracy on new data
accuracy <- sum(predictions$.pred_class == new_data$target) / nrow(new_data)
cat("\nAccuracy on new data:", round(accuracy, 3), "\n")

# =====================================================
# Viewing Results
# =====================================================

cat("\n\n=== How to View Results ===\n")
cat("1. Open HTML reports (if using R Markdown)\n")
cat("2. View plots in the plots/ directory:\n")
cat("   - roc_curves.png\n")
cat("   - confusion_matrix_*.png\n")
cat("   - feature_importance_*.png\n")
cat("   - model_comparison.png\n")
cat("   - cv_stability.png\n")
cat("3. Check results/ directory for CSV files and text report\n")
cat("4. Saved models are in models/ directory (.rds files)\n")

cat("\n=== Classification Examples Complete ===\n")
