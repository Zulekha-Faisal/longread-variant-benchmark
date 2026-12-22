#!/usr/bin/env bash
# =============================================================================
# build_giraffe_index.sh
# What:    Builds the long-read Giraffe indexes (distance index, minimizers with
#          zipcodes) for the HPRC v1.1 d9 graph with vg autoindex.
# Input:   ${DATA_DIR}/graph/hprc-v1.1-mc-grch38.d9.gbz
# Output:  hprc-v1.1-mc-grch38.d9.dist, .longread.withzip.min, .longread.zipcodes
#          in ${DATA_DIR}/graph/ (needs ~300 GB RAM, several hours)
# Usage:   bash scripts/02_align/build_giraffe_index.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
activate_env "${ENV_VG:-}"
require_cmd vg
require_file "${GRAPH_PREFIX}.gbz"
export OMP_NUM_THREADS="${THREADS}"

cd "${GRAPH_DIR}" || die "Cannot cd to ${GRAPH_DIR}"
vg autoindex --workflow lr-giraffe \
  --prefix "${GRAPH_BASENAME}" \
  --gbz "${GRAPH_BASENAME}.gbz" \
  -t "${THREADS}"

require_file "${GRAPH_PREFIX}.dist" "${GRAPH_PREFIX}.longread.withzip.min" "${GRAPH_PREFIX}.longread.zipcodes"
log "Index build done"
