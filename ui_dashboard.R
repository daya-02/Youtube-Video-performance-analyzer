# ═══════════════════════════════════════════════════
# ViewAnalytiR — Dashboard UI
# ═══════════════════════════════════════════════════

dashboard_page_ui <- function() {
  div(id = "view-dashboard", style = "display:none;",

    # ── SIDEBAR ──
    tags$aside(class = "dash-sidebar",
      div(class = "sidebar-brand",
        div(class = "sidebar-logo", onclick = "switchToView('landing')",
          div(class = "logo-play", HTML("&#9654;")),
          div(class = "logo-text", HTML("View<span>AnalytiR</span>"))
        )
      ),
      tags$nav(class = "sidebar-nav",
        sidebar_nav_btn("dashboard", TRUE, '<svg viewBox="0 0 24 24"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/></svg>', "Dashboard"),
        sidebar_nav_btn("videos", FALSE, '<svg viewBox="0 0 24 24"><polygon points="23 7 16 12 23 17 23 7"/><rect x="1" y="5" width="15" height="14" rx="2" ry="2"/></svg>', "Videos"),
        sidebar_nav_btn("engagement", FALSE, '<svg viewBox="0 0 24 24"><path d="M22 12h-4l-3 9L9 3l-3 9H2"/></svg>', "Engagement"),
        sidebar_nav_btn("patterns", FALSE, '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>', "Upload Patterns"),
        sidebar_nav_btn("mlanalysis", FALSE, '<svg viewBox="0 0 24 24"><path d="M12 2L2 7l10 5 10-5-10-5z"/><path d="M2 17l10 5 10-5"/><path d="M2 12l10 5 10-5"/></svg>', "ML Analysis")
      ),
      div(class = "sidebar-footer",
        p(HTML("Batch 04 &middot; AGI1252<br>Dept. of AI &amp; Data Science"))
      )
    ),

    # ── MAIN CONTENT ──
    tags$main(class = "dash-main",

      # ════ PAGE 1: DASHBOARD OVERVIEW ════
      div(id = "page-dashboard", class = "dash-page active",
        div(class = "page-header",
          h1(HTML("&#128202; Dashboard Overview")),
          p("Real-time YouTube video performance metrics and insights")
        ),
        div(class = "kpi-grid",
          kpi_card("purple", HTML("&#127916;"), "Total Videos", uiOutput("kpi_total_videos")),
          kpi_card("green", HTML("&#128065;&#65039;"), "Total Views", uiOutput("kpi_total_views")),
          kpi_card("amber", HTML("&#9889;"), "Avg Engagement Rate", uiOutput("kpi_avg_engagement")),
          kpi_card("blue", HTML("&#127942;"), "Top Performer", uiOutput("kpi_top_performer"))
        ),
        div(class = "chart-row",
          div(class = "chart-card",
            h3(class = "chart-title", "Top 10 Videos by Views"),
            plotly::plotlyOutput("chart_top_videos", height = "400px")
          ),
          div(class = "chart-card",
            h3(class = "chart-title", "Performance Tier Distribution"),
            plotly::plotlyOutput("chart_tier_donut", height = "400px")
          )
        ),
        div(class = "chart-row",
          div(class = "chart-card",
            h3(class = "chart-title", "Views vs Engagement Rate"),
            plotly::plotlyOutput("chart_scatter", height = "400px")
          ),
          div(class = "chart-card",
            h3(class = "chart-title", "Monthly Views Trend"),
            plotly::plotlyOutput("chart_monthly", height = "400px")
          )
        )
      ),

      # ════ PAGE 2: VIDEOS TABLE ════
      div(id = "page-videos", class = "dash-page",
        div(class = "page-header",
          h1(HTML("&#127916; Video Database")),
          p("Browse, search, and filter all analyzed videos")
        ),
        div(class = "filters-bar",
          div(style = "flex:1; min-width:200px;",
            textInput("search_input", label = NULL, placeholder = "Search video titles...")
          ),
          div(style = "min-width:150px;",
            selectInput("filter_category", label = NULL,
              choices = c("All Categories" = "All", "Tech", "Education", "Cooking", "Fitness", "Vlog", "Gaming"))
          ),
          div(style = "min-width:130px;",
            selectInput("filter_tier", label = NULL,
              choices = c("All Tiers" = "All", "High", "Moderate", "Low"))
          )
        ),
        DT::DTOutput("video_table")
      ),

      # ════ PAGE 3: ENGAGEMENT ANALYSIS ════
      div(id = "page-engagement", class = "dash-page",
        div(class = "page-header",
          h1(HTML("&#9889; Engagement Analysis")),
          p("Deep dive into audience interaction patterns")
        ),
        div(class = "chart-row",
          div(class = "chart-card",
            h3(class = "chart-title", "Avg Engagement Rate by Category"),
            plotly::plotlyOutput("chart_eng_category", height = "400px")
          ),
          div(class = "chart-card",
            h3(class = "chart-title", "Likes vs Comments Relationship"),
            plotly::plotlyOutput("chart_likes_comments", height = "400px")
          )
        ),
        div(class = "chart-row",
          div(class = "chart-card full-width",
            h3(class = "chart-title", "Engagement Rate Distribution"),
            plotly::plotlyOutput("chart_eng_hist", height = "320px")
          )
        )
      ),

      # ════ PAGE 4: UPLOAD PATTERNS ════
      div(id = "page-patterns", class = "dash-page",
        div(class = "page-header",
          h1(HTML("&#128197; Upload Patterns")),
          p("Discover the best times and categories for video success")
        ),
        div(class = "chart-row",
          div(class = "chart-card",
            h3(class = "chart-title", "Best Day to Upload"),
            plotly::plotlyOutput("chart_best_day", height = "400px")
          ),
          div(class = "chart-card",
            h3(class = "chart-title", "Average Views by Category"),
            plotly::plotlyOutput("chart_views_cat", height = "400px")
          )
        ),
        uiOutput("insight_cards")
      ),

      # ════ PAGE 5: ML ANALYSIS ════
      div(id = "page-mlanalysis", class = "dash-page",
        div(class = "page-header",
          h1(HTML("&#129302; Machine Learning Analysis")),
          p("Performance prediction using Linear Regression, Decision Trees, and Random Forest")
        ),
        div(class = "chart-row",
          div(class = "chart-card",
            h3(class = "chart-title", "Feature Importance (Random Forest)"),
            plotly::plotlyOutput("chart_feature_importance", height = "380px")
          ),
          div(class = "chart-card",
            h3(class = "chart-title", "Model Accuracy Comparison"),
            plotly::plotlyOutput("chart_model_comparison", height = "380px")
          )
        ),
        uiOutput("ml_results_ui")
      )
    )
  )
}


# ── Helper functions ──

sidebar_nav_btn <- function(page, is_active, svg_icon, label) {
  tags$button(
    class = paste("sidebar-nav-item", if (is_active) "active" else ""),
    `data-page` = page,
    onclick = sprintf("switchDashPage('%s')", page),
    HTML(svg_icon), label
  )
}

kpi_card <- function(color_class, icon, label, value_output) {
  div(class = "kpi-card",
    div(class = "kpi-top",
      div(class = paste("kpi-icon", color_class), icon),
      tags$span(class = "kpi-label", label)
    ),
    div(class = "kpi-value", value_output)
  )
}
