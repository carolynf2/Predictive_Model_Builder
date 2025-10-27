# =====================================================
# Synthetic Data Generation Examples
# =====================================================

# Load the model builder (for data generation functions)
source("../predictive_model_builder.R")

cat("\n=== SYNTHETIC DATA GENERATION EXAMPLES ===\n\n")

# =====================================================
# Classification Data Examples
# =====================================================

cat("CLASSIFICATION DATA GENERATION\n")
cat("==============================\n\n")

# Example 1: Binary classification, easy (high separation)
cat("1. Easy Binary Classification (High Separation)\n")
cat("------------------------------------------------\n")
data_easy <- generate_classification_data(
  n_samples = 300,
  n_features = 8,
  n_informative = 4,
  n_classes = 2,
  class_separation = 2.0,  # High separation = easy
  noise_level = 0.05,
  nonlinear = FALSE,
  seed = 1
)
cat("Data shape:", nrow(data_easy), "x", ncol(data_easy), "\n")
cat("Class balance:\n")
print(table(data_easy$target))

# Example 2: Binary classification, hard (low separation)
cat("\n2. Hard Binary Classification (Low Separation)\n")
cat("-----------------------------------------------\n")
data_hard <- generate_classification_data(
  n_samples = 300,
  n_features = 8,
  n_informative = 4,
  n_classes = 2,
  class_separation = 0.5,  # Low separation = hard
  noise_level = 0.2,
  nonlinear = FALSE,
  seed = 2
)
cat("Data shape:", nrow(data_hard), "x", ncol(data_hard), "\n")
cat("Class balance:\n")
print(table(data_hard$target))

# Example 3: Non-linear decision boundary
cat("\n3. Non-linear Decision Boundary\n")
cat("-------------------------------\n")
data_nonlinear <- generate_classification_data(
  n_samples = 400,
  n_features = 10,
  n_informative = 5,
  n_classes = 2,
  class_separation = 1.0,
  noise_level = 0.1,
  nonlinear = TRUE,  # Non-linear patterns
  seed = 3
)
cat("Data shape:", nrow(data_nonlinear), "x", ncol(data_nonlinear), "\n")
cat("Class balance:\n")
print(table(data_nonlinear$target))

# Example 4: Multi-class classification
cat("\n4. Multi-class Classification (3 classes)\n")
cat("------------------------------------------\n")
data_multiclass <- generate_classification_data(
  n_samples = 450,
  n_features = 12,
  n_informative = 6,
  n_classes = 3,  # 3 classes
  class_separation = 1.2,
  noise_level = 0.1,
  nonlinear = FALSE,
  seed = 4
)
cat("Data shape:", nrow(data_multiclass), "x", ncol(data_multiclass), "\n")
cat("Class balance:\n")
print(table(data_multiclass$target))

# Example 5: Imbalanced classes
cat("\n5. Imbalanced Binary Classification\n")
cat("------------------------------------\n")
# Generate balanced data first
data_balanced <- generate_classification_data(
  n_samples = 500,
  n_features = 8,
  n_informative = 4,
  n_classes = 2,
  class_separation = 1.5,
  noise_level = 0.1,
  nonlinear = FALSE,
  seed = 5
)

# Create imbalance by undersampling one class
class_a <- data_balanced %>% filter(target == "Class_A") %>% sample_n(350)
class_b <- data_balanced %>% filter(target == "Class_B") %>% sample_n(50)
data_imbalanced <- bind_rows(class_a, class_b) %>% sample_frac(1)  # Shuffle

cat("Data shape:", nrow(data_imbalanced), "x", ncol(data_imbalanced), "\n")
cat("Class balance:\n")
print(table(data_imbalanced$target))
cat("Imbalance ratio:", max(table(data_imbalanced$target)) / min(table(data_imbalanced$target)), ":1\n")

# =====================================================
# Regression Data Examples
# =====================================================

cat("\n\nREGRESSION DATA GENERATION\n")
cat("==========================\n\n")

# Example 6: Linear regression, low noise
cat("6. Linear Regression (Low Noise)\n")
cat("----------------------------------\n")
data_lin_clean <- generate_regression_data(
  n_samples = 300,
  n_features = 8,
  n_informative = 4,
  noise_level = 0.05,  # Low noise
  nonlinear = FALSE,
  seed = 6
)
cat("Data shape:", nrow(data_lin_clean), "x", ncol(data_lin_clean), "\n")
cat("Target range:", round(min(data_lin_clean$target), 2), "to",
    round(max(data_lin_clean$target), 2), "\n")
cat("Target std dev:", round(sd(data_lin_clean$target), 2), "\n")

# Example 7: Linear regression, high noise
cat("\n7. Linear Regression (High Noise)\n")
cat("----------------------------------\n")
data_lin_noisy <- generate_regression_data(
  n_samples = 300,
  n_features = 8,
  n_informative = 4,
  noise_level = 0.3,  # High noise
  nonlinear = FALSE,
  seed = 7
)
cat("Data shape:", nrow(data_lin_noisy), "x", ncol(data_lin_noisy), "\n")
cat("Target range:", round(min(data_lin_noisy$target), 2), "to",
    round(max(data_lin_noisy$target), 2), "\n")
