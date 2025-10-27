# =====================================================
# Predictive Model Builder with Cross-Validation
# =====================================================
# Quick model training and comparison tool using tidymodels framework

# Load required packages
suppressPackageStartupMessages({
  library(tidymodels)
  library(tidyverse)
  library(yardstick)
  library(ranger)      # For random forest
  library(rpart)       # For decision trees
  library(patchwork)   # For plot composition
})

# =====================================================
# SYNTHETIC DATA GENERATION
# =====================================================

#' Generate synthetic classification data
#'
#' @param n_samples Number of observations (default: 500)
#' @param n_features Number of predictor variables (default: 10)
#' @param n_informative Number of informative features (default: 5)
#' @param n_classes Number of classes (default: 2)
#' @param class_separation Degree of class separation (default: 1.0)
#' @param noise_level Amount of noise to add (default: 0.1)
#' @param nonlinear Whether to add non-linear patterns (default: FALSE)
#' @param seed Random seed for reproducibility (default: 42)
#' @return A data frame with features and target
generate_classification_data <- function(n_samples = 500,
                                         n_features = 10,
                                         n_informative = 5,
                                         n_classes = 2,
                                         class_separation = 1.0,
                                         noise_level = 0.1,
                                         nonlinear = FALSE,
                                         seed = 42) {
  set.seed(seed)

  # Generate informative features
  X_informative <- matrix(rnorm(n_samples * n_informative),
                         nrow = n_samples, ncol = n_informative)

  # Create class labels based on linear combination of informative features
  if (nonlinear) {
    # Non-linear decision boundary
    scores <- X_informative[, 1]^2 + X_informative[, 2]^2 +
             sin(X_informative[, 3]) +
             rowSums(X_informative[, 4:min(5, n_informative), drop = FALSE])
  } else {
    # Linear decision boundary
    weights <- rnorm(n_informative) * class_separation
    scores <- X_informative %*% weights
  }

  # Convert scores to class labels
  if (n_classes == 2) {
    probs <- plogis(scores)
    y <- ifelse(probs > 0.5, "Class_A", "Class_B")
  } else {
    # Multi-class: use quantiles to create classes
    breaks <- quantile(scores, probs = seq(0, 1, length.out = n_classes + 1))
    y <- cut(scores, breaks = breaks, labels = paste0("Class_", LETTERS[1:n_classes]),
            include.lowest = TRUE)
    y <- as.character(y)
  }

  # Add noise features (non-informative)
  n_noise <- n_features - n_informative
  if (n_noise > 0) {
    X_noise <- matrix(rnorm(n_samples * n_noise, sd = noise_level),
                     nrow = n_samples, ncol = n_noise)
    X <- cbind(X_informative, X_noise)
  } else {
    X <- X_informative
  }

  # Create data frame
  colnames(X) <- paste0("feature_", 1:n_features)
  df <- as.data.frame(X)
  df$target <- factor(y)

  message(paste("Generated classification data:",
                n_samples, "samples,",
                n_features, "features,",
                n_classes, "classes"))
  message(paste("Class distribution:", paste(table(df$target), collapse = ", ")))

  return(df)
}

#' Generate synthetic regression data
#'
#' @param n_samples Number of observations (default: 500)
#' @param n_features Number of predictor variables (default: 10)
#' @param n_informative Number of informative features (default: 5)
#' @param noise_level Amount of noise to add (default: 0.1)
#' @param nonlinear Whether to add non-linear patterns (default: FALSE)
#' @param seed Random seed for reproducibility (default: 42)
#' @return A data frame with features and target
generate_regression_data <- function(n_samples = 500,
                                     n_features = 10,
                                     n_informative = 5,
                                     noise_level = 0.1,
                                     nonlinear = FALSE,
                                     seed = 42) {
  set.seed(seed)

  # Generate informative features
  X_informative <- matrix(rnorm(n_samples * n_informative),
                         nrow = n_samples, ncol = n_informative)

  # Create target variable
  if (nonlinear) {
    # Non-linear relationship
    y <- X_informative[, 1]^2 +
         sqrt(abs(X_informative[, 2])) * 2 +
         sin(X_informative[, 3] * pi) * 3 +
         rowSums(X_informative[, 4:min(5, n_informative), drop = FALSE]) * 1.5
  } else {
    # Linear relationship
    weights <- rnorm(n_informative, mean = 2, sd = 1)
    y <- as.vector(X_informative %*% weights)
  }

  # Add noise
  y <- y + rnorm(n_samples, sd = sd(y) * noise_level)

  # Add noise features
  n_noise <- n_features - n_informative
  if (n_noise > 0) {
    X_noise <- matrix(rnorm(n_samples * n_noise, sd = 0.5),
                     nrow = n_samples, ncol = n_noise)
    X <- cbind(X_informative, X_noise)
  } else {
    X <- X_informative
  }

  # Create data frame
  colnames(X) <- paste0("feature_", 1:n_features)
  df <- as.data.frame(X)
  df$target <- y

  message(paste("Generated regression data:",
                n_samples, "samples,",
                n_features, "features"))
  message(paste("Target range:", round(min(y), 2), "to", round(max(y), 2)))

  return(df)
}

