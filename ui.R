library(shiny)

shinyUI(fluidPage(
  titlePanel("Stock Anomaly Detection"),
  sidebarLayout(
    sidebarPanel(
      textInput("ticker", "Ticker symbol:", value = "META"),
      dateRangeInput("dates", "Date range:",
                     start = Sys.Date() - 365, end = Sys.Date()),
      sliderInput("alpha", "Significance level (alpha):",
                  min = 0.001, max = 0.2, value = 0.01, step = 0.001),
      actionButton("go", "Run", class = "btn-primary"),
      hr(),
      helpText("Fits ARIMA to log prices and flags days whose residual is extreme."),
      helpText("Lower alpha = fewer anomalies."),
      downloadButton("dl", "Download anomalies (CSV)")
    ),
    mainPanel(
      uiOutput("msg"),
      tabsetPanel(
        tabPanel("Anomaly plot", plotOutput("main", height = 500)),
        tabPanel("Details",
                 uiOutput("pick"),
                 plotOutput("detail", height = 450)),
        tabPanel("Table", tableOutput("tbl"))
      )
    )
  )
))
