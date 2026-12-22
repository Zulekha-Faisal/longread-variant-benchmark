#!/usr/bin/env bash
# =============================================================================
# giraffe_gam_ont.sh
# What:    Aligns the whole 20x ONT read set to the graph with vg Giraffe
#          (-b r10) and keeps the native graph alignment (GAM), with no
#          projection to hg38. This GAM is the input for vg pack / vg call.
#          Run as one job: a GAM made by concatenating chunk GAMs was rejected
#          as corrupt by vg pack in the original run.
# Input:   ${WORK_DIR}/reads/ont_20x.fastq; graph indexes from build_giraffe_index.sh
# Output:  ${WORK_DIR}/ont/ont_giraffe.gam
# Usage:   bash scripts/02_align/giraffe_gam_ont.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform ont
activate_env "${ENV_LONGREAD:-}"
activate_env "${ENV_VG:-}" stack
require_cmd vg
require_file "${FASTQ_20X}" "${GRAPH_PREFIX}.gbz" "${GRAPH_PREFIX}.dist" \
  "${GRAPH_PREFIX}.longread.withzip.min" "${GRAPH_PREFIX}.longread.zipcodes"
export OMP_NUM_THREADS="${THREADS}"

gam="${PLATFORM_DIR}/ont_giraffe.gam"
vg giraffe -b "${GIRAFFE_PRESET}" -t "${THREADS}" \
  -Z "${GRAPH_PREFIX}.gbz" -d "${GRAPH_PREFIX}.dist" \
  -m "${GRAPH_PREFIX}.longread.withzip.min" -z "${GRAPH_PREFIX}.longread.zipcodes" \
  -f "${FASTQ_20X}" -o GAM > "${gam}"
require_file "${gam}"
ls -lh "${gam}"
