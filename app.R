
# ═══════════════════════════════════════════════════
# ViewAnalytiR — YouTube Video Performance Analyzer
# Main Shiny Application (app.R)
# Course: AGI1252 — Fundamentals of Data Science
# ═══════════════════════════════════════════════════

# ── Load Libraries ──
library(shiny)
library(shinyjs)
library(plotly)
library(DT)
library(dplyr)
library(rpart)
library(randomForest)

# ── Source Modules ──
source("generate_dataset.R")
source("ui_landing.R")
source("ui_dashboard.R")
source("server_logic.R")

# ═══════════════════════════════════
# DATA LOADING
# ═══════════════════════════════════
if (file.exists("youtube_dataset.csv")) {
  dataset <- read.csv("youtube_dataset.csv", stringsAsFactors = FALSE)
  cat("Loaded dataset from youtube_dataset.csv\n")
} else {
  dataset <- generate_youtube_data()
  write.csv(dataset, "youtube_dataset.csv", row.names = FALSE)
  cat("Generated and saved youtube_dataset.csv\n")
}

cat("Dataset:", nrow(dataset), "videos |",
    "Tiers:", paste(names(table(dataset$performance_tier)), table(dataset$performance_tier), collapse = ", "), "\n")


# ═══════════════════════════════════
# ML MODEL TRAINING
# ═══════════════════════════════════
cat("Training ML models...\n")

# Prepare features
features <- c("views", "likes", "comments", "shares", "watch_time_minutes",
               "duration_seconds", "subscriber_count")
ml_data <- dataset[, c(features, "engagement_rate", "performance_tier")]
ml_data$performance_tier <- as.factor(ml_data$performance_tier)

# 1. Linear Regression — predict engagement rate
set.seed(42)
train_idx <- sample(1:nrow(ml_data), 0.8 * nrow(ml_data))
train_set <- ml_data[train_idx, ]
test_set <- ml_data[-train_idx, ]

lr_model <- lm(engagement_rate ~ views + likes + comments + shares +
                 watch_time_minutes + duration_seconds + subscriber_count,
               data = train_set)
lr_pred <- predict(lr_model, test_set)
lr_rmse <- sqrt(mean((test_set$engagement_rate - lr_pred)^2))
ss_res <- sum((test_set$engagement_rate - lr_pred)^2)
ss_tot <- sum((test_set$engagement_rate - mean(test_set$engagement_rate))^2)
lr_r2 <- ifelse(ss_tot == 0, 0, 1 - ss_res / ss_tot)

# 2. Decision Tree — classify performance tier
dt_model <- rpart(performance_tier ~ views + likes + comments + shares +
                    watch_time_minutes + duration_seconds + subscriber_count,
                  data = train_set, method = "class")
dt_pred <- predict(dt_model, test_set, type = "class")
dt_accuracy <- mean(dt_pred == test_set$performance_tier)

# 3. Random Forest — classify performance tier
rf_model <- randomForest(performance_tier ~ views + likes + comments + shares +
                           watch_time_minutes + duration_seconds + subscriber_count,
                         data = train_set, ntree = 100, importance = TRUE)
rf_pred <- predict(rf_model, test_set)
rf_accuracy <- mean(rf_pred == test_set$performance_tier)

# Feature importance
rf_imp <- importance(rf_model, type = 2)
rf_importance <- data.frame(
  Feature = rownames(rf_imp),
  Importance = as.numeric(rf_imp[, 1]),
  stringsAsFactors = FALSE
)
rf_importance$Feature <- gsub("_", " ", tools::toTitleCase(rf_importance$Feature))

# Model comparison
model_comparison <- data.frame(
  Model = c("Linear Regression", "Decision Tree", "Random Forest"),
  Type = c("Regression", "Classification", "Classification"),
  Accuracy = c(max(0, lr_r2), dt_accuracy, rf_accuracy),
  Error = c(lr_rmse, 1 - dt_accuracy, 1 - rf_accuracy),
  stringsAsFactors = FALSE
)

ml_models <- list(
  lr_r2 = lr_r2, lr_rmse = lr_rmse,
  dt_accuracy = dt_accuracy, rf_accuracy = rf_accuracy,
  rf_importance = rf_importance, comparison = model_comparison
)

cat("ML Training complete!\n")
cat("  Linear Regression R2:", round(lr_r2, 4), "RMSE:", round(lr_rmse, 4), "\n")
cat("  Decision Tree Accuracy:", round(dt_accuracy * 100, 1), "%\n")
cat("  Random Forest Accuracy:", round(rf_accuracy * 100, 1), "%\n")


