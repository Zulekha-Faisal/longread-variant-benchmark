#!/usr/bin/env bash
# =============================================================================
# deepvariant.sh
# What:    Calls SNPs and indels on chr20 with DeepVariant 1.6.1 (Singularity),
#          using the PACBIO model for HiFi and ONT_R104 for ONT.
# Input:   platform (hifi or ont); route (hg38 or graph); the matching BAM from
#          02_align; ${REF}; ${DV_SIF}
# Output:  ${WORK_DIR}/<platform>/deepvariant_<route>_chr20/<platform>_<route>_chr20.vcf.gz
# Usage:   bash scripts/03_call_small/deepvariant.sh <hifi|ont> <hg38|graph>
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform "${1:-}"
route="${2:-}"
bam=$(route_bam "${route}")
require_vars DV_SIF SMALL_VARIANT_REGION
require_cmd "${SINGULARITY_BIN:-singularity}"
require_file "${DV_SIF}" "${REF}" "${REF}.fai" "${bam}"

outdir="${PLATFORM_DIR}/deepvariant_${route}_${SMALL_VARIANT_REGION}"
mkdir -p "${outdir}"
log "DeepVariant (${DV_MODEL}) on ${bam}, region ${SMALL_VARIANT_REGION}"
"${SINGULARITY_BIN:-singularity}" exec --bind "$(dirname "${REF}")","${WORK_DIR}" "${DV_SIF}" \
  /opt/deepvariant/bin/run_deepvariant \
  --model_type="${DV_MODEL}" \
  --ref="${REF}" \
  --reads="${bam}" \
  --regions="${SMALL_VARIANT_REGION}" \
  --output_vcf="${outdir}/${PLATFORM}_${route}_${SMALL_VARIANT_REGION}.vcf.gz" \
  --intermediate_results_dir="${outdir}/intermediate" \
  --num_shards="${THREADS}"
require_file "${outdir}/${PLATFORM}_${route}_${SMALL_VARIANT_REGION}.vcf.gz"
log "Done: ${outdir}"
