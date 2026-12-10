## ---- test-betaLB-lb-input-check
lapply(
  X = 1,
  FUN = function(i, text) {
    testthat::skip_on_cran()
    testthat::test_that(
      desc = paste(text, "rejects fits the likelihood cannot use"),
      code = {
        df <- data.frame(
          y = c(2.1, 3.4, 1.9, 4.2, 5.1, 3.3, 2.8, 4.9),
          x1 = 1:8,
          x2 = c(2.2, 1.1, 3.5, 2.9, 4.4, 3.8, 5.6, 4.1)
        )
        df$x3 <- 2 * df$x1
        df$yl <- df$y > 3
        x_mat <- cbind(
          a = df$x1,
          a = df$x2
        )
        cases <- list(
          list(
            fit = stats::lm(
              formula = cbind(y, x2) ~ x1,
              data = df
            ),
            regexp = "scalar-response"
          ),
          list(
            fit = stats::lm(
              formula = y ~ x1 + x2,
              data = df,
              model = FALSE
            ),
            regexp = "model = TRUE"
          ),
          list(
            fit = stats::lm(formula = df$y ~ x_mat),
            regexp = "distinct"
          ),
          list(
            fit = stats::lm(
              formula = yl ~ x1 + x2,
              data = df
            ),
            regexp = "finite and numeric"
          ),
          list(
            fit = stats::lm(
              formula = y ~ x1 + x3,
              data = df
            ),
            regexp = "full column rank"
          ),
          list(
            fit = stats::lm(
              formula = y ~ 1,
              data = df
            ),
            regexp = "at least one predictor"
          )
        )
        for (case in cases) {
          testthat::expect_error(
            object = betaLB:::.CheckLBInput(object = case$fit),
            regexp = case$regexp
          )
        }
      }
    )
  },
  text = "test-betaLB-lb-input-check"
)
