# ═══════════════════════════════════════════════════
# ViewAnalytiR — Landing Page UI
# ═══════════════════════════════════════════════════

landing_page_ui <- function() {
  div(id = "view-landing",

    # ── NAVIGATION ──
    tags$nav(id = "landing-nav", class = "landing-navbar",
      div(class = "nav-container",
        tags$a(class = "nav-logo", href = "#hero-section",
          tags$span(class = "logo-icon", HTML("&#9654;")),
          "ViewAnalytiR"
        ),
        tags$ul(class = "nav-links-list",
          tags$li(tags$a(class = "nav-link-item active", href = "#hero-section", "Home")),
          tags$li(tags$a(class = "nav-link-item", href = "#abstract-section", "Abstract")),
          tags$li(tags$a(class = "nav-link-item", href = "#objective-section", "Objective")),
          tags$li(tags$a(class = "nav-link-item", href = "#architecture-section", "Architecture")),
          tags$li(tags$a(class = "nav-link-item", href = "#methodology-section", "Methodology")),
          tags$li(tags$a(class = "nav-link-item", href = "#modules-section", "Modules")),
          tags$li(tags$a(class = "nav-link-item", href = "#techstack-section", "Tech Stack")),
          tags$li(tags$a(class = "nav-link-item", href = "#team-section", "Team")),
          tags$li(tags$button(class = "nav-link-item dashboard-btn",
                              onclick = "switchToView('dashboard')", HTML("Dashboard &rarr;")))
        )
      )
    ),

    # ── HERO ──
    tags$section(id = "hero-section", class = "hero-section",
      div(class = "hero-bg-effects",
        div(class = "orb orb-1"), div(class = "orb orb-2"), div(class = "orb orb-3"),
        div(class = "grid-pattern")
      ),
      div(class = "hero-content animate-on-scroll",
        div(class = "hero-badges",
          tags$span(class = "badge badge-course", "AGI1252 — Fundamentals of Data Science"),
          tags$span(class = "badge badge-dept", "Department of AI & Data Science"),
          tags$span(class = "badge badge-date", "March 2026")
        ),
        h1(class = "hero-title",
          tags$span(class = "title-accent", "View"),
          tags$span(class = "title-main", "AnalytiR")
        ),
        p(class = "hero-subtitle", "YouTube Video Performance Analyzer"),
        p(class = "hero-tagline", "Data-driven insights for YouTube content creators using R"),

        div(class = "hero-team",
          div(class = "team-label", "Developed by"),
          div(class = "team-names",
            tags$span("Janani P"), tags$span(class = "dot-sep", "\u00b7"),
            tags$span("Nivetha"), tags$span(class = "dot-sep", "\u00b7"),
            tags$span("Shanmugam"), tags$span(class = "dot-sep", "\u00b7"),
            tags$span("Vignesh")
          ),
          div(class = "guide-label", "Under the guidance of ", tags$strong("Mrs. Bharathi M.E"))
        ),

        div(class = "hero-stats",
          div(class = "stat-card", tags$span(class = "stat-number", "4"), tags$span(class = "stat-label", "Modules")),
          div(class = "stat-card", tags$span(class = "stat-number", "3"), tags$span(class = "stat-label", "ML Algorithms")),
          div(class = "stat-card", tags$span(class = "stat-number", "5"), tags$span(class = "stat-label", "Metrics Analyzed")),
          div(class = "stat-card", tags$span(class = "stat-icon", HTML("&#128202;")), tags$span(class = "stat-label", "R + Shiny Stack"))
        ),

        tags$button(class = "scroll-cta", onclick = "switchToView('dashboard')",
          tags$span("Launch Dashboard"),
          HTML('<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M5 12h14M12 5l7 7-7 7"/></svg>')
        )
      )
    ),

    # ── ABSTRACT ──
    tags$section(id = "abstract-section", class = "landing-section alt-bg",
      div(class = "section-inner",
        div(class = "section-header animate-on-scroll",
          tags$span(class = "section-icon", HTML("&#128196;")),
          h2(class = "section-title", "Abstract"),
          div(class = "section-divider")
        ),
        div(class = "abstract-card animate-on-scroll",
          div(class = "abstract-decoration"),
          p(HTML('YouTube is one of the largest video-sharing platforms in the world, generating massive amounts of user engagement data daily. This project, <strong>ViewAnalytiR</strong>, analyzes video performance based on key metrics such as <em>views, likes, comments, watch time,</em> and <em>engagement rate</em> using the R programming language.')),
          p(HTML('The system applies comprehensive <strong>data preprocessing</strong>, <strong>statistical analysis</strong>, and <strong>machine learning</strong> techniques &mdash; including Linear Regression, Decision Trees, and Random Forest &mdash; to classify and predict video success. Visualizations are powered by <strong>ggplot2</strong> and <strong>Shiny</strong> dashboards, enabling interactive exploration of trends and patterns.')),
          p(HTML('By combining multi-metric analysis with intelligent classification models, ViewAnalytiR helps content creators understand audience behavior and optimize their content strategies through actionable, <strong>data-driven insights</strong>.'))
        )
      )
    ),

    # ── RESEARCH OBJECTIVE ──
    tags$section(id = "objective-section", class = "landing-section",
      div(class = "section-inner",
        div(class = "section-header animate-on-scroll",
          tags$span(class = "section-icon", HTML("&#127919;")),
          h2(class = "section-title", "Research Objective"),
          div(class = "section-divider")
        ),
        div(class = "objective-callout animate-on-scroll",
          div(class = "callout-glow"),
          div(class = "callout-icon",
            HTML('<svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#7c6af7" stroke-width="2"><circle cx="12" cy="12" r="10"/><circle cx="12" cy="12" r="6"/><circle cx="12" cy="12" r="2"/></svg>')
          ),
          div(class = "callout-content",
            h3("Primary Objective"),
            p(HTML('To design and develop a comprehensive <strong>YouTube Video Performance Analysis System</strong> using R that collects, preprocesses, and analyzes video metrics &mdash; including views, likes, comments, watch time, and engagement rate &mdash; through statistical techniques and machine learning models (Linear Regression, Decision Trees, Random Forest). The system identifies key factors contributing to video success and classifies videos as <em>High</em>, <em>Moderate</em>, or <em>Low</em> performing, presenting insights through interactive <strong>Shiny dashboards</strong> and ggplot2 visualizations to empower content creators with data-driven strategies.'))
          )
        )
      )
    ),

    # ── SYSTEM ARCHITECTURE ──
    tags$section(id = "architecture-section", class = "landing-section alt-bg",
      div(class = "section-inner",
        div(class = "section-header animate-on-scroll",
          tags$span(class = "section-icon", HTML("&#127959;&#65039;")),
          h2(class = "section-title", "System Architecture"),
          div(class = "section-divider")
        ),
        div(class = "architecture-flow animate-on-scroll",
          arch_node("1", HTML("&#128229;"), "Data Input", "YouTube API / CSV"),
          arch_arrow(),
          arch_node("2", HTML("&#128225;"), "Data Collection", "Metadata Extraction"),
          arch_arrow(),
          arch_node("3", HTML("&#128295;"), "Preprocessing", "Cleaning & Normalization"),
          arch_arrow(),
          arch_node("4", HTML("&#128202;"), "Performance Analysis", "ML Classification"),
          arch_arrow(),
          arch_node("5", HTML("&#128269;"), "Engagement Detection", "Pattern Analysis"),
          arch_arrow(),
          arch_node("6", HTML("&#128200;"), "Dashboard", "Shiny + ggplot2"),
          arch_arrow(),
          div(class = "arch-node arch-node-final",
            div(class = "arch-icon", HTML("&#128161;")),
            div(class = "arch-label", "Insights Output"),
            div(class = "arch-sub", "Actionable Reports")
          )
        )
      )
    ),

    # ── METHODOLOGY ──
    tags$section(id = "methodology-section", class = "landing-section",
      div(class = "section-inner",
        div(class = "section-header animate-on-scroll",
          tags$span(class = "section-icon", HTML("&#128300;")),
          h2(class = "section-title", "Research Methodology"),
          div(class = "section-divider")
        ),
        div(class = "pillars-grid animate-on-scroll",
          pillar_card(HTML('<svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="#2dd4bf" stroke-width="2"><rect x="3" y="3" width="18" height="18" rx="2"/><line x1="3" y1="9" x2="21" y2="9"/><line x1="9" y1="21" x2="9" y2="9"/></svg>'),
            "Multi-Metric Video Performance Analysis",
            "Comprehensive evaluation of video success through views, likes, comments, watch time, and computed engagement rates."),
          pillar_card(HTML('<svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="#7c6af7" stroke-width="2"><path d="M12 2L2 7l10 5 10-5-10-5z"/><path d="M2 17l10 5 10-5"/><path d="M2 12l10 5 10-5"/></svg>'),
            "Machine Learning Based Prediction",
            "Employs Linear Regression, Decision Trees, and Random Forest models to predict and classify video performance."),
          pillar_card(HTML('<svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="#f472b6" stroke-width="2"><path d="M21 16V8a2 2 0 00-1-1.73l-7-4a2 2 0 00-2 0l-7 4A2 2 0 002 8v8a2 2 0 001 1.73l7 4a2 2 0 002 0l7-4A2 2 0 0022 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/></svg>'),
            "Engagement Pattern Identification",
            "Detects behavioral viewing patterns by analyzing correlations between title semantics, video duration, and upload timing.")
        ),
        div(class = "steps-heading animate-on-scroll", h3("Methodology Steps")),
        div(class = "timeline animate-on-scroll",
          div(class = "timeline-line"),
          timeline_step("01", "Multi-Metric Video Data Analysis", "Collect and analyze views, likes, comments, watch time, and engagement rate."),
          timeline_step("02", "Data Preprocessing & Cleaning", "Handle missing values, normalize features, format date/time fields."),
          timeline_step("03", "ML-Based Performance Analysis", "Train Linear Regression, Decision Trees, and Random Forest models."),
          timeline_step("04", "Engagement Pattern Identification", "Discover viewer behavior patterns and analyze content factors."),
          timeline_step("05", "Visualization & Insight Generation", "Build interactive Shiny dashboards with plotly and ggplot2 charts.")
        )
      )
    ),

    # ── MODULES ──
    tags$section(id = "modules-section", class = "landing-section alt-bg",
      div(class = "section-inner",
        div(class = "section-header animate-on-scroll",
          tags$span(class = "section-icon", HTML("&#129513;")),
          h2(class = "section-title", "Core Modules"),
          div(class = "section-divider")
        ),
        div(class = "modules-grid animate-on-scroll",
          module_card("01", "#2dd4bf", "YouTube Data Collection & Integration",
            c("Collects video title, views, likes, comments, upload date", "Integrates datasets via YouTube API or CSV files",
              "Performs data cleaning and preprocessing", "Converts raw data to structured R datasets")),
          module_card("02", "#7c6af7", "Video Performance Analysis",
            c("Calculates engagement rate, like-to-view ratio", "Applies statistical analysis techniques",
              "Trains ML algorithms on historical data", "Classifies videos: High / Moderate / Low")),
          module_card("03", "#f472b6", "Engagement Pattern Detection",
            c("Identifies patterns in likes, comments, and shares", "Detects factors influencing interaction",
              "Analyzes title, duration, and upload time impact", "Generates content strategy insights")),
          module_card("04", "#facc15", "Visualization & Insight Generation",
            c("Powered by ggplot2, plotly, and Shiny dashboards", "Interactive charts with filters and drilldowns",
              "Performance trend visualization over time", "Insight export and reporting capabilities"))
        )
      )
    ),

    # ── TECH STACK ──
    tags$section(id = "techstack-section", class = "landing-section",
      div(class = "section-inner",
        div(class = "section-header animate-on-scroll",
          tags$span(class = "section-icon", HTML("&#9881;&#65039;")),
          h2(class = "section-title", "Tech Stack"),
          div(class = "section-divider")
        ),
        div(class = "tech-grid animate-on-scroll",
          tech_badge(HTML("&#128202;"), "R Programming"),
          tech_badge(HTML("&#128200;"), "ggplot2"),
          tech_badge(HTML("&#128201;"), "plotly"),
          tech_badge(HTML("&#128421;&#65039;"), "Shiny"),
          tech_badge(HTML("&#129302;"), "caret"),
          tech_badge(HTML("&#127794;"), "randomForest"),
          tech_badge(HTML("&#127807;"), "rpart"),
          tech_badge(HTML("&#129529;"), "tidyverse / dplyr"),
          tech_badge(HTML("&#9654;&#65039;"), "YouTube API / CSV")
        )
      )
    ),

    # ── TEAM ──
    tags$section(id = "team-section", class = "landing-section alt-bg",
      div(class = "section-inner",
        div(class = "section-header animate-on-scroll",
          tags$span(class = "section-icon", HTML("&#128101;")),
          h2(class = "section-title", "Team Members"),
          div(class = "section-divider")
        ),
        div(class = "team-grid animate-on-scroll",
          member_card("JS", "#7c6af7", "Janani P"),
          member_card("SK", "#2dd4bf", "Nivetha"),
          member_card("SS", "#f472b6", "Shanmugam"),
          member_card("PR", "#facc15", "Vignesh")
        ),
        div(class = "guide-card animate-on-scroll",
          div(class = "guide-avatar", "BM"),
          div(class = "guide-info",
            tags$span(class = "guide-tag", "Project Guide"),
            h4(class = "guide-name", "Mrs. Bharathi M.E"),
            p(class = "guide-dept", "Department of AI & Data Science")
          )
        )
      )
    ),

    # ── FOOTER ──
    tags$footer(class = "landing-footer",
      div(class = "footer-inner",
        div(class = "footer-brand",
          tags$span(class = "footer-logo", HTML("&#9654; ViewAnalytiR")),
          p("YouTube Video Performance Analyzer")
        ),
        div(class = "footer-info",
          p(HTML("<strong>AGI1252</strong> &mdash; Fundamentals of Data Science using R")),
          p(HTML("Department of AI &amp; Data Science &middot; 2025 &ndash; 2026")),
          p(HTML("Guided by <strong>Mrs. Bharathi M.E</strong>"))
        ),
        div(class = "footer-bottom",
          p(HTML("&copy; 2026 ViewAnalytiR. Academic Project."))
        )
      )
    )
  )
}