# =====================================================
# DATA PREPARATION & PROBLEM DETECTION
# =====================================================

#' Detect problem type (classification vs regression)
#'
#' @param data A data frame
#' @param target_col Name of the target column
#' @return Character: "classification" or "regression"
detect_problem_type <- function(data, target_col = "target") {
  if (!target_col %in% names(data)) {
    stop(paste("Target column", target_col, "not found in data"))
  }

  target <- data[[target_col]]

  if (is.factor(target) || is.character(target)) {
    return("classification")
  } else if (is.numeric(target)) {
    # Check if numeric looks like classes (small number of unique values)
    n_unique <- length(unique(target))
    if (n_unique <= 10) {
      message(paste("Target has", n_unique, "unique values. Treating as classification."))
      message("Convert to factor if this is incorrect.")
      return("classification")
    } else {
      return("regression")
    }
  } else {
    stop("Target type not supported. Must be factor, character, or numeric.")
  }
}

#' Prepare data for modeling
#'
#' @param data A data frame
#' @param target_col Name of the target column
#' @param test_split Proportion for test set (default: 0.2)
#' @param seed Random seed (default: 42)
#' @return List with train and test splits
prepare_data <- function(data, target_col = "target", test_split = 0.2, seed = 42) {
  set.seed(seed)

  # Detect problem type
  problem_type <- detect_problem_type(data, target_col)

  # Convert target to factor if classification
  if (problem_type == "classification") {
    data[[target_col]] <- factor(data[[target_col]])
  }

  # Create train/test split
  if (problem_type == "classification") {
    split <- initial_split(data, prop = 1 - test_split, strata = target_col)
  } else {
    split <- initial_split(data, prop = 1 - test_split)
  }

  train_data <- training(split)
  test_data <- testing(split)

  message(paste("Data prepared for", problem_type))
  message(paste("Training set:", nrow(train_data), "samples"))
  message(paste("Test set:", nrow(test_data), "samples"))

  return(list(
    train = train_data,
    test = test_data,
    problem_type = problem_type,
    target_col = target_col
  ))
}

#' Create cross-validation folds
#'
#' @param data Training data
#' @param target_col Name of target column
#' @param problem_type "classification" or "regression"
#' @param n_folds Number of folds (default: 5)
#' @param seed Random seed (default: 42)
#' @return rsample vfold_cv object
create_cv_folds <- function(data, target_col, problem_type, n_folds = 5, seed = 42) {
  set.seed(seed)

  if (problem_type == "classification") {
    # Stratified k-fold for classification
    cv_folds <- vfold_cv(data, v = n_folds, strata = target_col)
    message(paste("Created stratified", n_folds, "-fold CV"))
  } else {
    # Regular k-fold for regression
    cv_folds <- vfold_cv(data, v = n_folds)
    message(paste("Created", n_folds, "-fold CV"))
  }

  return(cv_folds)
}

# =====================================================
# MODEL SPECIFICATIONS
# =====================================================

#' Create preprocessing recipe
#'
#' @param data Training data
#' @param target_col Name of target column
#' @return A recipe object
create_recipe <- function(data, target_col) {
  recipe(as.formula(paste(target_col, "~ .")), data = data) %>%
    step_zv(all_predictors()) %>%           # Remove zero variance
    step_normalize(all_numeric_predictors()) %>%  # Normalize numeric features
    step_dummy(all_nominal_predictors())    # One-hot encode categorical
}

#' Build baseline model (logistic or linear regression)
#'
#' @param problem_type "classification" or "regression"
#' @return Model specification
build_baseline_model <- function(problem_type) {
  if (problem_type == "classification") {
    model_spec <- logistic_reg() %>%
      set_engine("glm") %>%
      set_mode("classification")
    message("Created Logistic Regression model")
  } else {
    model_spec <- linear_reg() %>%
      set_engine("lm") %>%
      set_mode("regression")
    message("Created Linear Regression model")
  }

  return(model_spec)
}

