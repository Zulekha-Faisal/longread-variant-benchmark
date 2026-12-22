#!/usr/bin/env bash
# =============================================================================
# subsample_ont.sh
# What:    Subsamples the full ONT read set to ~20x. The fraction is worked out
#          from the real total base count (seqtk fqchk) rather than file size,
#          then seqtk sample is run with seed 42 (measured coverage: 20.02x).
#          NOTE: this step was run interactively in the original project; the
#          script follows the method described in the project report.
# Input:   ${WORK_DIR}/reads/hg002_ont_full.fastq
# Output:  ${WORK_DIR}/reads/ont_20x.fastq
# Usage:   bash scripts/01_subsample/subsample_ont.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform ont
activate_env "${ENV_LONGREAD:-}"
require_cmd seqtk awk
require_vars SEED ONT_TARGET_COVERAGE GENOME_SIZE
require_file "${FASTQ_FULL}"

log "Counting bases in ${FASTQ_FULL}"
total_bases=$(seqtk fqchk "${FASTQ_FULL}" | awk '$1 == "ALL" { print $2; exit }')
[[ "${total_bases}" =~ ^[0-9]+$ ]] || die "Could not read the total base count from seqtk fqchk"
fraction=$(awk -v t="${ONT_TARGET_COVERAGE}" -v g="${GENOME_SIZE}" -v b="${total_bases}" 'BEGIN { printf "%.4f", t * g / b }')
log "Total bases: ${total_bases}; fraction for ${ONT_TARGET_COVERAGE}x: ${fraction}"
awk -v f="${fraction}" 'BEGIN { exit !(f > 0 && f < 1) }' || die "Fraction ${fraction} is not between 0 and 1; not enough data for ${ONT_TARGET_COVERAGE}x?"

seqtk sample -s"${SEED}" "${FASTQ_FULL}" "${fraction}" > "${FASTQ_20X}"
require_file "${FASTQ_20X}"
log "Done: ${FASTQ_20X}"
