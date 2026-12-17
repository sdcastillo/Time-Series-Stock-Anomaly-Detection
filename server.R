library(shiny)
library(quantmod)
library(forecast)
library(ggplot2)

shinyServer(function(input, output, session) {

  result <- eventReactive(input$go, ignoreNULL = FALSE, {
    tk <- toupper(trimws(input$ticker))
    validate(need(nzchar(tk), "Enter a ticker."))
    xt <- tryCatch(
      suppressWarnings(getSymbols(tk, src = "yahoo", auto.assign = FALSE,
                                  from = input$dates[1], to = input$dates[2])),
      error = function(e) NULL)
    validate(need(!is.null(xt) && nrow(xt) > 30,
                  paste("No usable data for", tk, "- need at least 30 trading days.")))
    df <- data.frame(date = index(xt),
                     close = as.numeric(Ad(xt)),
                     volume = as.numeric(Vo(xt)))
    df <- df[is.finite(df$close) & df$close > 0, ]
    fit <- auto.arima(log(df$close))
    res <- as.numeric(residuals(fit))
    df$z <- (res - median(res)) / (1.4826 * mad(res, constant = 1))
    df$anomaly <- abs(df$z) > qnorm(1 - input$alpha / 2)
    list(df = df, ticker = tk, order = arimaorder(fit))
  })

  output$msg <- renderUI({
    r <- result()
    helpText(sprintf("%s: ARIMA(%s), %d anomalies in %d days.",
                     r$ticker, paste(r$order[1:3], collapse = ","),
                     sum(r$df$anomaly), nrow(r$df)))
  })

  output$main <- renderPlot({
    r <- result(); df <- r$df
    ggplot(df, aes(date, close)) +
      geom_line(color = "grey30") +
      geom_point(data = df[df$anomaly, ], color = "red", size = 3) +
      labs(title = paste(r$ticker, "adjusted close"), x = NULL, y = "Price") +
      theme_minimal(base_size = 14)
  })

  output$pick <- renderUI({
    df <- result()$df
    d <- df$date[df$anomaly]
    validate(need(length(d) > 0, "No anomalies at this sensitivity."))
    selectInput("sel", "Anomaly date:", choices = as.character(d))
  })

  output$detail <- renderPlot({
    req(input$sel)
    df <- result()$df; d <- as.Date(input$sel)
    w <- df[df$date >= d - 60 & df$date <= d + 60, ]
    ggplot(w, aes(date, close)) +
      geom_line() +
      geom_vline(xintercept = d, color = "red", linetype = "dashed") +
      labs(title = paste("Window around", d), x = NULL, y = "Price") +
      theme_minimal(base_size = 14)
  })

  anomalies <- reactive({
    df <- result()$df
    out <- df[df$anomaly, c("date", "close", "volume", "z")]
    out$date <- as.character(out$date)
    out
  })

  output$tbl <- renderTable(anomalies())

  output$dl <- downloadHandler(
    filename = function() paste0(result()$ticker, "_anomalies.csv"),
    content = function(f) write.csv(anomalies(), f, row.names = FALSE))
})