#' Build decision tree model with tuning grid
#'
#' @param problem_type "classification" or "regression"
#' @return List with model spec and tuning grid
build_tree_model <- function(problem_type) {
  model_spec <- decision_tree(
    cost_complexity = tune(),
    tree_depth = tune(),
    min_n = tune()
  ) %>%
    set_engine("rpart") %>%
    set_mode(problem_type)

  # Basic tuning grid
  tune_grid <- grid_regular(
    cost_complexity(range = c(-3, -1)),
    tree_depth(range = c(5, 15)),
    min_n(range = c(5, 20)),
    levels = 3  # 3 levels per parameter = 27 combinations
  )

  message(paste("Created Decision Tree model with", nrow(tune_grid), "hyperparameter combinations"))

  return(list(spec = model_spec, grid = tune_grid))
}

#' Build random forest model with tuning grid
#'
#' @param problem_type "classification" or "regression"
#' @param n_features Number of features in data
#' @return List with model spec and tuning grid
build_random_forest <- function(problem_type, n_features) {
  model_spec <- rand_forest(
    mtry = tune(),
    trees = 500,  # Fixed at 500
    min_n = tune()
  ) %>%
    set_engine("ranger", importance = "impurity") %>%
    set_mode(problem_type)

  # Basic tuning grid
  mtry_max <- min(floor(sqrt(n_features)) + 2, n_features)
  tune_grid <- grid_regular(
    mtry(range = c(max(2, floor(sqrt(n_features)) - 2), mtry_max)),
    min_n(range = c(5, 15)),
    levels = 3  # 3 x 3 = 9 combinations
  )

  message(paste("Created Random Forest model with", nrow(tune_grid), "hyperparameter combinations"))

  return(list(spec = model_spec, grid = tune_grid))
}

# =====================================================
# MODEL TRAINING WITH CROSS-VALIDATION
# =====================================================

#' Train model with cross-validation
#'
#' @param model_spec Model specification
#' @param recipe Preprocessing recipe
#' @param cv_folds Cross-validation folds
#' @param tune_grid Tuning grid (NULL for no tuning)
#' @param metrics Metric set to compute
#' @return Fitted workflow or tuning results
train_with_cv <- function(model_spec, recipe, cv_folds, tune_grid = NULL, metrics) {
  # Create workflow
  wf <- workflow() %>%
    add_recipe(recipe) %>%
    add_model(model_spec)

  if (!is.null(tune_grid)) {
    # Hyperparameter tuning
    message("Starting hyperparameter tuning with cross-validation...")
    tune_results <- wf %>%
      tune_grid(
        resamples = cv_folds,
        grid = tune_grid,
        metrics = metrics,
        control = control_grid(verbose = FALSE, save_pred = TRUE)
      )

    return(tune_results)
  } else {
    # No tuning, just fit with CV
    message("Training with cross-validation...")
    cv_results <- wf %>%
      fit_resamples(
        resamples = cv_folds,
        metrics = metrics,
        control = control_resamples(save_pred = TRUE)
      )

    return(cv_results)
  }
}

#' Select best hyperparameters and finalize model
#'
#' @param tune_results Tuning results from tune_grid
#' @param metric Metric to optimize (e.g., "roc_auc", "rmse")
#' @return Best parameters
select_best_params <- function(tune_results, metric) {
  best_params <- select_best(tune_results, metric = metric)
  message(paste("Best hyperparameters selected based on", metric))
  return(best_params)
}

#' Finalize and fit model on full training data
#'
#' @param workflow Workflow object
#' @param best_params Best hyperparameters (NULL if no tuning)
#' @param train_data Training data
#' @return Fitted workflow
finalize_and_fit <- function(workflow, best_params = NULL, train_data) {
  if (!is.null(best_params)) {
    final_wf <- workflow %>% finalize_workflow(best_params)
  } else {
    final_wf <- workflow
  }

  fitted_wf <- final_wf %>% fit(train_data)
  message("Final model fitted on full training data")

  return(fitted_wf)
}

# =====================================================
# MODEL EVALUATION
# =====================================================

