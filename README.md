# Calculator

This is a terminal-based calculator that takes a list of operations and operands from a CSV file, and outputs the results to another CSV
The calculator supports both native execution using Python and containerised execution using Docker or Podman.

## What it will do
    Addition            8+2 --> 10
    Subtraction         8-2 --> 6
    Multiplication      8*2 --> 16
    Division            8/2 --> 4

    Read arithmetic operations from CSV files
    Process multiple calculations in a single batch
    Write calculation results to an output CSV file
    Handle errors using ordered error handling
    Include automated tests using pytest

## Acceptance Criteria

    Given a CSV file with columns "operation,operand1,operand2", the calculator calculates each expression and returns the output to a CSV with the columns "row,status,result,error_code"

    The operations support the 4 basic arithmetics. + - * /

    The tool runs both natively (with python3 installed) and inside a container (using docker or podman containers)

    The smoke test verifies that the output matches a file containing the correct outputs

## Software Required

    Software        Version
   --------------------------
    Python          3.12
    Docker          24+
    Podman          4.9.3
    Container base  python:3.12-slim
    Bash            4+

## How to run it

### Clone the repository

```bash
git clone https://github.com/LIGHTBULB-CODING/calculator
cd calculator
```

### Set up the Python environment

Create and activate a virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
```

Install the development dependencies:

```bash
pip install -r requirements-dev.txt
```

### Install and enable the local pre-commit hook

Make the scripts executable:

```bash
chmod +x scripts/check.sh hooks/pre-commit scripts/smoke_test.sh
```

Install the pre-commit hook:

```bash
cp hooks/pre-commit .git/hooks/pre-commit
```

### Run tests

Run the automated checks:

```bash
./scripts/check.sh
```

### Run native CSV batches

Run the normal CSV dataset:

```bash
python3 batch_runner.py data/normal.csv results.csv
```

Run the mixed CSV dataset:

```bash
python3 batch_runner.py data/mixed.csv mixed-results.csv
```

The calculator reads the input CSV, performs each calculation and writes the results to the specified output CSV file.

### Build the container

Build the Docker image:

```bash
docker build -t calculator:local .
```

### Run container CSV batches

Run the normal dataset inside the container:

```bash
docker run --rm -v "$(pwd)/data:/data" -v "$(pwd):/out" calculator:local /data/normal.csv /out/docker-normal.csv
```

Run the mixed dataset inside the container:

```bash
docker run --rm -v "$(pwd)/data:/data" -v "$(pwd):/out" calculator:local /data/mixed.csv /out/docker-mixed.csv
```

For Podman, replace `docker` with `podman` in the commands above.

### Run the container smoke test

Run the smoke test against the built container image:

```bash
./scripts/smoke_test.sh calculator:local
```

The smoke test checks that the container produces the expected CSV output.


## Release Notes (cw-v1.0)

This release introduces the CSV batch-processing calculator.

Changes:

-   Implemented CSV batch processing for addition, subtraction, multiplication and division.
-   Added ordered error handling in accordance with R2.
-   Added an automated pytest testing suite.
-   Added a local Git pre-commit hook.
-   Integrated GitHub Actions CI for automated testing.
-   Added Docker packaging for containerised execution.
-   Added a container smoke test to verify output against expected results.
-   Added support for native and container-based execution.

## Reused Material

The project uses files already existing from the DevOps labs

**Reused Lab Files:**
-   calculator.py
-   test_calculator.py
-   requirements-dev.txt

**Supplied Scaffold Code**
-   batch_calculator.py
-   batch_runner.py
-   data/
-   EVIDENCE.md
