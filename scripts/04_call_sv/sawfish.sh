#!/usr/bin/env bash
# =============================================================================
# sawfish.sh
# What:    Calls structural variants from HiFi reads with Sawfish 2.2.1
#          (discover, then joint-call), using the expected copy-number and
#          CNV-excluded-region files shipped with Sawfish. HiFi only: Sawfish
#          does not support ONT data.
# Input:   route (hg38 or graph); the HiFi BAM for that route; ${REF};
#          SAWFISH_BIN, SAWFISH_EXPECTED_CN, SAWFISH_CNV_EXCLUDED from config
# Output:  ${WORK_DIR}/hifi/sawfish_<route>_calls/genotyped.sv.vcf.gz
# Usage:   bash scripts/04_call_sv/sawfish.sh <hg38|graph>
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform hifi
route="${1:-}"
bam=$(route_bam "${route}")
require_vars SAWFISH_BIN SAWFISH_EXPECTED_CN SAWFISH_CNV_EXCLUDED
require_file "${SAWFISH_BIN}" "${SAWFISH_EXPECTED_CN}" "${SAWFISH_CNV_EXCLUDED}" "${REF}" "${bam}"

disc="${PLATFORM_DIR}/sawfish_${route}_discover"
calls="${PLATFORM_DIR}/sawfish_${route}_calls"
"${SAWFISH_BIN}" --version
"${SAWFISH_BIN}" discover --bam "${bam}" --ref "${REF}" \
  --expected-cn "${SAWFISH_EXPECTED_CN}" --cnv-excluded-regions "${SAWFISH_CNV_EXCLUDED}" \
  --output-dir "${disc}" --threads "${THREADS}"
"${SAWFISH_BIN}" joint-call --sample "${disc}" \
  --output-dir "${calls}" --threads "${THREADS}"
require_file "${calls}/genotyped.sv.vcf.gz"
log "Done: ${calls}/genotyped.sv.vcf.gz"
