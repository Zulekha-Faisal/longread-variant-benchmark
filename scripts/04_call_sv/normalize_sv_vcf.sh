#!/usr/bin/env bash
# =============================================================================
# normalize_sv_vcf.sh
# What:    Prepares a multiallelic VCF for Truvari: splits it into one allele per
#          record and left-aligns it (bcftools norm -m -any -f REF), sorts and
#          indexes it. Used for the vg call and dipcall outputs.
#          Options:
#            --exclude-ref-mismatch  drop sites whose REF does not match the
#                                    reference, e.g. non-ACGT bases (-c x); used
#                                    for the dipcall VCF.
#            --strip-graph-prefix    remove "GRCh38#0#" from contig names, in
#                                    case vg call reports graph path names.
#          NOTE: for vg call this step was run interactively in the original
#          project; the commands follow the method described in the report.
# Input:   input VCF, output VCF path
# Output:  <output>.vcf.gz (+ .tbi)
# Usage:   bash scripts/04_call_sv/normalize_sv_vcf.sh [--exclude-ref-mismatch] [--strip-graph-prefix] <in.vcf.gz> <out.vcf.gz>
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
check_ref="e"     # bcftools default: stop with an error on a REF mismatch
strip_prefix=0
while [[ $# -gt 0 && "$1" == --* ]]; do
  case "$1" in
    --exclude-ref-mismatch) check_ref="x" ;;
    --strip-graph-prefix)   strip_prefix=1 ;;
    *) die "Unknown option: $1" ;;
  esac
  shift
done
in="${1:-}"; out="${2:-}"
[[ -n "${in}" && -n "${out}" ]] || die "Usage: normalize_sv_vcf.sh [options] <in.vcf.gz> <out.vcf.gz>"

activate_env "${ENV_HAPPY:-}"   # this environment provides bcftools 1.17
require_cmd bcftools sed
require_file "${in}" "${REF}"

tmp="$(mktemp -d "${TMP_DIR}/bcfsort.XXXXXX")"
if [[ ${strip_prefix} -eq 1 ]]; then
  bcftools view "${in}" | sed 's/GRCh38#0#//g' \
    | bcftools norm -m -any -c "${check_ref}" -f "${REF}" -Ou - \
    | bcftools sort -T "${tmp}" -Oz -o "${out}"
else
  bcftools norm -m -any -c "${check_ref}" -f "${REF}" "${in}" -Ou \
    | bcftools sort -T "${tmp}" -Oz -o "${out}"
fi
bcftools index -t -f "${out}"
rm -rf "${tmp}"
log "Done: ${out}"