# ═══════════════════════════════════
# UI DEFINITION
# ═══════════════════════════════════
ui <- fluidPage(
  useShinyjs(),

  tags$head(
    tags$meta(charset = "UTF-8"),
    tags$meta(name = "viewport", content = "width=device-width, initial-scale=1.0"),
    tags$title("ViewAnalytiR \u2014 YouTube Video Performance Analyzer"),
    tags$meta(name = "description", content = "ViewAnalytiR is a YouTube Video Performance Analyzer built with R, Shiny, ggplot2, and machine learning."),
    tags$link(rel = "preconnect", href = "https://fonts.googleapis.com"),
    tags$link(rel = "preconnect", href = "https://fonts.gstatic.com", crossorigin = NA),
    tags$link(href = "https://fonts.googleapis.com/css2?family=Syne:wght@400;500;600;700;800&family=Instrument+Sans:wght@400;500;600;700&family=Inter:wght@400;500;600;700;800&display=swap", rel = "stylesheet"),
    tags$link(rel = "stylesheet", type = "text/css", href = "styles.css"),

    # ── Client-Side JavaScript ──
    tags$script(HTML('
      // ── View Switching (Landing <-> Dashboard) ──
      function switchToView(view) {
        if (view === "dashboard") {
          document.getElementById("view-landing").style.display = "none";
          document.getElementById("view-dashboard").style.display = "block";
          window.scrollTo({top: 0});
          setTimeout(function() { 
            window.dispatchEvent(new Event("resize")); 
            if (window.jQuery) { $(window).trigger("resize"); $(document).trigger("shown"); }
          }, 100);
        } else {
          document.getElementById("view-dashboard").style.display = "none";
          document.getElementById("view-landing").style.display = "block";
          window.scrollTo({top: 0});
        }
      }

      // ── Dashboard Sub-Page Switching ──
      function switchDashPage(page) {
        document.querySelectorAll(".dash-page").forEach(function(el) {
          el.classList.remove("active");
          el.style.display = "none";
        });
        var target = document.getElementById("page-" + page);
        if (target) {
          target.classList.add("active");
          target.style.display = "block";
        }
        document.querySelectorAll(".sidebar-nav-item").forEach(function(btn) {
          btn.classList.remove("active");
          if (btn.getAttribute("data-page") === page) btn.classList.add("active");
        });
        window.scrollTo({top: 0, behavior: "smooth"});
        setTimeout(function() { 
          window.dispatchEvent(new Event("resize")); 
          if (window.jQuery) { $(window).trigger("resize"); $(document).trigger("shown"); }
        }, 150);
      }

      // ── Landing Page: Navbar Scroll Effect ──
      window.addEventListener("scroll", function() {
        var nav = document.getElementById("landing-nav");
        if (nav) {
          if (window.scrollY > 60) nav.classList.add("scrolled");
          else nav.classList.remove("scrolled");
        }
      }, {passive: true});

      // ── Landing Page: Scroll Animations ──
      document.addEventListener("DOMContentLoaded", function() {
        var observer = new IntersectionObserver(function(entries) {
          entries.forEach(function(entry) {
            if (entry.isIntersecting) {
              entry.target.classList.add("visible");
              observer.unobserve(entry.target);
            }
          });
        }, {threshold: 0.12, rootMargin: "0px 0px -40px 0px"});

        document.querySelectorAll(".animate-on-scroll").forEach(function(el) {
          observer.observe(el);
        });
      });

      // ── Smooth Scroll for Anchor Links ──
      document.addEventListener("click", function(e) {
        var anchor = e.target.closest("a[href^=\'#\']");
        if (anchor) {
          var href = anchor.getAttribute("href");
          if (href === "#") return;
          var target = document.querySelector(href);
          if (target) {
            e.preventDefault();
            var offset = target.getBoundingClientRect().top + window.pageYOffset - 75;
            window.scrollTo({top: offset, behavior: "smooth"});
          }
        }
      });
    '))
  ),

  # ── Landing Page ──
  landing_page_ui(),

  # ── Dashboard ──
  dashboard_page_ui()
)


# ═══════════════════════════════════
# SERVER
# ═══════════════════════════════════
server <- server_logic(dataset, ml_models)


# ═══════════════════════════════════
# RUN APP
# ═══════════════════════════════════
shinyApp(ui = ui, server = server)