#' Evaluate classification model
#'
#' @param fitted_wf Fitted workflow
#' @param test_data Test data
#' @param target_col Target column name
#' @return List of metrics
evaluate_classification <- function(fitted_wf, test_data, target_col) {
  # Make predictions
  predictions <- fitted_wf %>%
    predict(test_data) %>%
    bind_cols(test_data)

  # Get probability predictions
  pred_probs <- fitted_wf %>%
    predict(test_data, type = "prob") %>%
    bind_cols(predictions)

  # Calculate metrics
  metrics_df <- pred_probs %>%
    metrics(truth = !!sym(target_col), estimate = .pred_class)

  # Additional metrics
  accuracy <- pred_probs %>%
    accuracy(truth = !!sym(target_col), estimate = .pred_class) %>%
    pull(.estimate)

  # ROC AUC (for binary classification)
  target_levels <- levels(test_data[[target_col]])
  if (length(target_levels) == 2) {
    prob_col <- paste0(".pred_", target_levels[1])
    roc_auc <- pred_probs %>%
      roc_auc(truth = !!sym(target_col), !!sym(prob_col)) %>%
      pull(.estimate)

    # Get ROC curve data
    roc_curve_data <- pred_probs %>%
      roc_curve(truth = !!sym(target_col), !!sym(prob_col))
  } else {
    roc_auc <- NA
    roc_curve_data <- NULL
  }

  # Confusion matrix
  conf_mat <- pred_probs %>%
    conf_mat(truth = !!sym(target_col), estimate = .pred_class)

  return(list(
    metrics = metrics_df,
    accuracy = accuracy,
    roc_auc = roc_auc,
    roc_curve = roc_curve_data,
    confusion_matrix = conf_mat,
    predictions = pred_probs
  ))
}

#' Evaluate regression model
#'
#' @param fitted_wf Fitted workflow
#' @param test_data Test data
#' @param target_col Target column name
#' @return List of metrics
evaluate_regression <- function(fitted_wf, test_data, target_col) {
  # Make predictions
  predictions <- fitted_wf %>%
    predict(test_data) %>%
    bind_cols(test_data)

  # Calculate metrics
  metrics_df <- predictions %>%
    metrics(truth = !!sym(target_col), estimate = .pred)

  # Individual metrics
  rmse_val <- predictions %>%
    rmse(truth = !!sym(target_col), estimate = .pred) %>%
    pull(.estimate)

  mae_val <- predictions %>%
    mae(truth = !!sym(target_col), estimate = .pred) %>%
    pull(.estimate)

  rsq_val <- predictions %>%
    rsq(truth = !!sym(target_col), estimate = .pred) %>%
    pull(.estimate)

  # Residuals
  residuals <- predictions %>%
    mutate(residual = !!sym(target_col) - .pred)

  return(list(
    metrics = metrics_df,
    rmse = rmse_val,
    mae = mae_val,
    rsq = rsq_val,
    residuals = residuals,
    predictions = predictions
  ))
}

#' Extract cross-validation metrics
#'
#' @param cv_results CV results from fit_resamples or tune_grid
#' @param model_name Name of the model
#' @return Data frame of CV metrics
extract_cv_metrics <- function(cv_results, model_name) {
  cv_metrics <- collect_metrics(cv_results) %>%
    mutate(model = model_name)

  return(cv_metrics)
}

# =====================================================
# VISUALIZATION FUNCTIONS
# =====================================================

#' Plot ROC curves for classification models
#'
#' @param model_results List of model evaluation results
#' @param output_path Path to save plot
#' @return ggplot object
plot_roc_curves <- function(model_results, output_path = "plots/roc_curves.png") {
  roc_data <- map_dfr(names(model_results), function(model_name) {
    if (!is.null(model_results[[model_name]]$eval$roc_curve)) {
      model_results[[model_name]]$eval$roc_curve %>%
        mutate(model = model_name)
    }
  })

  if (nrow(roc_data) == 0) {
    message("No ROC curve data available")
    return(NULL)
  }

  p <- ggplot(roc_data, aes(x = 1 - specificity, y = sensitivity, color = model)) +
    geom_line(linewidth = 1.2) +
    geom_abline(linetype = "dashed", color = "gray50") +
    theme_minimal() +
    labs(
      title = "ROC Curves - Model Comparison",
      x = "False Positive Rate (1 - Specificity)",
      y = "True Positive Rate (Sensitivity)",
      color = "Model"
    ) +
    theme(legend.position = "bottom",
          plot.title = element_text(hjust = 0.5, face = "bold"))

  ggsave(output_path, p, width = 8, height = 6, dpi = 150)
  message(paste("ROC curves saved to", output_path))

  return(p)
}