# ── Helper functions for reusable landing page components ──

arch_node <- function(step, icon, label, sub) {
  div(class = "arch-node", `data-step` = step,
    div(class = "arch-icon", icon),
    div(class = "arch-label", label),
    div(class = "arch-sub", sub)
  )
}

arch_arrow <- function() {
  div(class = "arch-arrow",
    HTML('<svg viewBox="0 0 40 24" class="arrow-svg"><path d="M0 12 L30 12 M24 6 L30 12 L24 18" stroke="#7c6af7" stroke-width="2" fill="none"/></svg>')
  )
}

pillar_card <- function(icon_svg, title, desc) {
  div(class = "pillar-card",
    div(class = "pillar-icon-wrap", icon_svg),
    h3(class = "pillar-title", title),
    p(class = "pillar-desc", desc)
  )
}

timeline_step <- function(num, title, desc) {
  div(class = "timeline-step",
    div(class = "step-number", num),
    div(class = "step-content", h4(title), p(desc))
  )
}

module_card <- function(num, color, title, features) {
  div(class = "module-card",
    div(class = "module-number", num),
    div(class = "module-icon-wrap",
      HTML(sprintf('<svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="%s" stroke-width="2"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/><line x1="3" y1="20" x2="21" y2="20"/></svg>', color))
    ),
    h3(class = "module-title", title),
    tags$ul(class = "module-features",
      lapply(features, function(f) tags$li(f))
    )
  )
}

tech_badge <- function(icon, label) {
  div(class = "tech-badge", tags$span(class = "tech-icon", icon), label)
}

member_card <- function(initials, color, name) {
  div(class = "member-card",
    div(class = "member-avatar", style = sprintf("background: linear-gradient(135deg, %s, %s88);", color, color), initials),
    h4(class = "member-name", name),
    p(class = "member-roll", "Team Member")
  )
}
