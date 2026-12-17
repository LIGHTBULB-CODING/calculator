set -euo pipefail

IMAGE="${1:-calculator:ci}"
mkdir -p tmp_smoke
trap 'rm -rf tmp_smoke' EXIT

docker run --rm \
  -v "$(pwd)/data/smoke.csv:/data/smoke.csv:ro" \
  -v "$(pwd)/tmp_smoke:/out" \
  "$IMAGE" \
  /data/smoke.csv /out/smoke.actual.csv

test -s tmp_smoke/smoke.actual.csv
diff -u data/smoke.expected.csv tmp_smoke/smoke.actual.csv