#' Plot confusion matrices
#'
#' @param model_results List of model evaluation results
#' @param output_dir Directory to save plots
plot_confusion_matrices <- function(model_results, output_dir = "plots") {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }

  plots <- list()

  for (model_name in names(model_results)) {
    conf_mat <- model_results[[model_name]]$eval$confusion_matrix

    if (!is.null(conf_mat)) {
      p <- autoplot(conf_mat, type = "heatmap") +
        labs(title = paste("Confusion Matrix:", model_name)) +
        theme_minimal() +
        theme(plot.title = element_text(hjust = 0.5, face = "bold"))

      output_path <- file.path(output_dir, paste0("confusion_matrix_", make.names(model_name), ".png"))
      ggsave(output_path, p, width = 6, height = 5, dpi = 150)
      message(paste("Confusion matrix saved to", output_path))

      plots[[model_name]] <- p
    }
  }

  return(plots)
}

#' Plot regression diagnostics
#'
#' @param model_results List of model evaluation results
#' @param output_dir Directory to save plots
plot_regression_diagnostics <- function(model_results, output_dir = "plots") {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }

  plots <- list()

  for (model_name in names(model_results)) {
    residuals <- model_results[[model_name]]$eval$residuals

    if (!is.null(residuals)) {
      # Predicted vs Actual
      p1 <- ggplot(residuals, aes(x = target, y = .pred)) +
        geom_point(alpha = 0.5) +
        geom_abline(slope = 1, intercept = 0, color = "red", linetype = "dashed") +
        theme_minimal() +
        labs(
          title = paste(model_name, "- Predicted vs Actual"),
          x = "Actual",
          y = "Predicted"
        ) +
        theme(plot.title = element_text(hjust = 0.5, face = "bold"))

      # Residual plot
      p2 <- ggplot(residuals, aes(x = .pred, y = residual)) +
        geom_point(alpha = 0.5) +
        geom_hline(yintercept = 0, color = "red", linetype = "dashed") +
        theme_minimal() +
        labs(
          title = paste(model_name, "- Residuals"),
          x = "Predicted",
          y = "Residual"
        ) +
        theme(plot.title = element_text(hjust = 0.5, face = "bold"))

      # Combine plots
      combined <- p1 + p2 + plot_layout(ncol = 2)

      output_path <- file.path(output_dir, paste0("regression_diagnostics_", make.names(model_name), ".png"))
      ggsave(output_path, combined, width = 12, height = 5, dpi = 150)
      message(paste("Regression diagnostics saved to", output_path))

      plots[[model_name]] <- combined
    }
  }

  return(plots)
}

#' Plot feature importance for tree-based models
#'
#' @param model_results List of model evaluation results
#' @param output_dir Directory to save plots
#' @param top_n Number of top features to show (default: 15)
plot_feature_importance <- function(model_results, output_dir = "plots", top_n = 15) {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }

  plots <- list()

  for (model_name in names(model_results)) {
    fitted_wf <- model_results[[model_name]]$fitted_model

    # Extract variable importance (only for ranger models)
    tryCatch({
      if ("ranger" %in% class(extract_fit_parsnip(fitted_wf)$fit)) {
        importance <- extract_fit_parsnip(fitted_wf)$fit$variable.importance

        imp_df <- data.frame(
          feature = names(importance),
          importance = importance
        ) %>%
          arrange(desc(importance)) %>%
          head(top_n)

        p <- ggplot(imp_df, aes(x = reorder(feature, importance), y = importance)) +
          geom_col(fill = "steelblue") +
          coord_flip() +
          theme_minimal() +
          labs(
            title = paste("Feature Importance:", model_name),
            x = "Feature",
            y = "Importance"
          ) +
          theme(plot.title = element_text(hjust = 0.5, face = "bold"))

        output_path <- file.path(output_dir, paste0("feature_importance_", make.names(model_name), ".png"))
        ggsave(output_path, p, width = 8, height = 6, dpi = 150)
        message(paste("Feature importance plot saved to", output_path))

        plots[[model_name]] <- p
      }
    }, error = function(e) {
      message(paste("Could not extract feature importance for", model_name))
    })
  }

  return(plots)
}

#' Plot model comparison chart
#'
#' @param comparison_df Data frame with model metrics
#' @param metric_col Name of metric column to plot
#' @param output_path Path to save plot
#' @return ggplot object
plot_model_comparison <- function(comparison_df, metric_col = "accuracy", output_path = "plots/model_comparison.png") {
  if (!dir.exists(dirname(output_path))) {
    dir.create(dirname(output_path), recursive = TRUE)
  }

  p <- ggplot(comparison_df, aes(x = reorder(model, !!sym(metric_col)), y = !!sym(metric_col), fill = model)) +
    geom_col() +
    geom_text(aes(label = round(!!sym(metric_col), 3)), vjust = -0.5) +
    theme_minimal() +
    labs(
      title = "Model Performance Comparison",
      x = "Model",
      y = metric_col,
      fill = "Model"
    ) +
    theme(legend.position = "none",
          plot.title = element_text(hjust = 0.5, face = "bold"),
          axis.text.x = element_text(angle = 45, hjust = 1))

  ggsave(output_path, p, width = 10, height = 6, dpi = 150)
  message(paste("Model comparison chart saved to", output_path))

  return(p)
}

