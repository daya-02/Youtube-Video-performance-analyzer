# ═══════════════════════════════════════════════════
# ViewAnalytiR — Server Logic
# ═══════════════════════════════════════════════════

server_logic <- function(dataset, ml_models) {

  function(input, output, session) {

    # ── Plotly dark theme helper ──
    dark_layout <- function(p, ...) {
      p %>% plotly::layout(
        paper_bgcolor = "transparent",
        plot_bgcolor = "transparent",
        font = list(color = "#9ca3af", family = "Inter, Instrument Sans, sans-serif"),
        xaxis = list(gridcolor = "rgba(255,255,255,0.04)", zerolinecolor = "rgba(255,255,255,0.06)"),
        yaxis = list(gridcolor = "rgba(255,255,255,0.04)", zerolinecolor = "rgba(255,255,255,0.06)"),
        margin = list(l = 60, r = 20, t = 20, b = 60),
        ...
      ) %>% plotly::config(displayModeBar = FALSE)
    }

    # Category and tier colors
    cat_colors <- c(Tech = "#7c6af7", Education = "#3b82f6", Cooking = "#fb923c",
                    Fitness = "#22c55e", Vlog = "#f472b6", Gaming = "#22d3ee")
    tier_colors <- c(High = "#22c55e", Moderate = "#f59e0b", Low = "#ef4444")

    # ════════════════════════════════════
    # KPI CARDS
    # ════════════════════════════════════
    output$kpi_total_videos <- renderUI({ tags$span(nrow(dataset)) })
    output$kpi_total_views <- renderUI({
      total <- sum(dataset$views)
      label <- if (total >= 1e6) paste0(round(total / 1e6, 1), "M")
               else if (total >= 1e3) paste0(round(total / 1e3, 1), "K")
               else format(total, big.mark = ",")
      tags$span(label)
    })
    output$kpi_avg_engagement <- renderUI({
      tags$span(paste0(round(mean(dataset$engagement_rate), 2), "%"))
    })
    output$kpi_top_performer <- renderUI({
      top <- dataset[which.max(dataset$views), "title"]
      if (nchar(top) > 36) top <- paste0(substr(top, 1, 36), "\u2026")
      tags$span(style = "font-size:1rem; line-height:1.4;", top)
    })

    # ════════════════════════════════════
    # DASHBOARD CHARTS
    # ════════════════════════════════════

    # Top 10 Videos by Views (horizontal bar)
    output$chart_top_videos <- plotly::renderPlotly({
      top10 <- dataset[order(-dataset$views), ][1:10, ]
      top10$short_title <- ifelse(nchar(top10$title) > 30, paste0(substr(top10$title, 1, 30), "\u2026"), top10$title)
      top10 <- top10[order(top10$views), ]
      colors <- tier_colors[top10$performance_tier]

      plotly::plot_ly(top10, y = ~factor(short_title, levels = short_title), x = ~views,
                      type = "bar", orientation = "h",
                      marker = list(color = colors, line = list(width = 0)),
                      hovertemplate = "<b>%{y}</b><br>Views: %{x:,}<extra></extra>") %>%
        dark_layout(yaxis = list(gridcolor = "transparent", tickfont = list(size = 11)),
                    xaxis = list(gridcolor = "rgba(255,255,255,0.04)",
                                 tickformat = ".2s"),
                    showlegend = FALSE)
    })

    # Performance Tier Donut
    output$chart_tier_donut <- plotly::renderPlotly({
      tier_counts <- table(dataset$performance_tier)
      labels <- paste0(names(tier_counts), " (", tier_counts, " \u00b7 ",
                        round(tier_counts / sum(tier_counts) * 100), "%)")
      plotly::plot_ly(labels = labels, values = as.numeric(tier_counts),
                      type = "pie", hole = 0.62,
                      marker = list(colors = tier_colors[names(tier_counts)], line = list(width = 0)),
                      textinfo = "label", textposition = "outside",
                      textfont = list(size = 11, color = "#9ca3af"),
                      hovertemplate = "%{label}<br>Count: %{value}<extra></extra>") %>%
        dark_layout(showlegend = FALSE)
    })

    # Views vs Engagement Scatter
    output$chart_scatter <- plotly::renderPlotly({
      p <- plotly::plot_ly()
      for (cat in unique(dataset$category)) {
        d <- dataset[dataset$category == cat, ]
        p <- p %>% plotly::add_markers(
          data = d, x = ~views, y = ~engagement_rate,
          name = cat, marker = list(color = cat_colors[cat], size = 10, opacity = 0.8),
          hovertemplate = paste0("<b>", d$title, "</b><br>Views: %{x:,}<br>Engagement: %{y}%<extra></extra>")
        )
      }
      p %>% dark_layout(
        xaxis = list(title = "Views", gridcolor = "rgba(255,255,255,0.04)", tickformat = ".2s"),
        yaxis = list(title = "Engagement Rate (%)", gridcolor = "rgba(255,255,255,0.04)"),
        legend = list(orientation = "h", y = -0.15, font = list(size = 11))
      )
    })

    # Monthly Views Line Chart
    output$chart_monthly <- plotly::renderPlotly({
      dataset$month <- as.numeric(format(as.Date(dataset$upload_date), "%m"))
      monthly <- aggregate(views ~ month, data = dataset, FUN = sum)
      month_labels <- c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec")
      all_months <- data.frame(month = 1:12)
      monthly <- merge(all_months, monthly, by = "month", all.x = TRUE)
      monthly$views[is.na(monthly$views)] <- 0

      plotly::plot_ly(monthly, x = ~month_labels[month], y = ~views, type = "scatter",
                      mode = "lines+markers",
                      line = list(color = "#7c6af7", width = 3, shape = "spline"),
                      marker = list(color = "#7c6af7", size = 8),
                      fill = "tozeroy", fillcolor = "rgba(124,106,247,0.12)",
                      hovertemplate = "%{x}<br>Views: %{y:,}<extra></extra>") %>%
        dark_layout(
          xaxis = list(gridcolor = "rgba(255,255,255,0.04)", categoryorder = "array",
                       categoryarray = month_labels),
          yaxis = list(gridcolor = "rgba(255,255,255,0.04)", tickformat = ".2s"),
          showlegend = FALSE
        )
    })

    # ════════════════════════════════════
    # VIDEO TABLE
    # ════════════════════════════════════
    filtered_data <- reactive({
      data <- dataset
      search <- input$search_input
      if (!is.null(search) && search != "") {
        data <- data[grepl(search, data$title, ignore.case = TRUE), ]
      }
      if (!is.null(input$filter_category) && input$filter_category != "All") {
        data <- data[data$category == input$filter_category, ]
      }
      if (!is.null(input$filter_tier) && input$filter_tier != "All") {
        data <- data[data$performance_tier == input$filter_tier, ]
      }
      data
    })

    output$video_table <- DT::renderDT({
      data <- filtered_data()
      display_data <- data.frame(
        `#` = data$id,
        Title = data$title,
        Category = data$category,
        Views = format(data$views, big.mark = ","),
        Likes = format(data$likes, big.mark = ","),
        `Eng. Rate` = paste0(data$engagement_rate, "%"),
        Tier = sprintf('<span class="tier-badge %s">%s</span>',
                       tolower(data$performance_tier), data$performance_tier),
        `Upload Date` = data$upload_date,
        check.names = FALSE, stringsAsFactors = FALSE
      )
      DT::datatable(display_data, escape = FALSE, rownames = FALSE,
                     options = list(pageLength = 10, dom = "rtip", ordering = TRUE,
                                    language = list(emptyTable = "No matching videos found")),
                     class = "cell-border")
    })

    # ════════════════════════════════════
    # ENGAGEMENT CHARTS
    # ════════════════════════════════════
    output$chart_eng_category <- plotly::renderPlotly({
      cat_eng <- aggregate(engagement_rate ~ category, data = dataset, FUN = mean)
      cat_eng$engagement_rate <- round(cat_eng$engagement_rate, 2)
      colors <- cat_colors[cat_eng$category]

      plotly::plot_ly(cat_eng, x = ~category, y = ~engagement_rate, type = "bar",
                      marker = list(color = colors, line = list(width = 0)),
                      hovertemplate = "%{x}<br>Avg Engagement: %{y}%<extra></extra>") %>%
        dark_layout(
          yaxis = list(title = "Avg Engagement Rate (%)", gridcolor = "rgba(255,255,255,0.04)"),
          xaxis = list(gridcolor = "transparent"),
          showlegend = FALSE
        )
    })

    output$chart_likes_comments <- plotly::renderPlotly({
      p <- plotly::plot_ly()
      for (tier in c("High", "Moderate", "Low")) {
        d <- dataset[dataset$performance_tier == tier, ]
        if (nrow(d) > 0) {
          p <- p %>% plotly::add_markers(
            data = d, x = ~likes, y = ~comments, name = tier,
            marker = list(color = tier_colors[tier], size = 10, opacity = 0.8),
            hovertemplate = paste0("<b>", d$title, "</b><br>Likes: %{x:,}<br>Comments: %{y:,}<extra></extra>")
          )
        }
      }
      p %>% dark_layout(
        xaxis = list(title = "Likes", gridcolor = "rgba(255,255,255,0.04)", tickformat = ".2s"),
        yaxis = list(title = "Comments", gridcolor = "rgba(255,255,255,0.04)", tickformat = ".2s"),
        legend = list(orientation = "h", y = -0.15)
      )
    })

    output$chart_eng_hist <- plotly::renderPlotly({
      buckets <- c("0-2%", "2-4%", "4-6%", "6-8%", "8-10%", "10%+")
      counts <- c(
        sum(dataset$engagement_rate < 2), sum(dataset$engagement_rate >= 2 & dataset$engagement_rate < 4),
        sum(dataset$engagement_rate >= 4 & dataset$engagement_rate < 6),
        sum(dataset$engagement_rate >= 6 & dataset$engagement_rate < 8),
        sum(dataset$engagement_rate >= 8 & dataset$engagement_rate < 10),
        sum(dataset$engagement_rate >= 10)
      )
      colors <- c("#ef4444", "#f59e0b", "#facc15", "#22c55e", "#2dd4bf", "#7c6af7")

      plotly::plot_ly(x = buckets, y = counts, type = "bar",
                      marker = list(color = colors, line = list(width = 0)),
                      hovertemplate = "%{x}<br>Videos: %{y}<extra></extra>") %>%
        dark_layout(
          xaxis = list(title = "Engagement Rate Range", gridcolor = "transparent",
                       categoryorder = "array", categoryarray = buckets),
          yaxis = list(title = "Number of Videos", gridcolor = "rgba(255,255,255,0.04)", dtick = 1),
          showlegend = FALSE
        )
    })

    # ════════════════════════════════════
    # UPLOAD PATTERNS CHARTS
    # ════════════════════════════════════
    output$chart_best_day <- plotly::renderPlotly({
      day_order <- c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
      day_stats <- aggregate(views ~ upload_day, data = dataset, FUN = mean)
      day_stats$views <- round(day_stats$views)
      all_days <- data.frame(upload_day = day_order)
      day_stats <- merge(all_days, day_stats, by = "upload_day", all.x = TRUE)
      day_stats$views[is.na(day_stats$views)] <- 0
      day_stats <- day_stats[match(day_order, day_stats$upload_day), ]
      max_day <- max(day_stats$views)
      colors <- ifelse(day_stats$views == max_day, "#7c6af7", "rgba(124,106,247,0.25)")

      plotly::plot_ly(day_stats, x = ~factor(upload_day, levels = day_order), y = ~views,
                      type = "bar", marker = list(color = colors, line = list(width = 0)),
                      hovertemplate = "%{x}<br>Avg Views: %{y:,}<extra></extra>") %>%
        dark_layout(
          xaxis = list(gridcolor = "transparent", categoryorder = "array", categoryarray = day_order),
          yaxis = list(gridcolor = "rgba(255,255,255,0.04)", tickformat = ".2s"),
          showlegend = FALSE
        )
    })

    output$chart_views_cat <- plotly::renderPlotly({
      cat_views <- aggregate(views ~ category, data = dataset, FUN = mean)
      cat_views$views <- round(cat_views$views)
      colors <- cat_colors[cat_views$category]

      plotly::plot_ly(cat_views, x = ~category, y = ~views, type = "bar",
                      marker = list(color = colors, line = list(width = 0)),
                      hovertemplate = "%{x}<br>Avg Views: %{y:,}<extra></extra>") %>%
        dark_layout(
          xaxis = list(gridcolor = "transparent"),
          yaxis = list(gridcolor = "rgba(255,255,255,0.04)", tickformat = ".2s"),
          showlegend = FALSE
        )
    })

    # Insight Cards
    output$insight_cards <- renderUI({
      day_order <- c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
      day_stats <- aggregate(views ~ upload_day, data = dataset, FUN = mean)
      best_day_row <- day_stats[which.max(day_stats$views), ]

      cat_eng <- aggregate(engagement_rate ~ category, data = dataset, FUN = mean)
      best_cat_row <- cat_eng[which.max(cat_eng$engagement_rate), ]

      high_vids <- dataset[dataset$performance_tier == "High", ]
      dur_labels <- c("0-5 min", "5-10 min", "10-15 min", "15-20 min", "20-30 min")
      dur_breaks <- c(0, 300, 600, 900, 1200, 1800)
      if (nrow(high_vids) > 0) {
        high_vids$dur_bucket <- cut(high_vids$duration_seconds, breaks = dur_breaks, labels = dur_labels, right = FALSE)
        dur_table <- table(high_vids$dur_bucket)
        optimal_dur <- names(dur_table)[which.max(dur_table)]
        optimal_count <- max(dur_table)
      } else {
        optimal_dur <- "N/A"
        optimal_count <- 0
      }

      fmt <- function(n) {
        if (n >= 1e6) paste0(round(n / 1e6, 1), "M")
        else if (n >= 1e3) paste0(round(n / 1e3, 1), "K")
        else format(round(n), big.mark = ",")
      }

      div(class = "insight-grid",
        div(class = "insight-card",
          div(class = "insight-emoji", HTML("&#128197;")),
          div(class = "insight-label", "Best Upload Day"),
          div(class = "insight-value", best_day_row$upload_day),
          div(class = "insight-sub", paste("Avg", fmt(best_day_row$views), "views"))
        ),
        div(class = "insight-card",
          div(class = "insight-emoji", HTML("&#127942;")),
          div(class = "insight-label", "Best Category"),
          div(class = "insight-value", best_cat_row$category),
          div(class = "insight-sub", paste0("Avg ", round(best_cat_row$engagement_rate, 1), "% engagement"))
        ),
        div(class = "insight-card",
          div(class = "insight-emoji", HTML("&#9201;&#65039;")),
          div(class = "insight-label", "Optimal Video Length"),
          div(class = "insight-value", optimal_dur),
          div(class = "insight-sub", paste(optimal_count, "high performers"))
        )
      )
    })

    # ════════════════════════════════════
    # ML ANALYSIS
    # ════════════════════════════════════
    output$chart_feature_importance <- plotly::renderPlotly({
      imp <- ml_models$rf_importance
      imp <- imp[order(imp$Importance), ]
      plotly::plot_ly(imp, y = ~factor(Feature, levels = Feature), x = ~Importance,
                      type = "bar", orientation = "h",
                      marker = list(color = "#7c6af7", line = list(width = 0)),
                      hovertemplate = "%{y}<br>Importance: %{x:.2f}<extra></extra>") %>%
        dark_layout(
          xaxis = list(title = "Importance Score", gridcolor = "rgba(255,255,255,0.04)"),
          yaxis = list(gridcolor = "transparent", tickfont = list(size = 12)),
          showlegend = FALSE
        )
    })

    output$chart_model_comparison <- plotly::renderPlotly({
      comp <- ml_models$comparison
      colors <- c("#3b82f6", "#22c55e", "#7c6af7")

      plotly::plot_ly(comp, x = ~Model, y = ~Accuracy, type = "bar",
                      marker = list(color = colors, line = list(width = 0)),
                      text = ~paste0(round(Accuracy * 100, 1), "%"),
                      textposition = "outside",
                      textfont = list(color = "#9ca3af", size = 13),
                      hovertemplate = "%{x}<br>Accuracy: %{y:.1%}<extra></extra>") %>%
        dark_layout(
          xaxis = list(gridcolor = "transparent"),
          yaxis = list(title = "Accuracy", gridcolor = "rgba(255,255,255,0.04)",
                       range = c(0, 1.15), tickformat = ".0%"),
          showlegend = FALSE
        )
    })

    output$ml_results_ui <- renderUI({
      comp <- ml_models$comparison
      best_idx <- which.max(comp$Accuracy)

      div(
        div(class = "ml-model-card",
          h3(HTML("&#128201; Model Comparison Results")),
          tags$table(class = "ml-comparison-table",
            tags$thead(tags$tr(
              tags$th("Model"), tags$th("Type"), tags$th("Accuracy"),
              tags$th("RMSE / Error Rate"), tags$th("Status")
            )),
            tags$tbody(
              lapply(1:nrow(comp), function(i) {
                is_best <- i == best_idx
                tags$tr(
                  tags$td(if (is_best) tags$span(class = "ml-best", comp$Model[i]) else comp$Model[i]),
                  tags$td(comp$Type[i]),
                  tags$td(class = if (is_best) "ml-best" else "", paste0(round(comp$Accuracy[i] * 100, 1), "%")),
                  tags$td(round(comp$Error[i], 4)),
                  tags$td(if (is_best) HTML("&#127942; Best Model") else HTML("&#9989; Trained"))
                )
              })
            )
          )
        ),
        div(class = "chart-row",
          div(class = "ml-model-card",
            h3(HTML("&#128640; Linear Regression")),
            p(style = "color: var(--text-secondary); margin-bottom: 12px;",
              "Predicts engagement rate from video metrics using ordinary least squares regression."),
            div(class = "ml-metric",
              tags$span(class = "ml-metric-label", "R\u00b2 Score: "),
              tags$span(class = "ml-metric-value", round(ml_models$lr_r2, 4))
            ),
            div(class = "ml-metric",
              tags$span(class = "ml-metric-label", "RMSE: "),
              tags$span(class = "ml-metric-value", round(ml_models$lr_rmse, 4))
            )
          ),
          div(class = "ml-model-card",
            h3(HTML("&#127794; Decision Tree + Random Forest")),
            p(style = "color: var(--text-secondary); margin-bottom: 12px;",
              "Classifies videos into High, Moderate, or Low performance tiers."),
            div(class = "ml-metric",
              tags$span(class = "ml-metric-label", "DT Accuracy: "),
              tags$span(class = "ml-metric-value", paste0(round(ml_models$dt_accuracy * 100, 1), "%"))
            ),
            div(class = "ml-metric",
              tags$span(class = "ml-metric-label", "RF Accuracy: "),
              tags$span(class = "ml-metric-value", paste0(round(ml_models$rf_accuracy * 100, 1), "%"))
            )
          )
        )
      )
    })

    # ════════════════════════════════════
    # FORCE RENDERING FOR HIDDEN UI TABS
    # ════════════════════════════════════
    outputs_to_keep_alive <- c(
      "kpi_total_videos", "kpi_total_views", "kpi_avg_engagement", "kpi_top_performer",
      "chart_top_videos", "chart_tier_donut", "chart_scatter", "chart_monthly",
      "video_table", "chart_eng_category", "chart_likes_comments", "chart_eng_hist",
      "chart_best_day", "chart_views_cat", "insight_cards",
      "chart_feature_importance", "chart_model_comparison", "ml_results_ui"
    )
    for (id in outputs_to_keep_alive) {
      outputOptions(output, id, suspendWhenHidden = FALSE)
    }

  }
}
