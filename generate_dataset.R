# ═══════════════════════════════════════════════════
# ViewAnalytiR — YouTube Dataset Generator
# Generates a realistic mock dataset of 30 YouTube videos
# Run this script once OR it will auto-run from app.R
# ═══════════════════════════════════════════════════

generate_youtube_data <- function() {
  set.seed(2024)
  
  # ── Video titles ──
  video_titles <- c(
    "Ultimate Python Tutorial for Beginners 2024",
    "I Tried Living Like a Monk for 30 Days",
    "iPhone 16 Pro Max - Honest Review After 1 Month",
    "Homemade Ramen That's Better Than Restaurant",
    "Full Body HIIT Workout - No Equipment Needed",
    "Building a $10K Gaming PC - Was It Worth It?",
    "How I Learned Machine Learning in 3 Months",
    "Street Food Tour in Bangkok - Hidden Gems!",
    "10 Minute Morning Yoga for Energy & Focus",
    "Tesla Cybertruck Review - Future or Failure?",
    "Italian Pasta Masterclass by a Real Chef",
    "Minecraft Survival Let's Play - Episode 42",
    "Data Science Roadmap 2024 - Complete Guide",
    "Day in My Life as a Software Engineer in NYC",
    "Gordon Ramsay's Quick & Easy Dinner Recipes",
    "Top 10 Leg Exercises You're Not Doing",
    "React.js Full Course for Beginners - 6 Hours",
    "Moving to Japan - My First Week Experience",
    "GTA 6 Trailer Analysis - Every Detail Decoded",
    "Mastering SQL in 2 Hours - Full Tutorial",
    "Budget Meal Prep for the Week Under $25",
    "5K to Marathon - My Running Transformation",
    "Apple Vision Pro - 2 Weeks Later Review",
    "Solo Travel Vlog - 48 Hours in Paris",
    "Elden Ring DLC - Is Shadow of the Erdtree Good?",
    "AWS Cloud Practitioner Exam Prep - Full Guide",
    "Easy Korean BBQ at Home - Complete Guide",
    "My 100 Push-Ups a Day Challenge - 30 Day Results",
    "Notion Productivity System - Full Setup Guide",
    "Why I Quit My $200K Tech Job - The Truth"
  )
  
  # ── Category assignments ──
  categories <- c(
    "Education", "Vlog", "Tech", "Cooking", "Fitness", "Gaming",
    "Education", "Cooking", "Fitness", "Tech", "Cooking", "Gaming",
    "Education", "Vlog", "Cooking", "Fitness", "Tech", "Vlog",
    "Gaming", "Education", "Cooking", "Fitness", "Tech", "Vlog",
    "Gaming", "Education", "Cooking", "Fitness", "Education", "Vlog"
  )
  
  n <- 30
  
  # ── Generate realistic metrics ──
  views <- sample(10000:2500000, n)
  like_rate <- runif(n, 0.04, 0.13)
  comment_rate <- runif(n, 0.004, 0.022)
  share_rate <- runif(n, 0.001, 0.012)
  
  likes <- round(views * like_rate)
  comments <- round(views * comment_rate)
  shares <- round(views * share_rate)
  
  engagement_rate <- round(((likes + comments + shares) / views) * 100, 2)
  like_to_view_ratio <- round((likes / views) * 100, 2)
  
  performance_tier <- ifelse(
    engagement_rate >= 8, "High",
    ifelse(engagement_rate >= 4, "Moderate", "Low")
  )
  
  # ── Upload dates spread across 2024 ──
  upload_dates <- as.Date("2024-01-05") + sort(sample(0:350, n))
  day_names <- c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
  upload_day <- day_names[as.POSIXlt(upload_dates)$wday]
  # R wday: 0=Sun, adjust
  upload_day <- weekdays(upload_dates, abbreviate = TRUE)
  
  duration_seconds <- sample(180:1800, n)
  subscriber_count <- sample(5000:800000, n)
  watch_time_minutes <- round(runif(n, 2.5, 18), 2)
  
  dataset <- data.frame(
    id = 1:n,
    title = video_titles,
    category = categories,
    views = views,
    likes = likes,
    comments = comments,
    shares = shares,
    watch_time_minutes = watch_time_minutes,
    upload_date = as.character(upload_dates),
    upload_day = upload_day,
    duration_seconds = duration_seconds,
    subscriber_count = subscriber_count,
    engagement_rate = engagement_rate,
    like_to_view_ratio = like_to_view_ratio,
    performance_tier = performance_tier,
    stringsAsFactors = FALSE
  )
  
  return(dataset)
}

# Run if executed directly
if (sys.nframe() == 0) {
  dataset <- generate_youtube_data()
  write.csv(dataset, "youtube_dataset.csv", row.names = FALSE)
  cat("Dataset generated: youtube_dataset.csv (", nrow(dataset), "videos)\n")
  print(table(dataset$performance_tier))
}
