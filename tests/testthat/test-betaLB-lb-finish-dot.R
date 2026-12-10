## ---- test-betaLB-lb-finish-dot
lapply(
  X = 1,
  FUN = function(i, text) {
    testthat::skip_on_cran()
    testthat::test_that(
      desc = paste(text, "puts the lower bound at zero for a null effect"),
      code = {
        set.seed(seed = 42)
        n <- 60
        x1 <- stats::rnorm(n = n)
        x2 <- stats::rnorm(n = n)
        y <- 0.5 * x1 + stats::rnorm(n = n)
        out <- betaLB::PCorLB(
          object = betaLB::BetaLB(
            object = stats::lm(formula = y ~ x1 + x2),
            alpha = 0.05
          ),
          alpha = 0.05
        )
        row <- out$intervals[out$intervals$effect == "x2", ]
        testthat::expect_identical(
          object = row$lower,
          expected = 0
        )
        testthat::expect_identical(
          object = row$lower_status,
          expected = "boundary_zero"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "marks bounds it cannot use"),
      code = {
        d <- betaLB:::.LBData(
          object = stats::lm(
            formula = QUALITY ~ NARTIC + PCTGRT,
            data = betaLB::nas1982
          )
        )
        endpoint <- function(bound, status) {
          list(
            bound = bound,
            status = status,
            lr = NA_real_,
            constraint = NA_real_,
            stationarity = NA_real_,
            evaluations = 0L,
            iterations = 0L,
            retries = 0L,
            backend = "cpp"
          )
        }
        # a scalar squared target whose solver gave no finite bound
        out <- betaLB:::.LBFinish(
          endpoints = list(
            endpoint(
              bound = NA_real_,
              status = "ok"
            ),
            endpoint(
              bound = 0.3,
              status = "boundary_zero"
            )
          ),
          data = d,
          target = list(
            family = "pr",
            index = 1L,
            image = "square"
          ),
          request = NULL
        )
        testthat::expect_true(
          object = is.na(x = out$lower) && is.na(x = out$upper)
        )
        testthat::expect_identical(
          object = vapply(
            X = out$endpoints,
            FUN = function(x) {
              x$status
            },
            FUN.VALUE = character(length = 1)
          ),
          expected = rep(
            x = "verification_failed",
            times = 2
          )
        )
        # an R-squared bound outside [0, 1)
        out <- betaLB:::.LBFinish(
          endpoints = list(
            endpoint(
              bound = 0.2,
              status = "ok"
            ),
            endpoint(
              bound = 1.5,
              status = "ok"
            )
          ),
          data = d,
          target = list(
            family = "rsq",
            index = 1:2,
            image = "square"
          ),
          request = NULL
        )
        testthat::expect_equal(
          object = out$lower,
          expected = 0.2
        )
        testthat::expect_true(
          object = is.na(x = out$upper)
        )
        testthat::expect_identical(
          object = out$endpoints[[2L]]$status,
          expected = "invalid_effect_bound"
        )
      }
    )
  },
  text = "test-betaLB-lb-finish-dot"
)
