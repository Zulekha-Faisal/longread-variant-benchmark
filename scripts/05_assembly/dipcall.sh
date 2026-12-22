#!/usr/bin/env bash
# =============================================================================
# dipcall.sh
# What:    Aligns the two haplotype assemblies to GRCh38 and calls every
#          difference with dipcall 0.3, giving a diploid VCF (SNPs, indels, SVs).
# Input:   ${WORK_DIR}/assembly/hg002_hifi.hap1.fasta and .hap2.fasta; ${REF}
# Output:  ${WORK_DIR}/assembly/hg002_dipcall.dip.vcf.gz (plus dip.bed and BAMs)
# Usage:   bash scripts/05_assembly/dipcall.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
activate_env "${ENV_DIPCALL:-}"
require_cmd run-dipcall make
asm_dir="${WORK_DIR}/assembly"
hap1="${asm_dir}/hg002_hifi.hap1.fasta"
hap2="${asm_dir}/hg002_hifi.hap2.fasta"
prefix="${asm_dir}/hg002_dipcall"
require_file "${REF}" "${hap1}" "${hap2}"

run-dipcall -t "${THREADS}" "${prefix}" "${REF}" "${hap1}" "${hap2}" > "${prefix}.mak"
make -j2 -f "${prefix}.mak"
require_file "${prefix}.dip.vcf.gz"
log "Variant count: $(zcat "${prefix}.dip.vcf.gz" | grep -vc '^#' || true)"
