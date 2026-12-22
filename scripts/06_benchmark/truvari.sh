#!/usr/bin/env bash
# =============================================================================
# truvari.sh
# What:    Scores an SV VCF against GIAB v5.0q with Truvari bench, using only
#          PASS calls (--passonly) inside the v5.0q benchmark regions.
# Input:   comparison VCF (bgzipped and indexed); output directory (must not exist)
# Output:  <output_dir>/summary.json (plus the TP/FP/FN VCFs)
# Usage:   bash scripts/06_benchmark/truvari.sh <comp.vcf.gz> <output_dir>
#          e.g. bash scripts/06_benchmark/truvari.sh work/ont/ont_sv_hg38.vcf.gz work/benchmark/truvari_ont_hg38_sniffles
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
comp="${1:-}"; out="${2:-}"
[[ -n "${comp}" && -n "${out}" ]] || die "Usage: truvari.sh <comp.vcf.gz> <output_dir>"
[[ ! -e "${out}" ]] || die "Output directory already exists: ${out}. Delete it to re-run."
activate_env "${ENV_TRUVARI:-}"
require_cmd truvari
require_file "${comp}" "${TRUTH_SV_VCF}" "${TRUTH_SV_BED}" "${REF}"
mkdir -p "$(dirname "${out}")"

truvari bench \
  -b "${TRUTH_SV_VCF}" \
  -c "${comp}" \
  -f "${REF}" \
  --includebed "${TRUTH_SV_BED}" \
  --passonly -o "${out}"
require_file "${out}/summary.json"
cat "${out}/summary.json"