#' Plot CV performance stability
#'
#' @param cv_metrics_all All CV metrics combined
#' @param metric_name Metric to plot
#' @param output_path Path to save plot
#' @return ggplot object
plot_cv_stability <- function(cv_metrics_all, metric_name, output_path = "plots/cv_stability.png") {
  if (!dir.exists(dirname(output_path))) {
    dir.create(dirname(output_path), recursive = TRUE)
  }

  # Filter for specific metric
  metric_data <- cv_metrics_all %>%
    filter(.metric == metric_name)

  if (nrow(metric_data) == 0) {
    message(paste("No CV data available for metric:", metric_name))
    return(NULL)
  }

  p <- ggplot(metric_data, aes(x = model, y = mean, fill = model)) +
    geom_col() +
    geom_errorbar(aes(ymin = mean - std_err, ymax = mean + std_err), width = 0.2) +
    theme_minimal() +
    labs(
      title = paste("Cross-Validation Performance:", metric_name),
      subtitle = "Error bars show standard error across folds",
      x = "Model",
      y = metric_name
    ) +
    theme(legend.position = "none",
          plot.title = element_text(hjust = 0.5, face = "bold"),
          plot.subtitle = element_text(hjust = 0.5),
          axis.text.x = element_text(angle = 45, hjust = 1))

  ggsave(output_path, p, width = 10, height = 6, dpi = 150)
  message(paste("CV stability plot saved to", output_path))

  return(p)
}

# =====================================================
# MODEL COMPARISON & SELECTION
# =====================================================

#' Compare all models and select best
#'
#' @param model_results List of model results
#' @param problem_type "classification" or "regression"
#' @return List with comparison table and best model
compare_and_select_best <- function(model_results, problem_type) {
  if (problem_type == "classification") {
    comparison <- map_dfr(names(model_results), function(name) {
      eval <- model_results[[name]]$eval
      tibble(
        model = name,
        accuracy = eval$accuracy,
        roc_auc = ifelse(is.na(eval$roc_auc), NA, eval$roc_auc)
      )
    })

    # Select best based on accuracy (or roc_auc if available)
    if (all(is.na(comparison$roc_auc))) {
      best_model_name <- comparison %>%
        arrange(desc(accuracy)) %>%
        slice(1) %>%
        pull(model)
      best_metric <- "accuracy"
    } else {
      best_model_name <- comparison %>%
        arrange(desc(roc_auc)) %>%
        slice(1) %>%
        pull(model)
      best_metric <- "roc_auc"
    }

  } else {
    comparison <- map_dfr(names(model_results), function(name) {
      eval <- model_results[[name]]$eval
      tibble(
        model = name,
        rmse = eval$rmse,
        mae = eval$mae,
        rsq = eval$rsq
      )
    })

    # Select best based on RMSE (lower is better)
    best_model_name <- comparison %>%
      arrange(rmse) %>%
      slice(1) %>%
      pull(model)
    best_metric <- "rmse"
  }

  best_model <- model_results[[best_model_name]]

  message(paste("\n=== Best Model:", best_model_name, "==="))
  message(paste("Selected based on", best_metric))

  return(list(
    comparison = comparison,
    best_model_name = best_model_name,
    best_model = best_model,
    best_metric = best_metric
  ))
}

#' Save model to disk
#'
#' @param fitted_model Fitted workflow
#' @param model_name Model name
#' @param output_dir Output directory
save_model <- function(fitted_model, model_name, output_dir = "models") {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }

  output_path <- file.path(output_dir, paste0(make.names(model_name), ".rds"))
  saveRDS(fitted_model, output_path)
  message(paste("Model saved to", output_path))

  return(output_path)
}

# =====================================================
# MAIN ORCHESTRATION FUNCTION
# =====================================================

