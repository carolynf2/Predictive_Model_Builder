# Getting Started with Predictive Model Builder

## First Time Setup (Choose ONE method)

### Method 1: Easiest Way (Recommended) ⭐

1. **Double-click** `predictive_model_builder.Rproj` file
   - This opens RStudio with the correct working directory automatically
   - You'll see "predictive_model_builder" in the top-right corner of RStudio

2. **Run** `START_HERE.R`:
   ```r
   source("START_HERE.R")
   ```
   - This automatically installs packages and sets everything up
   - Follow the prompts to run a quick test!

### Method 2: Using START_HERE.R Directly

1. **Double-click** `START_HERE.R` to open it in RStudio

2. **Click** the "Source" button (top-right of the script pane)
   - Or press `Ctrl+Shift+S` (Windows/Linux) or `Cmd+Shift+S` (Mac)
   - The script will automatically fix the working directory and install packages

### Method 3: Manual Setup

1. **Open RStudio**

2. **Set Working Directory**:
   - Click: `Session` → `Set Working Directory` → `Choose Directory...`
   - Navigate to and select the `predictive_model_builder` folder
   - Click "OK"

3. **Install Packages** (this may take a few minutes):
   ```r
   source("install_packages.R")
   ```

4. **Load the Tool**:
   ```r
   source("predictive_model_builder.R")
   ```

## Quick Test (2 minutes)

After setup, try a classification example:

```r
# Load the tool
source("predictive_model_builder.R")

# Generate synthetic data
data <- generate_classification_data(n_samples = 300)

# Build and compare models
results <- build_predictive_models(data)

# View results
print(results$comparison$comparison)
print(paste("Best model:", results$best_model_name))
```

This will:
- Train 3 models (logistic regression, decision tree, random forest)
- Use 5-fold cross-validation
- Tune hyperparameters automatically
- Compare all models
- Select the best one
- Save everything to the `output/` folder

## Troubleshooting

### Error: "cannot open the connection"

**Problem**: Your working directory is not set to the `predictive_model_builder` folder.

**Solution 1** (Easiest):
- Close RStudio
- Double-click `predictive_model_builder.Rproj`
- Try again

**Solution 2**:
- In RStudio, check your current directory: `getwd()`
- If it's not `.../predictive_model_builder`, set it manually:
  ```r
  setwd("C:/Users/MSI_Z97/predictive_model_builder")
  ```

**Solution 3**:
- Use `START_HERE.R` - it automatically fixes the directory!

### Error: "Package 'X' not found"

**Solution**:
```r
source("install_packages.R")
```

Note: tidymodels installation can take 5-10 minutes on first run.

### How to check if you're in the right directory?

Run this in R console:
```r
getwd()  # Should show path ending in "predictive_model_builder"
list.files()  # Should show "predictive_model_builder.R"
```

## Quick Reference

### Classification Example

```r
source("predictive_model_builder.R")

# Generate or load data
data <- generate_classification_data(n_samples = 500)

# Build models
results <- build_predictive_models(data)

# View results
print(results$comparison$comparison)
```

### Regression Example

```r
source("predictive_model_builder.R")

# Generate or load data
data <- generate_regression_data(n_samples = 500)

# Build models
results <- build_predictive_models(data)

# View results
print(results$comparison$comparison)
```

### Use Your Own Data

```r
source("predictive_model_builder.R")

# Load your data
my_data <- read.csv("my_dataset.csv")

# Build models
results <- build_predictive_models(
  data = my_data,
  target_col = "my_target_column",  # Change this!
  output_dir = "my_analysis"
)
```

### Custom Settings

```r
results <- build_predictive_models(
  data = my_data,
  target_col = "outcome",
  test_split = 0.2,         # 20% for testing
  n_folds = 5,              # 5-fold CV
  models_to_train = c("baseline", "tree", "random_forest"),
  output_dir = "results",
  save_models = TRUE,       # Save .rds files
  seed = 42                 # Reproducibility
)
```

## Understanding the Output

### Console Output

You'll see progress messages like:
```
=== PREDICTIVE MODEL BUILDER ===

[1/7] Preparing data...
[2/7] Creating preprocessing recipe and CV folds...
[3/7] Training models with cross-validation...
--- Training baseline ---
--- Training tree ---
--- Training random_forest ---
[4/7] Comparing models and selecting best...
[5/7] Generating visualizations...
[6/7] Saving results...
[7/7] Generating summary report...

=== MODEL BUILDING COMPLETE ===
Best model: random_forest
```

### Output Files

```
output/
├── models/
│   ├── baseline.rds
│   ├── tree.rds
│   └── random_forest.rds
├── plots/
│   ├── roc_curves.png              (classification)
│   ├── confusion_matrix_*.png      (classification)
│   ├── regression_diagnostics_*.png (regression)
│   ├── feature_importance_*.png
│   ├── model_comparison.png
│   └── cv_stability.png
└── results/
    ├── metrics_comparison.csv
    ├── cv_results.csv
    └── model_report.txt
```

