## ---- test-betaLB-lb-targets-dot
lapply(
  X = 1,
  FUN = function(i, text) {
    testthat::skip_on_cran()
    testthat::test_that(
      desc = paste(text, "guards against empty and duplicate targets"),
      code = {
        args <- list(
          std_y = TRUE,
          std_x = TRUE,
          blocks = list()
        )
        args$effects <- "diffbeta"
        testthat::expect_error(
          object = betaLB:::.LBTargets(
            data = list(
              p = 1L,
              xnames = "x"
            ),
            args = args
          ),
          regexp = "at least two predictors"
        )
        args$effects <- c("rsq", "rsq")
        testthat::expect_error(
          object = betaLB:::.LBTargets(
            data = list(
              p = 2L,
              xnames = c("x1", "x2")
            ),
            args = args
          ),
          regexp = "Duplicate"
        )
      }
    )
  },
  text = "test-betaLB-lb-targets-dot"
)