cat("Target std dev:", round(sd(data_lin_noisy$target), 2), "\n")

# Example 8: Non-linear regression
cat("\n8. Non-linear Regression\n")
cat("------------------------\n")
data_nonlin_reg <- generate_regression_data(
  n_samples = 400,
  n_features = 10,
  n_informative = 5,
  noise_level = 0.1,
  nonlinear = TRUE,  # Non-linear relationship
  seed = 8
)
cat("Data shape:", nrow(data_nonlin_reg), "x", ncol(data_nonlin_reg), "\n")
cat("Target range:", round(min(data_nonlin_reg$target), 2), "to",
    round(max(data_nonlin_reg$target), 2), "\n")
cat("Target std dev:", round(sd(data_nonlin_reg$target), 2), "\n")

# Example 9: Many features, few informative
cat("\n9. Many Features, Few Informative\n")
cat("----------------------------------\n")
data_many_features <- generate_regression_data(
  n_samples = 500,
  n_features = 50,  # Many features
  n_informative = 5,  # Only 5 are informative
  noise_level = 0.1,
  nonlinear = FALSE,
  seed = 9
)
cat("Data shape:", nrow(data_many_features), "x", ncol(data_many_features), "\n")
cat("Informative features: 5 out of", ncol(data_many_features) - 1, "\n")
cat("Feature importance: Only feature_1 through feature_5 are predictive\n")

# =====================================================
# Visualizing Generated Data
# =====================================================

cat("\n\nVISUALIZATION EXAMPLES\n")
cat("======================\n\n")

# Create plots directory if it doesn't exist
if (!dir.exists("../plots/synthetic_data")) {
  dir.create("../plots/synthetic_data", recursive = TRUE)
}

# Plot 1: Easy vs Hard Classification
cat("Creating visualization: Easy vs Hard Classification\n")
p1 <- ggplot(data_easy, aes(x = feature_1, y = feature_2, color = target)) +
  geom_point(alpha = 0.6) +
  theme_minimal() +
  labs(title = "Easy Binary Classification",
       subtitle = "High class separation") +
  theme(plot.title = element_text(hjust = 0.5, face = "bold"))

p2 <- ggplot(data_hard, aes(x = feature_1, y = feature_2, color = target)) +
  geom_point(alpha = 0.6) +
  theme_minimal() +
  labs(title = "Hard Binary Classification",
       subtitle = "Low class separation") +
  theme(plot.title = element_text(hjust = 0.5, face = "bold"))

combined1 <- p1 + p2
ggsave("../plots/synthetic_data/classification_difficulty.png", combined1,
       width = 12, height = 5, dpi = 150)
cat("Saved: plots/synthetic_data/classification_difficulty.png\n")

# Plot 2: Linear vs Non-linear Classification
cat("\nCreating visualization: Linear vs Non-linear Classification\n")
data_linear_class <- generate_classification_data(400, 10, 5, 2, 1.0, 0.1, FALSE, 10)

p3 <- ggplot(data_linear_class, aes(x = feature_1, y = feature_2, color = target)) +
  geom_point(alpha = 0.6) +
  theme_minimal() +
  labs(title = "Linear Decision Boundary") +
  theme(plot.title = element_text(hjust = 0.5, face = "bold"))

p4 <- ggplot(data_nonlinear, aes(x = feature_1, y = feature_2, color = target)) +
  geom_point(alpha = 0.6) +
  theme_minimal() +
  labs(title = "Non-linear Decision Boundary") +
  theme(plot.title = element_text(hjust = 0.5, face = "bold"))

combined2 <- p3 + p4
ggsave("../plots/synthetic_data/linear_vs_nonlinear_class.png", combined2,
       width = 12, height = 5, dpi = 150)
cat("Saved: plots/synthetic_data/linear_vs_nonlinear_class.png\n")

# Plot 3: Regression scatter plots
cat("\nCreating visualization: Regression Relationships\n")
p5 <- ggplot(data_lin_clean, aes(x = feature_1, y = target)) +
  geom_point(alpha = 0.5, color = "steelblue") +
  geom_smooth(method = "lm", color = "red", se = FALSE) +
  theme_minimal() +
  labs(title = "Linear Regression (Low Noise)") +
  theme(plot.title = element_text(hjust = 0.5, face = "bold"))

p6 <- ggplot(data_nonlin_reg, aes(x = feature_1, y = target)) +
  geom_point(alpha = 0.5, color = "darkorange") +
  geom_smooth(method = "loess", color = "darkgreen", se = FALSE) +
  theme_minimal() +
  labs(title = "Non-linear Regression") +
  theme(plot.title = element_text(hjust = 0.5, face = "bold"))

combined3 <- p5 + p6
ggsave("../plots/synthetic_data/regression_relationships.png", combined3,
       width = 12, height = 5, dpi = 150)
cat("Saved: plots/synthetic_data/regression_relationships.png\n")

cat("\n=== Synthetic Data Examples Complete ===\n")
cat("\nGenerated datasets are stored in memory.\n")
cat("Visualizations saved to: plots/synthetic_data/\n")
cat("\nTip: Use these datasets to test the predictive model builder\n")
cat("and understand how different data characteristics affect model performance.\n")
