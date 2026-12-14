## Release summary

This is a new submission.

- `BetaLB()` gives standardized regression coefficients with profile
  likelihood intervals (`type = "mvn"` or `"robust"`).
- `RSqLB()`, `SCorLB()`, `SCorSqLB()`, `PCorLB()`, `DeltaRSqLB()`,
  `FSqLB()`, and `DiffBetaLB()` take its output, as in betaSandwich.

## Test environments

- Linux (x86_64-pc-linux-gnu, Apptainer image), R 4.6.2: `R CMD check --as-cran` of a local build of the source (2026-12-13), Status: 3 NOTEs (see below).
- win-builder (2026-12-13): R-devel (2026-12-12 r91071), R 4.6.2, and R 4.5.3: Status: 1 NOTE (see below).
- GitHub Actions (builds of 2026-12-13): Ubuntu (R-devel, R-release, and the four releases before it; R-devel and R-release on arm64 too), Windows (R-release, also on arm64, and the release before it), and macOS (R-devel and R-release): all pass.
- R-hub containers (2026-12-13): ubuntu-release, ubuntu-next, ubuntu-gcc16, ubuntu-clang, nosuggests, donttest; rchk, gcc-asan, clang-asan, clang-ubsan, valgrind, m1-san; atlas, blis, mkl; clang23, lto, vnu, gcc16, nold, debian-clang: all pass, except clang23 and debian-clang, where the dependency quadprog does not compile with flang, so betaLB was not checked there.

## R CMD check results

Linux (above): 0 errors | 0 warnings | 3 notes.

- New submission.
- Compilation flags (`-Wdate-time`, `-Werror=format-security`, `-Wformat`): they come from the distribution's R build, not from the package's `Makevars`.
- HTML validation skipped: no `tidy` in the test environment.

win-builder: 1 NOTE.

- New submission.
- Possibly misspelled words in DESCRIPTION: "semipartial". The spelling is correct.

## Reverse dependencies

None (new package).
