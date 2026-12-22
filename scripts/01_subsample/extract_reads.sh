#!/usr/bin/env bash
# =============================================================================
# extract_reads.sh
# What:    Converts a downloaded T2T BAM back into reads with samtools fastq.
# Input:   platform (hifi or ont); the BAM from download_t2t_reads.sh.
# Output:  ${WORK_DIR}/reads/hg002_<platform>_full.fastq
# Usage:   bash scripts/01_subsample/extract_reads.sh <hifi|ont>
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform "${1:-}"
activate_env "${ENV_LONGREAD:-}"
require_cmd samtools
require_file "${RAW_BAM}"

log "Extracting ${PLATFORM} reads from ${RAW_BAM}"
samtools fastq -@ "${THREADS}" "${RAW_BAM}" > "${FASTQ_FULL}"
require_file "${FASTQ_FULL}"
log "Done: ${FASTQ_FULL}"
