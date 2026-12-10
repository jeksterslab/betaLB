## ---- test-betaLB-lb-effect-dot
lapply(
  X = 1,
  FUN = function(i, text) {
    testthat::skip_on_cran()
    testthat::test_that(
      desc = paste(text, "stops at nearly collinear predictor blocks"),
      code = {
        # Where the predictor block or its conditional correlation rounds to
        # singular depends on the machine: assert a value or a clean stop.
        eps <- .Machine$double.eps
        for (scale in c(1, 3, 1e3)) {
          for (i in 0:8) {
            for (j in 0:16) {
              sigma <- diag(x = 3)
              sigma[1L, 2:3] <- sigma[2:3, 1L] <- 0.3
              sigma[2L, 2L] <- scale
              sigma[2L, 3L] <- sigma[3L, 2L] <- scale * (1 + i * eps)
              sigma[3L, 3L] <- scale * (1 + j * eps)
              out <- tryCatch(
                expr = betaLB:::.LBEffect(
                  sigma = sigma,
                  target = list(
                    family = "block_f",
                    index = 1:2
                  )
                ),
                error = function(e) {
                  conditionMessage(c = e)
                }
              )
              if (is.character(x = out)) {
                testthat::expect_match(
                  object = out,
                  regexp = "numerically singular|not positive"
                )
              } else {
                testthat::expect_true(
                  object = all(x = is.finite(x = out$value))
                )
              }
            }
          }
        }
      }
    )
  },
  text = "test-betaLB-lb-effect-dot"
)