## Common Workflows

### Workflow 1: Quick Model Comparison

```r
# 1. Open RStudio by double-clicking .Rproj file
# 2. Load tool
source("predictive_model_builder.R")

# 3. Load your data
my_data <- read.csv("data.csv")

# 4. Build models
results <- build_predictive_models(my_data, target_col = "target")

# 5. Check which model won
print(results$best_model_name)

# 6. View plots in output/plots/
```

### Workflow 2: Test Different Data Scenarios

```r
source("predictive_model_builder.R")

# Easy classification
easy_data <- generate_classification_data(
  n_samples = 500,
  class_separation = 2.0  # Easy to separate
)
results_easy <- build_predictive_models(easy_data, output_dir = "easy")

# Hard classification
hard_data <- generate_classification_data(
  n_samples = 500,
  class_separation = 0.5  # Hard to separate
)
results_hard <- build_predictive_models(hard_data, output_dir = "hard")

# Compare results
print("Easy data:")
print(results_easy$comparison$comparison)
print("Hard data:")
print(results_hard$comparison$comparison)
```

### Workflow 3: Production Pipeline

```r
source("predictive_model_builder.R")

# 1. Build models
my_data <- read.csv("training_data.csv")
results <- build_predictive_models(
  my_data,
  target_col = "outcome",
  output_dir = "production_models"
)

# 2. Load best model later
best_model <- readRDS("production_models/models/random_forest.rds")

# 3. Make predictions on new data
new_data <- read.csv("new_data.csv")
predictions <- quick_predict(best_model, new_data, "classification")

# 4. Use predictions
write.csv(predictions, "predictions.csv")
```

## Next Steps

1. ✅ Complete first-time setup (you're probably done!)
2. 🧪 Run examples:
   - `source("examples/example_classification.R")`
   - `source("examples/example_regression.R")`
   - `source("examples/synthetic_data_examples.R")`
3. 📖 Read `README.md` for full documentation
4. 🚀 Try with your own data
5. 📊 Examine the visualizations in `plots/`

## File Structure

```
predictive_model_builder/
├── predictive_model_builder.Rproj  ← Double-click this to start
├── START_HERE.R                    ← Or run this for auto-setup
├── predictive_model_builder.R      ← Main script (1100+ lines)
├── install_packages.R              ← Package installer
├── README.md                       ← Full documentation
├── PROJECT_SUMMARY.txt             ← Technical details
├── GETTING_STARTED.md              ← This file
├── examples/
│   ├── example_classification.R    ← Classification demos
│   ├── example_regression.R        ← Regression demos
│   └── synthetic_data_examples.R   ← Data generation
├── models/                         ← Saved models (auto-created)
├── plots/                          ← Visualizations (auto-created)
└── results/                        ← Metrics (auto-created)
```

## Tips for Success

1. **Always use the .Rproj file** - Easiest way to ensure everything works
2. **Start with synthetic data** - Test the tool before using real data
3. **Check cross-validation results** - Look at `cv_stability.png` for reliability
4. **Examine all plots** - They tell important stories about your models
5. **Save your analysis scripts** - Keep track of what you did
6. **Use sensible defaults** - The defaults work well for most cases

## Model Selection Guide

The tool will automatically select the best model, but here's what to expect:

**For Linear/Simple Patterns:**
- Baseline model (logistic/linear regression) often wins
- Fast, interpretable, good generalization

**For Complex/Non-linear Patterns:**
- Random Forest usually wins
- Handles interactions and non-linearity
- Check feature importance plots

**For Interpretability:**
- Decision Tree is most interpretable
- Random Forest with feature importance is next
- Baseline model coefficients are easiest to explain

## Performance Expectations

**Typical Runtime** (500 samples, 10 features, 5-fold CV):
- Baseline: ~5 seconds
- Decision Tree: ~30 seconds (27 hyperparameter combinations)
- Random Forest: ~60 seconds (9 combinations)
- **Total: ~2 minutes**

**Tips for Faster Runs:**
- Use `n_folds = 3` instead of 5
- Train only baseline: `models_to_train = "baseline"`
- Reduce sample size for initial testing

## Getting Help

- 📖 **Full Documentation**: `README.md`
- 🔧 **Technical Details**: `PROJECT_SUMMARY.txt`
- 🧪 **Working Examples**: `examples/` folder
- 💻 **Function Help**: `?build_predictive_models` in R console

## Still Having Issues?

1. ✅ Check R version: `R.version.string` (need ≥ 4.0.0)
2. ✅ Verify working directory: `getwd()`
3. ✅ Ensure packages installed: `source("install_packages.R")`
4. ✅ Try restarting RStudio
5. ✅ Run `START_HERE.R` - it fixes most issues!

---

**You're now ready to build predictive models!** 🎉

Start with synthetic data, then move to your own datasets. Happy modeling!
