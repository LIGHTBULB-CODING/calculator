# Coursework evidence

Use these headings to organise your own results and explanations. Replace
bracketed prompts and remove unused prompts. Supplied headings are permitted
reuse; the evidence and explanation must be your own. Refer to short saved
logs rather than pasting entire CI logs.

Staff will not open your private GitHub repository. Save PR pages and CI
runs as PDFs or screenshots, with short log excerpts, in `evidence/` and
give their paths below alongside the URLs.

Complete and commit this file with your other documentation before the final
release checks. Record the final release hash, CI run and fresh-checkout outcome
in the separately submitted `SUBMISSION.txt`, outside the repository, and
submit the final CI run as a separate PDF or screenshot.

## 1. Starting point and Git review

- Starting commit: 4c6d6a3e36c8535c60320f51fa2fc60010b27d19
- Reused lab files, tests and examples: calculator.py (arithmetic functuions), test_calculator.py (original tests), requirements-dev.txt, REQUIREMENTS.md
- Feature branch and PR: coursework, docker-and-docs
- Self-review: evidence/pr-review.pdf

## 2. Test failure, diagnosis and fix

Plan this before fixing the chosen missing requirement or defect. An initially
missing feature is acceptable; retain the test in the final suite.

- Requirement and retained test: R1 and R5, test_batch_calculator.py::test_batch_addition
- Expected result and actual failure: assert process_calculation("add", "5", "2") == ("OK", 7, "") was expected to return ("OK", 7, ""), but failed with the error "NotImplementedError: Complete process_calculation for the coursework" (Found in local-before.txt)

- Before/fix commits: ae6ec737f89d9b4659c430dfa2dcff326de748ee
- Failing/passing local runs:
    Before: evidence/local-before.txt
    After evidence/local-after.txt

    Failing run: ae6ec73
    Passing runL ea3ce71

    The initial test failed because the calculation function contained an unimplemented placeholder. After implementing the required functionality, the same test passed and returned the expected result

    
- Failing/passing CI runs: evidence/ci-before.txt
- CI diagnosis: [event, runner, job, failed step and useful log message]
    Event: push (to coursework)
    Runner: ubuntu-latest
    Job: tests
    Failed Step: Run the tests ./scripts/check.sh
- Cause and implementation fix: NotImplementedError, fixed by implementing the fucntion and adding input validation

## 3. Repeatable checks and local hook

- Common check script: /scripts/check.sh
- Prerequisites and hook installation: pytest,  chmod +x scripts/check.sh hooks/pre-commit && cp hooks/pre-commit .git/hooks/pre-commit
- Blocked commit attempt:

    Error:
    >       raise NotImplementedError("Complete process_calculation for the coursework")
    E       NotImplementedError: Complete process_calculation for the coursework

    batch_calculator.py:21: NotImplementedError
    =========================== short test summary info ============================
    FAILED test_batch_calculator.py::test_batch_addition - NotImplementedError: C...
    ========================= 1 failed, 6 passed in 0.13s ==========================

    base commit 4c6d6a3e36c8535c60320f51fa2fc60010b27d19

- Permitted commit after the fix:
    git commit -m "Implement batch calculator operations and validation"
    
    ea3ce710e059a66eb3eda2a205f2560f2183fb0a

- Hook limitations and independent CI checks:
    Local Git hooks catch mistakes immediately before commits are created, but are not automatically copied on git clone, and can be skipped using git commit --no-verify.
    GitHub Actions CI must run ./scripts/check.sh independently on every push and PR in order to ensure that all checks have passed.

The hook may use the same failure case as section 2 or another case. A blocked
commit attempt has no new commit hash; identify its base commit and changes.

## 4. Native and container batch runs

- Native normal/mixed runs:
    python3 batch_runner.py data/normal.csv results.csv
    python3 batch_runner.py data/mixed.csv evidence/mixed-results.csv > evidence/mixed-stdout.txt 2> evidence/mixed-stderr.txt

    evidence/mixed-results.csv
    evidence/mixed-stdout.txt
    evidence/mixed-stderr.txt

- Container build/run commands and image tag:
    docker build -t calculator:local .
    docker run --rm -v "$(pwd)/data:/data" -v "$(pwd)/evidence:/out" calculator:local /data/normal.csv /out/docker-normal.csv

