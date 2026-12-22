#!/usr/bin/env bash
# =============================================================================
# hifiasm.sh
# What:    Builds a phased diploid de novo assembly from the 20x HiFi reads with
#          hifiasm 0.25.0 (no trio or Hi-C data), producing hap1 and hap2.
# Input:   ${WORK_DIR}/reads/hifi_20x.fastq
# Output:  ${WORK_DIR}/assembly/hg002_hifi.bp.hap1.p_ctg.gfa and .hap2.p_ctg.gfa
#          (plus the other hifiasm outputs)
# Usage:   bash scripts/05_assembly/hifiasm.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
set_platform hifi
activate_env "${ENV_HIFIASM:-}"
require_cmd hifiasm
require_file "${FASTQ_20X}"
asm_dir="${WORK_DIR}/assembly"
mkdir -p "${asm_dir}"

hifiasm -o "${asm_dir}/hg002_hifi" -t "${THREADS}" "${FASTQ_20X}"
require_file "${asm_dir}/hg002_hifi.bp.hap1.p_ctg.gfa" "${asm_dir}/hg002_hifi.bp.hap2.p_ctg.gfa"
log "Done: ${asm_dir}"
