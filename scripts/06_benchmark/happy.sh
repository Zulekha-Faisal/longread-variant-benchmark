#!/usr/bin/env bash
# =============================================================================
# happy.sh
# What:    Scores a small-variant VCF against GIAB v4.2.1 with hap.py, inside the
#          v4.2.1 benchmark regions (noinconsistent BED) and limited to chr20.
# Input:   query VCF; output prefix
# Output:  <prefix>.summary.csv (plus the other hap.py outputs)
# Usage:   bash scripts/06_benchmark/happy.sh <query.vcf.gz> <output_prefix>
#          e.g. bash scripts/06_benchmark/happy.sh work/hifi/deepvariant_hg38_chr20/hifi_hg38_chr20.vcf.gz work/benchmark/happy_hifi_hg38
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
query="${1:-}"; prefix="${2:-}"
[[ -n "${query}" && -n "${prefix}" ]] || die "Usage: happy.sh <query.vcf.gz> <output_prefix>"
activate_env "${ENV_HAPPY:-}"
require_cmd hap.py
require_vars SMALL_VARIANT_REGION
require_file "${query}" "${TRUTH_SMALL_VCF}" "${TRUTH_SMALL_BED}" "${REF}"
mkdir -p "$(dirname "${prefix}")"

hap.py "${TRUTH_SMALL_VCF}" "${query}" -f "${TRUTH_SMALL_BED}" \
  -r "${REF}" --location "${SMALL_VARIANT_REGION}" \
  -o "${prefix}"
require_file "${prefix}.summary.csv"
cat "${prefix}.summary.csv"
