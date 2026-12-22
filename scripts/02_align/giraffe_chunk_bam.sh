#!/usr/bin/env bash
# =============================================================================
# giraffe_chunk_bam.sh
# What:    Aligns one FASTQ chunk to the HPRC graph with vg Giraffe (-b hifi or
#          -b r10) and writes a BAM projected onto GRCh38 (surjection via
#          -o BAM --ref-paths). The "GRCh38#0#" prefix is removed from contig
#          names so they match hg38, then the BAM is sorted and indexed.
# Input:   platform (hifi or ont); chunk index (defaults to SLURM_ARRAY_TASK_ID);
#          graph indexes from build_giraffe_index.sh; grch38.paths.main
# Output:  ${WORK_DIR}/graph_chunks/<platform>/giraffe_<NN>.bam (+ .bai)
# Usage:   bash scripts/02_align/giraffe_chunk_bam.sh <hifi|ont> [chunk_index]
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform "${1:-}"
task="${2:-${SLURM_ARRAY_TASK_ID:-}}"
[[ "${task}" =~ ^[0-9]+$ ]] || die "Give a chunk index, or run as a SLURM array task"
idx=$(printf "%02d" "${task}")
chunk="${CHUNK_DIR}/chunk_${idx}.fastq"
out="${CHUNK_DIR}/giraffe_${idx}.bam"

activate_env "${ENV_LONGREAD:-}"
activate_env "${ENV_VG:-}" stack
require_cmd vg samtools sed
require_file "${chunk}" "${GRAPH_PREFIX}.gbz" "${GRAPH_PREFIX}.dist" \
  "${GRAPH_PREFIX}.longread.withzip.min" "${GRAPH_PREFIX}.longread.zipcodes" "${GRAPH_REF_PATHS}"

gthreads=$(( THREADS > 2 ? THREADS - 2 : 1 ))   # leave two cores for sorting
export OMP_NUM_THREADS="${gthreads}"
log "Chunk ${idx}: giraffe -b ${GIRAFFE_PRESET} with ${gthreads} threads"
vg giraffe -b "${GIRAFFE_PRESET}" -t "${gthreads}" \
  -Z "${GRAPH_PREFIX}.gbz" -d "${GRAPH_PREFIX}.dist" \
  -m "${GRAPH_PREFIX}.longread.withzip.min" -z "${GRAPH_PREFIX}.longread.zipcodes" \
  -f "${chunk}" -o BAM --ref-paths "${GRAPH_REF_PATHS}" \
  | samtools view -h - | sed 's/GRCh38#0#//g' \
  | samtools sort -@ 2 -m 2G -T "${CHUNK_DIR}/tmp_${idx}" -o "${out}" -
samtools index "${out}"
samtools flagstat "${out}"
log "Chunk ${idx} done: ${out}"
