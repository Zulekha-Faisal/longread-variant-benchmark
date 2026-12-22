#!/usr/bin/env bash
# =============================================================================
# align_hg38.sh
# What:    Aligns 20x reads to GRCh38 with minimap2 (map-hifi -Y for HiFi,
#          map-ont for ONT), sorts and indexes the BAM, and records mapping
#          stats (samtools flagstat) and coverage (mosdepth).
# Input:   platform (hifi or ont); ${WORK_DIR}/reads/<platform>_20x.fastq; ${REF}
# Output:  ${WORK_DIR}/<platform>/<platform>_20x_hg38.sorted.bam (+ .bai)
#          <same prefix>.flagstat.txt and mosdepth summary files
# Usage:   bash scripts/02_align/align_hg38.sh <hifi|ont>
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform "${1:-}"
activate_env "${ENV_LONGREAD:-}"
require_cmd minimap2 samtools mosdepth
require_file "${REF}" "${FASTQ_20X}"

prefix="${BAM_HG38%.sorted.bam}"
log "Aligning ${PLATFORM} reads to hg38 (minimap2 -ax ${MM2_PRESET} ${MM2_EXTRA})"
# shellcheck disable=SC2086  # MM2_EXTRA is intentionally word-split (may be empty)
minimap2 -ax "${MM2_PRESET}" ${MM2_EXTRA} -t "${THREADS}" "${REF}" "${FASTQ_20X}" \
  | samtools sort -@ 4 -m 2G -T "${TMP_DIR}/${PLATFORM}_hg38_sort" -o "${BAM_HG38}" -
samtools index "${BAM_HG38}"

samtools flagstat "${BAM_HG38}" > "${prefix}.flagstat.txt"
mosdepth --no-per-base "${prefix}" "${BAM_HG38}"
log "Done: ${BAM_HG38}"
