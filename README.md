# Predictive Model Builder with Cross-Validation

A quick and efficient R tool for building, comparing, and evaluating predictive models using the tidymodels framework. Automatically handles both classification and regression with built-in cross-validation, hyperparameter tuning, and comprehensive evaluation.

## Features

- **Auto-Detection**: Automatically detects classification vs regression problems
- **Multiple Models**: Trains baseline (logistic/linear regression), decision tree, and random forest
- **Cross-Validation**: Built-in k-fold CV with stratification for classification
- **Hyperparameter Tuning**: Basic grid search for tree-based models
- **Comprehensive Metrics**:
  - Classification: Accuracy, ROC-AUC, Precision, Recall, F1
  - Regression: RMSE, MAE, R²
- **Rich Visualizations**: ROC curves, confusion matrices, feature importance, CV stability plots
- **Synthetic Data Generation**: Built-in functions for testing with linearly separable or non-linear data
- **Model Persistence**: Automatically saves trained models as .rds files
- **Detailed Reporting**: Text reports, CSV exports, and visual comparisons

## Installation

### Prerequisites

- R version 4.0.0 or higher
- RStudio (recommended)

### Install Required Packages

Run the installation script:

```r
source("install_packages.R")
```

This installs:
- `tidymodels` - Modern modeling framework
- `tidyverse` - Data manipulation and visualization
- `ranger` - Fast random forest
- `rpart` - Decision trees
- `yardstick` - Model metrics
- `patchwork` - Plot composition

## Quick Start

### Basic Usage

```r
# Load the tool
source("predictive_model_builder.R")

# Generate synthetic data
data <- generate_classification_data(n_samples = 500)

# Build and compare models
results <- build_predictive_models(data)
```

This will:
1. Automatically detect it's a classification problem
2. Split data into train/test (80/20)
3. Create 5-fold stratified CV
4. Train logistic regression, decision tree, and random forest
5. Tune hyperparameters for tree models
6. Evaluate all models on test set
7. Generate visualizations and reports
8. Save best model

### With Your Own Data

```r
# Load your data
my_data <- read.csv("my_dataset.csv")

# Build models
results <- build_predictive_models(
  data = my_data,
  target_col = "outcome",  # Name of your target column
  test_split = 0.2,
  n_folds = 5,
  models_to_train = c("baseline", "tree", "random_forest"),
  output_dir = "my_results",
  save_models = TRUE,
  seed = 42
)

# View results
print(results$comparison$comparison)
print(paste("Best model:", results$best_model_name))
```

## Main Functions

### `build_predictive_models()`

The main function that orchestrates everything.

**Parameters:**
- `data` - Data frame with features and target
- `target_col` - Name of target column (default: "target")
- `test_split` - Proportion for test set (default: 0.2)
- `n_folds` - Number of CV folds (default: 5)
- `models_to_train` - Vector of models: "baseline", "tree", "random_forest"
- `output_dir` - Output directory (default: ".")
- `save_models` - Save trained models (default: TRUE)
- `seed` - Random seed (default: 42)

**Returns:**
- `problem_type` - "classification" or "regression"
- `model_results` - Detailed results for each model
- `comparison` - Performance comparison table
- `cv_metrics` - Cross-validation metrics
- `best_model` - Best fitted model
- `best_model_name` - Name of best model
- `elapsed_time` - Processing time

### Synthetic Data Generation

#### `generate_classification_data()`

Generate synthetic classification datasets.

**Parameters:**
- `n_samples` - Number of observations (default: 500)
- `n_features` - Number of features (default: 10)
- `n_informative` - Number of informative features (default: 5)
- `n_classes` - Number of classes (default: 2)
- `class_separation` - Class separation (default: 1.0)
- `noise_level` - Noise amount (default: 0.1)
- `nonlinear` - Use non-linear patterns (default: FALSE)
- `seed` - Random seed (default: 42)

#### `generate_regression_data()`

Generate synthetic regression datasets.

**Parameters:**
- `n_samples` - Number of observations (default: 500)
- `n_features` - Number of features (default: 10)
- `n_informative` - Number of informative features (default: 5)
- `noise_level` - Noise amount (default: 0.1)
- `nonlinear` - Use non-linear relationship (default: FALSE)
- `seed` - Random seed (default: 42)

### `quick_predict()`

Make predictions with a trained model.

```r
predictions <- quick_predict(
  fitted_model = results$best_model,
  new_data = new_data_without_target,
  problem_type = "classification"  # or "regression"
)
```

## Models and Hyperparameters

### Classification Models

1. **Logistic Regression** (baseline)
   - No hyperparameter tuning
   - Fast, interpretable

2. **Decision Tree**
   - Tuned parameters:
     - `cost_complexity`: c(0.001, 0.01, 0.1)
     - `tree_depth`: c(5, 10, 15)
     - `min_n`: c(5, 10, 20)
   - 27 combinations tested

3. **Random Forest**
   - Tuned parameters:
     - `mtry`: auto-range based on features
     - `min_n`: c(5, 10, 15)
     - `trees`: 500 (fixed)
   - 9 combinations tested
   - Feature importance available

### Regression Models

1. **Linear Regression** (baseline)
2. **Decision Tree** (same tuning as classification)
3. **Random Forest** (same tuning as classification)

## Output Files

The tool creates a structured output directory:

```
output_dir/
├── models/
│   ├── baseline.rds
│   ├── tree.rds
│   └── random_forest.rds
├── plots/
│   ├── roc_curves.png (classification)
│   ├── confusion_matrix_*.png
│   ├── regression_diagnostics_*.png (regression)
│   ├── feature_importance_*.png
│   ├── model_comparison.png
│   └── cv_stability.png
└── results/
    ├── metrics_comparison.csv
    ├── cv_results.csv
    └── model_report.txt
```

### Visualizations

**Classification:**
- ROC curves comparing all models
- Confusion matrix heatmaps
- Feature importance (for tree models)
- Model comparison bar chart
- CV stability plot with error bars

**Regression:**
- Predicted vs Actual scatter plots
- Residual plots
- Feature importance (for tree models)
- Model comparison bar chart
- CV stability plot with error bars

## Examples

See the `examples/` directory for complete examples:

### Example 1: Classification

```r
source("examples/example_classification.R")
```

Demonstrates:
- Linear vs non-linear classification
- Binary and multi-class problems
- Making predictions with saved models

### Example 2: Regression

```r
source("examples/example_regression.R")
```

Demonstrates:
- Linear vs non-linear regression
- Comparing model performance
- Loading and using saved models

### Example 3: Synthetic Data

```r
source("examples/synthetic_data_examples.R")
```

Demonstrates:
- Different data generation scenarios
- Easy vs hard classification
- Data visualization techniques

## Workflow Example

```r
# 1. Load tool
source("predictive_model_builder.R")

# 2. Generate or load data
data <- generate_classification_data(
  n_samples = 500,
  n_classes = 2,
  class_separation = 1.5,
  nonlinear = FALSE
)

# 3. Build models
results <- build_predictive_models(
  data = data,
  output_dir = "my_project"
)

# 4. Examine results
print(results$comparison$comparison)
# Model comparison shows accuracy and ROC-AUC

# 5. View best model
print(results$best_model_name)
# e.g., "random_forest"

# 6. Make predictions on new data
new_predictions <- quick_predict(
  results$best_model,
  new_data,
  "classification"
)

# 7. Check plots
# Open: my_project/plots/roc_curves.png
# Open: my_project/plots/model_comparison.png
```

## Advanced Usage

### Custom Model Training

```r
# Train only specific models
results <- build_predictive_models(
  data = data,
  models_to_train = c("baseline", "random_forest"),  # Skip decision tree
  n_folds = 10,  # More folds for better CV estimates
  test_split = 0.3  # Larger test set
)
```

### Loading Saved Models

```r
# Load a previously saved model
saved_model <- readRDS("output/models/random_forest.rds")

# Use it for predictions
predictions <- quick_predict(saved_model, new_data, "classification")
```

### Cross-Validation Analysis

```r
# Examine CV stability
cv_metrics <- results$cv_metrics

cv_summary <- cv_metrics %>%
  filter(.metric == "accuracy") %>%
  group_by(model) %>%
  summarize(
    mean_accuracy = mean(mean),
    std_error = mean(std_err)
  )

print(cv_summary)
```

## Performance Tips

1. **Start with default settings** for quick exploration
2. **Use 5-fold CV** (default) for balance between speed and reliability
3. **Increase n_folds to 10** for more robust estimates (slower)
4. **Use fewer models** if time is critical (e.g., just baseline and random_forest)
5. **Test with synthetic data** first to understand the tool

## Troubleshooting

### Common Issues

**Error: Package not found**
```r
source("install_packages.R")  # Run installation script
```

**Memory issues with large datasets**
- Reduce n_folds (try 3 instead of 5)
- Use smaller test_split
- Sample your data before modeling

**Slow training**
- Decision tree and random forest tuning can be slow
- Reduce the tuning grid size in the code
- Train only baseline model first: `models_to_train = "baseline"`

### Tips

- **Check your target variable**: Factor for classification, numeric for regression
- **Missing values**: The recipe handles them, but check for excessive missingness
- **Class imbalance**: Consider resampling techniques for severe imbalance
- **Feature scaling**: Automatic via preprocessing recipe

## Project Structure

```
predictive_model_builder/
├── predictive_model_builder.R    # Main script (all functions)
├── install_packages.R             # Package installation
├── README.md                      # This file
├── examples/
│   ├── example_classification.R   # Classification examples
│   ├── example_regression.R       # Regression examples
│   └── synthetic_data_examples.R  # Data generation examples
├── models/                        # Saved models (created)
├── plots/                         # Visualizations (created)
└── results/                       # Metrics and reports (created)
```

## Requirements

- **R Version**: 4.0.0 or higher
- **Operating System**: Windows, macOS, or Linux
- **RAM**: Minimum 4GB (8GB+ recommended)
- **Packages**: See install_packages.R

## Comparison with Other Tools

- **vs. caret**: More modern API, better integration
- **vs. mlr3**: Simpler, more beginner-friendly
- **vs. scikit-learn (Python)**: Similar workflow, R-native
- **Advantages**: Automatic CV, quick setup, comprehensive outputs

## License

This tool is provided as-is for educational and professional use.

## Changelog

### Version 1.0.0
- Initial release
- Auto problem type detection
- 3 model types with tuning
- 5-fold cross-validation
- Synthetic data generation
- Comprehensive visualizations
- Model persistence
- CSV and text reporting

## Contributing

Contributions, bug reports, and feature requests are welcome!

## Contact

For questions or feedback, refer to the project documentation.

---

**Quick Model Builder v1.0.0** - Built with tidymodels
