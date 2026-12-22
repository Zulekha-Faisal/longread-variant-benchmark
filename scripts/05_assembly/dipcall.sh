#!/usr/bin/env bash
# =============================================================================
# dipcall.sh
# What:    Aligns the two haplotype assemblies to GRCh38 and calls every
#          difference with dipcall 0.3, giving a diploid VCF (SNPs, indels, SVs).
#          dipcall works in two parts: run-dipcall writes a Makefile with all
#          the commands, and `make` then runs them.
#          Sex chromosomes: HG002 is male. dipcall only treats chrX/chrY as
#          haploid outside the pseudoautosomal regions if given a PAR BED with -x
#          (hs38.PAR.bed, shipped with dipcall). The reported results were made
#          WITHOUT it, so DIPCALL_PAR_BED is empty by default to reproduce them.
#          This does not affect small variants (scored on chr20 only) but can
#          affect SV calls on chrX/chrY.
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

par_arg=()
if [[ -n "${DIPCALL_PAR_BED:-}" ]]; then
  require_file "${DIPCALL_PAR_BED}"
  par_arg=(-x "${DIPCALL_PAR_BED}")
  log "Using PAR BED for male sex chromosomes: ${DIPCALL_PAR_BED}"
fi
# Step 1: write the Makefile. Step 2: run it (two jobs in parallel, as in the original run).
run-dipcall "${par_arg[@]}" -t "${THREADS}" "${prefix}" "${REF}" "${hap1}" "${hap2}" > "${prefix}.mak"
make -j2 -f "${prefix}.mak"
require_file "${prefix}.dip.vcf.gz"
log "Variant count: $(zcat "${prefix}.dip.vcf.gz" | grep -vc '^#' || true)"
