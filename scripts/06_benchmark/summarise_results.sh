#!/usr/bin/env bash
# =============================================================================
# summarise_results.sh
# What:    Collects recall, precision and F1 from every hap.py summary and
#          Truvari summary.json under ${WORK_DIR}/benchmark into one table.
#          SNP and indel rows use the hap.py PASS rows.
# Input:   ${WORK_DIR}/benchmark/happy_<platform>_<route>.summary.csv
#          ${WORK_DIR}/benchmark/truvari_<platform>_<route>_<method>/summary.json
# Output:  ${WORK_DIR}/benchmark/benchmark_summary.tsv
# Usage:   bash scripts/06_benchmark/summarise_results.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
require_cmd python3
bench="${WORK_DIR}/benchmark"
[[ -d "${bench}" ]] || die "No benchmark directory at ${bench}"

python3 - "${bench}" <<'PY'
import csv, glob, json, os, sys
bench = sys.argv[1]
rows = []
for f in sorted(glob.glob(os.path.join(bench, "happy_*.summary.csv"))):
    label = os.path.basename(f)[len("happy_"):-len(".summary.csv")]
    platform, route = (label.split("_", 1) + [""])[:2]
    method = "hifiasm+dipcall" if route == "assembly" else "DeepVariant"
    with open(f) as fh:
        for r in csv.DictReader(fh):
            if r["Filter"] == "PASS":
                rows.append([r["Type"], platform, route, method,
                             r["METRIC.Recall"], r["METRIC.Precision"], r["METRIC.F1_Score"]])
for f in sorted(glob.glob(os.path.join(bench, "truvari_*", "summary.json"))):
    platform, route, method = os.path.basename(os.path.dirname(f))[len("truvari_"):].split("_", 2)
    s = json.load(open(f))
    rows.append(["SV", platform, route, method, s["recall"], s["precision"], s["f1"]])
if not rows:
    sys.exit("ERROR: no hap.py or Truvari results found in " + bench)
out = os.path.join(bench, "benchmark_summary.tsv")
with open(out, "w") as fh:
    fh.write("variant_type\tplatform\troute\tmethod\trecall\tprecision\tf1\n")
    for r in rows:
        fh.write("\t".join(r[:4] + ["%.4f" % float(x) for x in r[4:]]) + "\n")
print("Wrote %d rows to %s" % (len(rows), out))
PY