- Input/output transfer:
    The option -v "$(pwd)/data:/data" mounts the host's data/ directory into /data inside the container, allowing batch_runner.py to read the input CSV files. The option -v "$(pwd)/evidence:/out" mounts the host's evidence/ directory into /out, so generated output CSV files remain on the host even after --rm removes the stopped container. A Docker image is the read-only template built from the Dockerfile, while a container is an isolated instance created from that image to run the calculator.

- Mixed-run interpretation:

    The mixed batch contained both valid and invalid calculation rows. The batch runner continued processing after errors, rather than stopping at the first invalid row.

    Total rows processed: 8

    Successful (OK) rows: 4

    Failed (ERROR) rows: 4

    One example of an invalid row was:

    Row: 2

    Status: ERROR

    Error code: DIVISION_BY_ZERO

    Reason: 2 divided by zero is undefined

    The later valid rows still succeeded because each row is validated by process_calculation. Expected input errors are returned as error results rather than raised as unhandled exceptions, allowing batch_runner.py to continue iterating through the remaining CSV rows.

- Python version and Docker environment: Python 3.12.3, Podman 4.9.3 (emulating Docker CLI) with python:3.12-slim base image

## 5. Container checks in CI during development

- Checked-out source commit and CI run:
    
    Hash            Url                                                                             Saved File
    ------------------------------------------------------------------------------------------------------------------------------
    ae6ec73         https://github.com/LIGHTBULB-CODING/calculator/actions/runs/49937441638         evidence/Add failing test for branch addition · LIGHTBULB-CODING_calculator@ae6ec73.pdf

    ea3ce71         https://github.com/LIGHTBULB-CODING/calculator/actions/runs/49944513576         evidence/Implement batch calculator operations and validation of input · LIGHTBULB-CODING_calculator@ea3ce71.pdf

    6e89cac         https://github.com/LIGHTBULB-CODING/calculator/actions/runs/49947812476         evidence/Add full test suite, batch evidence and update evidence log · LIGHTBULB-CODING_calculator@6e89cac.pdf

    e6ea33d         https://github.com/LIGHTBULB-CODING/calculator/actions/runs/50076211629         evidence/Add dockerfile, container smoke check , and CI pipeline · LIGHTBULB-CODING_calculator@e6ea33d.pdf


- Test gate, image build and smoke-test outcomes:

The following steps completed successfully:

Run the tests — executed ./scripts/check.sh and exited with status 0.
Build Docker image — executed docker build -t calculator:ci . and exited with status 0.
Run container smoke test — executed ./scripts/smoke_test.sh calculator:ci and exited with status 0.

An exit status of 0 indicates that each step completed successfully.

- Smoke fixture and expected-output check:

The smoke test uses three files:

data/smoke.csv — the input CSV containing test calculations.
data/smoke.expected.csv — the expected output CSV.
scripts/smoke_test.sh — the script that runs the container and checks its output.

The script runs the calculator container using smoke.csv, then checks that the actual output CSV exists and is not empty. It uses diff to compare the actual output with smoke.expected.csv. If the files differ, the script exits with a non-zero status and the CI step fails.

- Failure handling:

The CI workflow runs the test step before building the Docker image. Because Build Docker image runs after ./scripts/check.sh in the same job, a failed unit test stops the job before the image is built.

If the container produces a missing or incorrect output CSV, scripts/smoke_test.sh exits with a non-zero status, causing the smoke-test step and CI pipeline to fail.

## 6. Reproduction notes

- Checkout tested during development: 571c5ea889fb4574e34189391261072db866b7c6
- Documented setup and commands tried:
The README commands worked, and could just be copied-and-pasted into the terminal. Only the git clone location and CD location needed to be edited.
- Outcome and any limitations:
All documented setup, hook installation, pytest `./scripts/check.sh`, native CSV batch, container build/run `calculator:local`, and smoke-test `./scripts/smoke_test.sh` commands succeeded cleanly on the first run with exit status 0. No code or documentation fixes were required

The final fresh checkout must test the declared release commit. Record its
outcome in `SUBMISSION.txt` after the documentation is committed, CI passes
and the final commit is tagged. Do not create another commit just to insert
that commit's own hash or CI-run URL into this file.
