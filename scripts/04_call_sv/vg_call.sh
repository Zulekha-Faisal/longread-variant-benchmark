#!/usr/bin/env bash
# =============================================================================
# vg_call.sh
# What:    Calls variants directly from the native ONT graph alignment: vg pack
#          builds read support (min MAPQ 5), then vg call genotypes the graph's
#          variant sites for HG002, reported against the GRCh38 paths.
# Input:   ${WORK_DIR}/ont/ont_giraffe.gam (from giraffe_gam_ont.sh); graph GBZ
# Output:  ${WORK_DIR}/ont/ont_giraffe.pack
#          ${WORK_DIR}/ont/ont_vgcall.vcf.gz (+ .tbi)
# Usage:   bash scripts/04_call_sv/vg_call.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform ont
activate_env "${ENV_LONGREAD:-}"
activate_env "${ENV_VG:-}" stack
require_cmd vg bgzip tabix
require_vars SAMPLE
gam="${PLATFORM_DIR}/ont_giraffe.gam"
pack="${PLATFORM_DIR}/ont_giraffe.pack"
vcf="${PLATFORM_DIR}/ont_vgcall.vcf.gz"
require_file "${gam}" "${GRAPH_PREFIX}.gbz"
export OMP_NUM_THREADS="${THREADS}"

log "vg pack"
vg pack -x "${GRAPH_PREFIX}.gbz" -g "${gam}" -Q 5 -t "${THREADS}" -o "${pack}"
require_file "${pack}"

log "vg call"
vg call "${GRAPH_PREFIX}.gbz" -k "${pack}" -s "${SAMPLE}" -S GRCh38 -t "${THREADS}" \
  | bgzip > "${vcf}"
tabix -p vcf "${vcf}"

log "Variant count: $(zcat "${vcf}" | grep -vc '^#' || true)"
log "Contig names used (first records): $(zcat "${vcf}" | grep -v '^#' | cut -f1 | uniq | head -5 | tr '\n' ' ' || true)"
