## ---- test-betaLB-lb-batch-dot
lapply(
  X = 1,
  FUN = function(i, text) {
    testthat::skip_on_cran()
    d <- betaLB:::.LBData(
      object = stats::lm(
        formula = QUALITY ~ NARTIC + PCTGRT,
        data = betaLB::nas1982
      )
    )
    target <- list(
      family = "beta",
      index = 1L,
      image = "identity"
    )
    request <- betaLB:::.LBRequest(
      data = d,
      target = target,
      calibration = betaLB:::.LBCalibration(
        data = d,
        target = target,
        type = "mvn",
        alpha = 0.05
      )
    )
    batch <- function(request,
                      sample = d$sigma,
                      units = d$units,
                      maxeval = 10000L) {
      betaLB:::.LBBatchCpp(
        sample = sample,
        units = units,
        n = d$n,
        requests = list(request),
        tolerance = 1e-8,
        maxeval = maxeval
      )[[1L]]
    }
    statuses <- function(endpoints) {
      vapply(
        X = endpoints,
        FUN = function(x) {
          x$status
        },
        FUN.VALUE = character(length = 1)
      )
    }
    bounds <- function(endpoints) {
      vapply(
        X = endpoints,
        FUN = function(x) {
          x$bound
        },
        FUN.VALUE = numeric(length = 1)
      )
    }
    testthat::test_that(
      desc = paste(text, "fails cleanly without a valid start"),
      code = {
        bad <- request
        bad$starts <- request$starts[, 1L, drop = FALSE] * NA_real_
        for (out in list(
          batch(request = bad),
          batch(
            request = request,
            sample = matrix(
              data = 0,
              nrow = 3L,
              ncol = 3L
            )
          )
        )) {
          testthat::expect_identical(
            object = statuses(endpoints = out),
            expected = rep(
              x = "verification_failed",
              times = 2
            )
          )
          testthat::expect_true(
            object = all(x = is.na(x = bounds(endpoints = out)))
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "skips starts outside the parameter space"),
      code = {
        par <- request$starts[, 1L]
        # exp() overflows the first diagonal entry of the Cholesky factor
        overflow <- par
        overflow[1L] <- 1000
        # the residual variance rounds to zero
        no_error <- c(0, 1e9, 0, 0, 0, 0)
        # the predictor covariance rounds to a singular matrix
        singular <- c(0, 0, 0, log(x = 1e9), 1e9, 0)
        noisy <- request
        noisy$starts <- cbind(
          request$starts,
          overflow,
          no_error,
          singular
        )
        clean <- batch(request = request)
        out <- batch(request = noisy)
        testthat::expect_identical(
          object = statuses(endpoints = out),
          expected = c("ok", "ok")
        )
        testthat::expect_equal(
          object = bounds(endpoints = out),
          expected = bounds(endpoints = clean),
          tolerance = 1e-6
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "reports a spent evaluation budget"),
      code = {
        for (maxeval in c(1:5, seq(from = 20L, to = 1500L, by = 20L))) {
          out <- batch(
            request = request,
            maxeval = maxeval
          )
          ok <- statuses(endpoints = out) == "ok"
          testthat::expect_true(
            object = all(
              x = statuses(endpoints = out) %in% c(
                "ok",
                "max_eval_failed",
                "verification_failed"
              )
            )
          )
          testthat::expect_identical(
            object = is.na(x = bounds(endpoints = out)),
            expected = !ok
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "handles a sample with no association"),
      code = {
        flat <- list(
          family = 0L,
          index = 0L,
          std_x = c(1, 1),
          std_y = TRUE,
          squared = FALSE,
          starts = matrix(
            data = 0,
            nrow = 6L,
            ncol = 1L
          ),
          scale = 1,
          cutoff = stats::qchisq(
            p = 0.05,
            df = 1,
            lower.tail = FALSE
          ),
          null_lr = Inf,
          null_par = numeric(length = 0),
          key = "flat"
        )
        rsq <- flat
        rsq$family <- 5L
        rsq$index <- 0:1
        rsq$squared <- TRUE
        rsq$key <- "rsq"
        for (r in list(flat, rsq)) {
          out <- batch(
            request = r,
            sample = diag(x = 3),
            units = rep(
              x = 1,
              times = 3
            )
          )
          testthat::expect_length(
            object = out,
            n = 2L
          )
          ok <- statuses(endpoints = out) == "ok"
          testthat::expect_identical(
            object = is.na(x = bounds(endpoints = out)),
            expected = !ok
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "survives starts at the edge of singularity"),
      code = {
        # One start per request, so each start is also the baseline. The
        # residual variance and the predictor block round to zero at
        # different points on different machines: assert only a status.
        single <- function(start, family, index, squared, key) {
          list(
            family = family,
            index = index,
            std_x = c(1, 1),
            std_y = TRUE,
            squared = squared,
            starts = matrix(
              data = start,
              ncol = 1L
            ),
            scale = 1,
            cutoff = stats::qchisq(
              p = 0.05,
              df = 1,
              lower.tail = FALSE
            ),
            null_lr = Inf,
            null_par = numeric(length = 0),
            key = key
          )
        }
        requests <- list()
        # the residual variance: exactly zero at 2^30, near zero below 2^26.5
        edge <- floor(x = sqrt(x = 2^53))
        for (l10 in c(2^30, edge - c(0:40 * 50, 1:40 * 2000))) {
          requests[[length(x = requests) + 1L]] <- single(
            start = c(0, l10, 0, 0, 0, 0),
            family = 0L,
            index = 0L,
            squared = FALSE,
            key = paste("residual", l10)
          )
        }
        # the conditional correlation of two nearly collinear predictors
        for (scale in c(1, 1e3)) {
          for (power in seq(from = -27, to = -24, by = 0.1)) {
            requests[[length(x = requests) + 1L]] <- single(
              start = c(
                0,
                0,
                0,
                log(x = sqrt(x = scale)),
                sqrt(x = scale),
                power * log(x = 2)
              ),
              family = 5L,
              index = 0:1,
              squared = TRUE,
              key = paste("collinear", scale, power)
            )
          }
        }
        out <- betaLB:::.LBBatchCpp(
          sample = diag(x = 3),
          units = rep(
            x = 1,
            times = 3
          ),
          n = 100,
          requests = requests,
          tolerance = 1e-8,
          maxeval = 2000L
        )
        for (endpoints in out) {
          ok <- statuses(endpoints = endpoints) == "ok"
          testthat::expect_true(
            object = all(
              x = statuses(endpoints = endpoints) %in% c(
                "ok",
                "max_eval_failed",
                "verification_failed"
              )
            )
          )
          testthat::expect_identical(
            object = is.na(x = bounds(endpoints = endpoints)),
            expected = !ok
          )
        }
        # the zero residual variance at 2^30 is rejected outright
        testthat::expect_identical(
          object = statuses(endpoints = out[[1L]]),
          expected = rep(
            x = "verification_failed",
            times = 2
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "survives one-predictor samples near singularity"),
      code = {
        one <- function(start, family, key) {
          list(
            family = family,
            index = 0L,
            std_x = 1,
            std_y = TRUE,
            squared = FALSE,
            starts = matrix(
              data = start,
              ncol = 1L
            ),
            scale = 1,
            cutoff = stats::qchisq(
              p = 0.05,
              df = 1,
              lower.tail = FALSE
            ),
            null_lr = Inf,
            null_par = numeric(length = 0),
            key = key
          )
        }
        check <- function(out) {
          for (endpoints in out) {
            ok <- statuses(endpoints = endpoints) == "ok"
            testthat::expect_identical(
              object = is.na(x = bounds(endpoints = endpoints)),
              expected = !ok
            )
          }
        }
        # with one predictor the residual variance rounds to zero at 2^26.5
        # without an ill-conditioned predictor block
        edge <- floor(x = sqrt(x = 2^53))
        requests <- lapply(
          X = c(2^30, edge - c(0:40 * 50, 1:40 * 2000, 1:20 * 1e5)),
          FUN = function(l10) {
            one(
              start = c(0, l10, 0),
              family = 0L,
              key = paste("residual", l10)
            )
          }
        )
        out <- betaLB:::.LBBatchCpp(
          sample = diag(x = 2),
          units = c(1, 1),
          n = 100,
          requests = requests,
          tolerance = 1e-8,
          maxeval = 2000L
        )
        check(out = out)
        testthat::expect_identical(
          object = statuses(endpoints = out[[1L]]),
          expected = rep(
            x = "verification_failed",
            times = 2
          )
        )
        # units that underflow the variance of y in the effect, and units
        # whose analytic endpoint overflows it
        for (case in list(
          list(
            sample = diag(x = 2),
            units = c(1e-200, 1)
          ),
          list(
            sample = diag(x = c(1e20, 1)),
            units = c(1e150, 1)
          )
        )) {
          check(
            out = betaLB:::.LBBatchCpp(
              sample = case$sample,
              units = case$units,
              n = 100,
              requests = list(
                one(
                  start = c(0, 0, 0),
                  family = 2L,
                  key = "units"
                )
              ),
              tolerance = 1e-8,
              maxeval = 2000L
            )
          )
        }
        # nearly perfect correlations: the analytic endpoint of a scalar
        # correlation lands on a singular candidate
        for (gap in 10^-(6:15)) {
          r <- 1 - gap
          check(
            out = betaLB:::.LBBatchCpp(
              sample = matrix(
                data = c(1, r, r, 1),
                nrow = 2
              ),
              units = c(1, 1),
              n = 100,
              requests = list(
                one(
                  start = c(0, r, log(x = sqrt(x = 1 - r^2))),
                  family = 2L,
                  key = "sr"
                )
              ),
              tolerance = 1e-8,
              maxeval = 2000L
            )
          )
        }
      }
    )
  },
  text = "test-betaLB-lb-batch-dot"
)
