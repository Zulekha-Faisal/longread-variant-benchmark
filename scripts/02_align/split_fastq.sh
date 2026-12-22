#!/usr/bin/env bash
# =============================================================================
# split_fastq.sh
# What:    Splits the 20x FASTQ into chunks of 1,000,000 reads so Giraffe can
#          run as a SLURM array (one chunk per task).
# Input:   platform (hifi or ont); ${WORK_DIR}/reads/<platform>_20x.fastq
# Output:  ${WORK_DIR}/graph_chunks/<platform>/chunk_00.fastq, chunk_01.fastq, ...
# Usage:   bash scripts/02_align/split_fastq.sh <hifi|ont>
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform "${1:-}"
require_vars FASTQ_CHUNK_LINES
require_file "${FASTQ_20X}"
mkdir -p "${CHUNK_DIR}"
if compgen -G "${CHUNK_DIR}/chunk_*.fastq" > /dev/null; then
  die "Chunks already exist in ${CHUNK_DIR}; delete them before splitting again"
fi

split -d -a 2 -l "${FASTQ_CHUNK_LINES}" --additional-suffix=.fastq "${FASTQ_20X}" "${CHUNK_DIR}/chunk_"
n=$(compgen -G "${CHUNK_DIR}/chunk_*.fastq" | wc -l)
log "Wrote ${n} chunks to ${CHUNK_DIR}; set the Giraffe array range to 0-$((n - 1))"
ls -lh "${CHUNK_DIR}"