#' Build and compare predictive models with cross-validation
#'
#' @param data Data frame with features and target
#' @param target_col Name of target column (default: "target")
#' @param test_split Proportion for test set (default: 0.2)
#' @param n_folds Number of CV folds (default: 5)
#' @param models_to_train Vector of model names to train (default: c("baseline", "tree", "random_forest"))
#' @param output_dir Base output directory (default: ".")
#' @param save_models Whether to save trained models (default: TRUE)
#' @param seed Random seed (default: 42)
#' @return List with all results
build_predictive_models <- function(data,
                                    target_col = "target",
                                    test_split = 0.2,
                                    n_folds = 5,
                                    models_to_train = c("baseline", "tree", "random_forest"),
                                    output_dir = ".",
                                    save_models = TRUE,
                                    seed = 42) {

  message("=== PREDICTIVE MODEL BUILDER ===\n")
  start_time <- Sys.time()

  # 1. Prepare data
  message("[1/7] Preparing data...")
  data_split <- prepare_data(data, target_col, test_split, seed)
  train_data <- data_split$train
  test_data <- data_split$test
  problem_type <- data_split$problem_type

  # 2. Create recipe and CV folds
  message("\n[2/7] Creating preprocessing recipe and CV folds...")
  recipe <- create_recipe(train_data, target_col)
  cv_folds <- create_cv_folds(train_data, target_col, problem_type, n_folds, seed)

  # 3. Define metrics
  if (problem_type == "classification") {
    metrics <- metric_set(accuracy, roc_auc, precision, recall)
    primary_metric <- "roc_auc"
  } else {
    metrics <- metric_set(rmse, mae, rsq)
    primary_metric <- "rmse"
  }

  # 4. Train models
  message("\n[3/7] Training models with cross-validation...")
  model_results <- list()
  cv_metrics_all <- tibble()
  n_features <- ncol(train_data) - 1

  for (model_name in models_to_train) {
    message(paste("\n--- Training", model_name, "---"))

    if (model_name == "baseline") {
      # Baseline model (no tuning)
      model_spec <- build_baseline_model(problem_type)
      cv_results <- train_with_cv(model_spec, recipe, cv_folds, tune_grid = NULL, metrics)

      # Finalize and fit
      wf <- workflow() %>% add_recipe(recipe) %>% add_model(model_spec)
      fitted_model <- finalize_and_fit(wf, NULL, train_data)

    } else if (model_name == "tree") {
      # Decision tree with tuning
      tree_setup <- build_tree_model(problem_type)
      cv_results <- train_with_cv(tree_setup$spec, recipe, cv_folds, tree_setup$grid, metrics)

      # Select best params and fit
      best_params <- select_best_params(cv_results, primary_metric)
      wf <- workflow() %>% add_recipe(recipe) %>% add_model(tree_setup$spec)
      fitted_model <- finalize_and_fit(wf, best_params, train_data)

    } else if (model_name == "random_forest") {
      # Random forest with tuning
      rf_setup <- build_random_forest(problem_type, n_features)
      cv_results <- train_with_cv(rf_setup$spec, recipe, cv_folds, rf_setup$grid, metrics)

      # Select best params and fit
      best_params <- select_best_params(cv_results, primary_metric)
      wf <- workflow() %>% add_recipe(recipe) %>% add_model(rf_setup$spec)
      fitted_model <- finalize_and_fit(wf, best_params, train_data)
    }

    # Extract CV metrics
    cv_metrics <- extract_cv_metrics(cv_results, model_name)
    cv_metrics_all <- bind_rows(cv_metrics_all, cv_metrics)

    # Evaluate on test set
    if (problem_type == "classification") {
      eval_results <- evaluate_classification(fitted_model, test_data, target_col)
    } else {
      eval_results <- evaluate_regression(fitted_model, test_data, target_col)
    }

    # Store results
    model_results[[model_name]] <- list(
      fitted_model = fitted_model,
      cv_results = cv_results,
      cv_metrics = cv_metrics,
      eval = eval_results
    )

    # Save model if requested
    if (save_models) {
      save_model(fitted_model, model_name, file.path(output_dir, "models"))
    }
  }

  # 5. Compare models and select best
  message("\n[4/7] Comparing models and selecting best...")
  comparison_results <- compare_and_select_best(model_results, problem_type)

  # 6. Generate visualizations
  message("\n[5/7] Generating visualizations...")
  if (problem_type == "classification") {
    plot_roc_curves(model_results, file.path(output_dir, "plots/roc_curves.png"))
    plot_confusion_matrices(model_results, file.path(output_dir, "plots"))
  } else {
    plot_regression_diagnostics(model_results, file.path(output_dir, "plots"))
  }

  plot_feature_importance(model_results, file.path(output_dir, "plots"))
  plot_model_comparison(comparison_results$comparison,
                       if(problem_type == "classification") "accuracy" else "rsq",
                       file.path(output_dir, "plots/model_comparison.png"))
  plot_cv_stability(cv_metrics_all, if(problem_type == "classification") "accuracy" else "rmse",
                   file.path(output_dir, "plots/cv_stability.png"))

  # 7. Save results
  message("\n[6/7] Saving results...")
  if (!dir.exists(file.path(output_dir, "results"))) {
    dir.create(file.path(output_dir, "results"), recursive = TRUE)
  }
  write_csv(comparison_results$comparison,
           file.path(output_dir, "results/metrics_comparison.csv"))
  write_csv(cv_metrics_all,
           file.path(output_dir, "results/cv_results.csv"))

  # Generate summary report
  message("\n[7/7] Generating summary report...")
  report_path <- file.path(output_dir, "results/model_report.txt")
  generate_summary_report(comparison_results, cv_metrics_all, problem_type, report_path)

  end_time <- Sys.time()
  elapsed <- round(difftime(end_time, start_time, units = "secs"), 1)

  message(paste("\n=== MODEL BUILDING COMPLETE ==="))
  message(paste("Total time:", elapsed, "seconds"))
  message(paste("Best model:", comparison_results$best_model_name))
  message(paste("Output directory:", normalizePath(output_dir)))

  return(list(
    problem_type = problem_type,
    model_results = model_results,
    comparison = comparison_results,
    cv_metrics = cv_metrics_all,
    best_model = comparison_results$best_model$fitted_model,
    best_model_name = comparison_results$best_model_name,
    elapsed_time = elapsed
  ))
}

