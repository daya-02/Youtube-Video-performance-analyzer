# ═══════════════════════════════════════════════════
# ViewAnalytiR — Install Required R Packages
# Run this script ONCE before launching the app
# ═══════════════════════════════════════════════════

required_packages <- c(
  "shiny",        # Web application framework
  "shinyjs",      # JavaScript operations in Shiny
  "plotly",       # Interactive charts (includes ggplot2)
  "DT",           # Interactive data tables
  "dplyr",        # Data manipulation
  "rpart",        # Decision Trees
  "randomForest", # Random Forest algorithm
  "caret",        # ML model training & evaluation
  "e1071"         # Required by caret for some models
)

# Install only missing packages
missing <- required_packages[!required_packages %in% installed.packages()[, "Package"]]

if (length(missing) > 0) {
  cat("Installing missing packages:", paste(missing, collapse = ", "), "\n")
  install.packages(missing, dependencies = TRUE, repos = "https://cran.r-project.org")
  cat("\n✅ All packages installed successfully!\n")
} else {
  cat("✅ All required packages are already installed.\n")
}
