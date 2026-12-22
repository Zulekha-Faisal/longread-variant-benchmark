#!/usr/bin/env bash
# =============================================================================
# merge_chunk_bams.sh
# What:    Merges the per-chunk Giraffe BAMs into one sorted, indexed BAM and
#          checks that every FASTQ chunk has a matching BAM first.
# Input:   platform (hifi or ont); ${WORK_DIR}/graph_chunks/<platform>/giraffe_*.bam
# Output:  ${WORK_DIR}/<platform>/<platform>_20x_giraffe.sorted.bam (+ .bai,
#          .flagstat.txt, .idxstats.txt)
# Usage:   bash scripts/02_align/merge_chunk_bams.sh <hifi|ont>
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform "${1:-}"
activate_env "${ENV_LONGREAD:-}"
require_cmd samtools

n_fq=$(compgen -G "${CHUNK_DIR}/chunk_*.fastq" | wc -l || true)
n_bam=$(compgen -G "${CHUNK_DIR}/giraffe_*.bam" | wc -l || true)
[[ "${n_fq}" -gt 0 && "${n_fq}" -eq "${n_bam}" ]] \
  || die "Found ${n_fq} FASTQ chunks but ${n_bam} chunk BAMs in ${CHUNK_DIR}; check the Giraffe array range"

prefix="${BAM_GRAPH%.sorted.bam}"
samtools merge -@ "${THREADS}" -f "${BAM_GRAPH}" "${CHUNK_DIR}"/giraffe_*.bam
samtools index "${BAM_GRAPH}"
samtools flagstat "${BAM_GRAPH}" > "${prefix}.flagstat.txt"
samtools idxstats "${BAM_GRAPH}" > "${prefix}.idxstats.txt"
cat "${prefix}.flagstat.txt"
log "Done: ${BAM_GRAPH}"
