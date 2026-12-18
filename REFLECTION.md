# REFLECTION.md

## Key design

A key design decision was to keep the calculation and validation logic inside `process_calculation` in `batch_calculator.py`, rather than handling errors in the CSV runner. The function trims whitespace before processing and follows the required R2 validation priority: `UNKNOWN_OPERATION`, then `INVALID_NUMBER`, then `DIVISION_BY_ZERO`, before calling the reused arithmetic functions from `calculator.py`, preventing invalid numeric values from reaching the calculation stage. Returning tuples allows `batch_runner.py` to handle invalid rows without crashing.

## Testing strategy

I used several levels of testing to check both individual calculations and the complete batch workflow. The tests in `test_batch_calculator.py` cover all four operations, negative and decimal values, whitespace, invalid numbers, division by zero, error-priority rules. Existing tests in `test_calculator.py` check that the original arithmetic functions/operations still work. I also tested multiple CSV records using `data/mixed.csv` and used the container smoke test to compare output from `data/smoke.csv` against `data/smoke.expected.csv`.

## Failure diagnosis

The initial failure (`NotImplementedError` in `test_batch_calculator.py::test_batch_addition`) was used to test that the automated workflows were working correctly. I used the pytest traceback to identify the unfinished function, implemented the calculation and validation logic, and confirmed the test passed in commit `ea3ce71`. This means that failing tests can identify incomplete features and provide evidence that a later change corrected it.

## Local and CI consistency

I used `./scripts/check.sh` as the common test command from my terminal, the tracked `hooks/pre-commit` hook, and `.github/workflows/ci.yml`. This kept the test procedure consistent and reduced the chance of different commands producing different results. The local hook helped prevent commits when tests failed, although it could be bypassed with `git commit --no-verify`. GitHub Actions provided an independent check on pushed changes, so bypassing the local hook did not bypass CI. Branch-protection rules also highlighted that changes to `main` had to follow the repository's review requirements.

## Container packaging

The `Dockerfile` uses the explicit `python:3.12-slim` base image to provide a consistent Python runtime. The `.dockerignore` file excludes unnecessary content such as Git metadata, virtual environments, caches, and generated evidence, keeping the build context smaller. Bind mounts using `-v` allow input and output CSV files to be shared between the host and container without rebuilding the image for every batch. This made the same calculator workflow usable on my Linux VDI with Podman and in GitHub Actions with Docker.

## Next improvement

One practical improvement would be to add automated code formatting with Ruff to `scripts/check.sh`. The script could run Ruff checks alongside pytest, making code-quality problems visible before a commit is created. Using the same script in the pre-commit hook and GitHub Actions would apply these checks consistently on local and remote changes. This would make the project easier to maintain as more features and tests are added.