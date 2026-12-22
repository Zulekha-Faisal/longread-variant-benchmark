#!/usr/bin/env bash
# =============================================================================
# sniffles.sh
# What:    Calls structural variants from ONT reads with Sniffles2 2.8.1.
# Input:   route (hg38 or graph); the ONT BAM for that route; ${REF}
# Output:  ${WORK_DIR}/ont/ont_sv_<route>.vcf.gz
# Usage:   bash scripts/04_call_sv/sniffles.sh <hg38|graph>
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform ont
route="${1:-}"
bam=$(route_bam "${route}")
activate_env "${ENV_SNIFFLES:-}"
require_cmd sniffles
require_file "${REF}" "${bam}"

out="${PLATFORM_DIR}/ont_sv_${route}.vcf.gz"
sniffles --input "${bam}" --reference "${REF}" --vcf "${out}" --threads "${THREADS}"
require_file "${out}"
log "Done: ${out}"