#' Generate text summary report
#'
#' @param comparison_results Comparison results
#' @param cv_metrics_all All CV metrics
#' @param problem_type Problem type
#' @param output_path Output file path
generate_summary_report <- function(comparison_results, cv_metrics_all, problem_type, output_path) {
  report <- c()

  report <- c(report, "========================================")
  report <- c(report, "PREDICTIVE MODEL BUILDING REPORT")
  report <- c(report, "========================================")
  report <- c(report, "")
  report <- c(report, paste("Problem Type:", problem_type))
  report <- c(report, paste("Date:", format(Sys.time(), "%Y-%m-%d %H:%M:%S")))
  report <- c(report, "")
  report <- c(report, "----------------------------------------")
  report <- c(report, "MODEL COMPARISON")
  report <- c(report, "----------------------------------------")
  report <- c(report, "")

  comp_str <- capture.output(print(comparison_results$comparison, n = Inf))
  report <- c(report, comp_str)

  report <- c(report, "")
  report <- c(report, "----------------------------------------")
  report <- c(report, "BEST MODEL")
  report <- c(report, "----------------------------------------")
  report <- c(report, "")
  report <- c(report, paste("Model:", comparison_results$best_model_name))
  report <- c(report, paste("Selected based on:", comparison_results$best_metric))
  report <- c(report, "")
  report <- c(report, "----------------------------------------")
  report <- c(report, "CROSS-VALIDATION RESULTS")
  report <- c(report, "----------------------------------------")
  report <- c(report, "")

  cv_summary <- cv_metrics_all %>%
    group_by(model, .metric) %>%
    summarize(mean = mean(mean), std_err = mean(std_err), .groups = "drop")

  cv_str <- capture.output(print(cv_summary, n = Inf))
  report <- c(report, cv_str)

  report <- c(report, "")
  report <- c(report, "========================================")
  report <- c(report, "END OF REPORT")
  report <- c(report, "========================================")

  writeLines(report, output_path)
  message(paste("Summary report saved to", output_path))
}

#' Quick predict function for new data
#'
#' @param fitted_model Fitted workflow
#' @param new_data New data to predict
#' @param problem_type "classification" or "regression"
#' @return Predictions
quick_predict <- function(fitted_model, new_data, problem_type = NULL) {
  if (problem_type == "classification" || is.null(problem_type)) {
    tryCatch({
      preds_class <- fitted_model %>% predict(new_data)
      preds_prob <- fitted_model %>% predict(new_data, type = "prob")
      return(bind_cols(preds_class, preds_prob))
    }, error = function(e) {
      preds <- fitted_model %>% predict(new_data)
      return(preds)
    })
  } else {
    preds <- fitted_model %>% predict(new_data)
    return(preds)
  }
}

message("\n=== Predictive Model Builder Loaded Successfully ===")
message("Main function: build_predictive_models()")
message("Type ?build_predictive_models for help")
