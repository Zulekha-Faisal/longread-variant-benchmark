#!/usr/bin/env bash
# =============================================================================
# gfa_to_fasta.sh
# What:    Converts the two hifiasm haplotype contig graphs (GFA) to FASTA by
#          writing out each segment (S) line, the standard hifiasm recipe.
#          NOTE: the original conversion command was not saved in a script;
#          this follows the standard method from the hifiasm documentation.
# Input:   ${WORK_DIR}/assembly/hg002_hifi.bp.hap{1,2}.p_ctg.gfa
# Output:  ${WORK_DIR}/assembly/hg002_hifi.hap1.fasta and hg002_hifi.hap2.fasta
# Usage:   bash scripts/05_assembly/gfa_to_fasta.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
require_cmd awk
asm_dir="${WORK_DIR}/assembly"
for hap in hap1 hap2; do
  gfa="${asm_dir}/hg002_hifi.bp.${hap}.p_ctg.gfa"
  fa="${asm_dir}/hg002_hifi.${hap}.fasta"
  require_file "${gfa}"
  awk '$1 == "S" { print ">" $2; print $3 }' "${gfa}" > "${fa}"
  require_file "${fa}"
  log "${hap}: $(grep -c '^>' "${fa}") contigs written to ${fa}"
done
