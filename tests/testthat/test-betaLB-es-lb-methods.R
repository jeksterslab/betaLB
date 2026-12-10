## ---- test-betaLB-es-lb-methods
lapply(
  X = 1,
  FUN = function(i, text) {
    testthat::skip_on_cran()
    testthat::test_that(
      desc = paste(text, "S3 methods use the stored intervals"),
      code = {
        fit <- .LBFixture(type = "robust")
        out <- betaLB::RSqLB(object = fit, alpha = c(0.05, 0.10))
        testthat::expect_s3_class(object = out, class = "eslb")
        ci <- stats::confint(object = out, parm = "rsq", level = 0.90)
        testthat::expect_equal(object = dim(x = ci), expected = c(1L, 2L))
        testthat::expect_equal(
          object = colnames(x = ci),
          expected = c("5 %", "95 %")
        )
        row <- out$intervals[
          out$intervals$alpha == 0.1 & out$intervals$effect == "rsq",
        ]
        testthat::expect_equal(
          object = unname(obj = ci),
          expected = matrix(data = c(row$lower, row$upper), nrow = 1L)
        )
        testthat::expect_equal(
          object = stats::coef(object = out),
          expected = out$est
        )
        summ <- summary(object = out, alpha = 0.10)
        testthat::expect_s3_class(object = summ, class = "summary.eslb")
        testthat::expect_equal(object = ncol(x = summ), expected = 3L)
        testthat::expect_output(
          object = print(x = out),
          regexp = "R-squared"
        )
        testthat::expect_output(
          object = print(x = summ),
          regexp = "likelihood intervals"
        )
        status <- attr(
          x = summ,
          which = "status"
        )
        status$lower_status[1L] <- "max_eval_failed"
        attr(
          x = summ,
          which = "status"
        ) <- status
        testthat::expect_output(
          object = print(x = summ),
          regexp = "status other than ok"
        )
        testthat::expect_error(
          object = stats::vcov(object = out),
          regexp = "not defined"
        )
        testthat::expect_error(
          object = stats::confint(object = out, level = 0.8),
          regexp = "not computed"
        )
        testthat::expect_error(
          object = stats::confint(object = out, level = 2),
          regexp = "confidence level"
        )
        testthat::expect_error(
          object = stats::confint(object = out, parm = "bad")
        )
        testthat::expect_error(
          object = summary(object = out, alpha = 0.2),
          regexp = "not computed"
        )
        testthat::expect_error(
          object = summary(object = out, digits = -1),
          regexp = "digits"
        )
        testthat::expect_error(object = betaLB::RSqLB(object = out))
      }
    )
    testthat::test_that(
      desc = paste(text, "summaries name each effect size"),
      code = {
        fit <- .LBFixture()
        for (case in list(
          list(fun = betaLB::SCorLB, label = "Semipartial"),
          list(fun = betaLB::PCorLB, label = "partial correlations"),
          list(fun = betaLB::DeltaRSqLB, label = "Improvement"),
          list(fun = betaLB::FSqLB, label = "f-squared"),
          list(fun = betaLB::DiffBetaLB, label = "Differences")
        )) {
          out <- case$fun(object = fit, alpha = 0.05)
          testthat::expect_output(
            object = print(x = summary(object = out)),
            regexp = case$label
          )
        }
      }
    )
  },
  text = "test-betaLB-es-lb-methods"
)
