#!/usr/bin/env bash
# =============================================================================
# download_giab_v50q_and_graph.sh
# What:    Downloads the GIAB v5.0q HG002 structural-variant benchmark and the
#          HPRC v1.1 Minigraph-Cactus GRCh38 graph (d9 filtered GBZ).
#          NOTE: in the original run these files were fetched by hand; this
#          script was written afterwards so the repository is complete. Check
#          the file names against the GIAB v5.0q README if the download fails.
# Input:   none (public GIAB FTP and HPRC S3 bucket over HTTPS).
# Output:  ${DATA_DIR}/truth_sv/HG002_GRCh38_v5.0q_stvar.vcf.gz (+ .tbi)
#          ${DATA_DIR}/truth_sv/HG002_GRCh38_v5.0q_stvar.benchmark.bed
#          ${DATA_DIR}/graph/hprc-v1.1-mc-grch38.d9.gbz
# Usage:   bash scripts/00_download/download_giab_v50q_and_graph.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
require_cmd curl

mkdir -p "${DATA_DIR}/truth_sv" "${GRAPH_DIR}"

log "Downloading GIAB v5.0q SV benchmark"
for f in HG002_GRCh38_v5.0q_stvar.vcf.gz \
         HG002_GRCh38_v5.0q_stvar.vcf.gz.tbi \
         HG002_GRCh38_v5.0q_stvar.benchmark.bed; do
  curl -fsSL "${GIAB_V50Q_DIR}/${f}" -o "${DATA_DIR}/truth_sv/${f}"
done

log "Downloading HPRC v1.1 d9 graph"
curl -fsSL "${HPRC_GRAPH_URL}" -o "${GRAPH_PREFIX}.gbz"

require_file "${TRUTH_SV_VCF}" "${TRUTH_SV_BED}" "${GRAPH_PREFIX}.gbz"
log "GIAB v5.0q and graph downloads complete"
