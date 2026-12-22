#!/usr/bin/env bash
# =============================================================================
# subsample_hifi.sh
# What:    Subsamples the full HiFi read set to ~20x with seqtk, using a fixed
#          fraction (0.3 gave 19.61x measured coverage) and seed 42.
# Input:   ${WORK_DIR}/reads/hg002_hifi_full.fastq
# Output:  ${WORK_DIR}/reads/hifi_20x.fastq
# Usage:   bash scripts/01_subsample/subsample_hifi.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform hifi
activate_env "${ENV_LONGREAD:-}"
require_cmd seqtk
require_vars SEED HIFI_SUBSAMPLE_FRACTION
require_file "${FASTQ_FULL}"

log "Sampling fraction ${HIFI_SUBSAMPLE_FRACTION} with seed ${SEED}"
seqtk sample -s"${SEED}" "${FASTQ_FULL}" "${HIFI_SUBSAMPLE_FRACTION}" > "${FASTQ_20X}"
require_file "${FASTQ_20X}"
log "Done: ${FASTQ_20X}"
