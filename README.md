# Time-Series Stock Anomaly Detection

A Shiny app that flags unusual daily stock price moves by fitting an ARIMA model and scoring its residuals.

## How it works

1. Daily adjusted close prices are downloaded from Yahoo Finance with `quantmod`.
2. Prices are log-transformed to stabilize variance.
3. `forecast::auto.arima` selects and fits the best ARIMA model by information criterion.
4. Residuals are scaled with the median absolute deviation (MAD), so large jumps do not inflate the scale.
5. A day is flagged when its absolute score exceeds `qnorm(1 - alpha / 2)`. Lower alpha means fewer anomalies.

## Features

- Any ticker available on Yahoo Finance, with a custom date range (at least 30 trading days).
- Adjustable significance level (alpha).
- Anomaly plot, a details view with a two-month window around each flagged date, and a results table.
- CSV download of the flagged days.

## Run locally

```r
install.packages(c("shiny", "quantmod", "forecast", "ggplot2"))
shiny::runApp()
```

Run the command from the repository folder.

## Example cases

- Apple (AAPL), 2013-05-06 to 2013-11-14: third-quarter results after the iPhone 5 release.
- Goldman Sachs (GS), 2008-01 to 2009-01: the worst of the recession.
- S&P 500 (^GSPC), 2016-05-10 to 2016-12-30: right after the November election.

Note: Facebook's ticker is now META. Index tickers use Yahoo's format, for example `^GSPC`.

## Disclaimer

This is an educational tool, not financial advice. Statistical anomalies are not trading signals.

## License

MIT. See [LICENSE](LICENSE).
