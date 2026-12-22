#!/usr/bin/env bash
# =============================================================================
# make_ref_paths.sh
# What:    Writes the list of GRCh38 reference paths in the graph that Giraffe
#          projects alignments onto (--ref-paths), keeping the main chromosomes.
#          NOTE: the original grch38.paths.main file was made by hand and the
#          exact command was not recorded. This is a reconstruction; compare its
#          output with the original file before relying on it.
# Input:   ${DATA_DIR}/graph/hprc-v1.1-mc-grch38.d9.gbz
# Output:  ${DATA_DIR}/graph/grch38.paths.main (one path name per line)
# Usage:   bash scripts/02_align/make_ref_paths.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
activate_env "${ENV_VG:-}"
require_cmd vg grep
require_file "${GRAPH_PREFIX}.gbz"

vg paths -x "${GRAPH_PREFIX}.gbz" -L -Q GRCh38 \
  | grep -E '#chr([0-9]+|X|Y|M)$' > "${GRAPH_REF_PATHS}"
require_file "${GRAPH_REF_PATHS}"
log "Wrote $(wc -l < "${GRAPH_REF_PATHS}") reference paths to ${GRAPH_REF_PATHS}"
