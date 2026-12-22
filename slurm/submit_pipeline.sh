#!/usr/bin/env bash
# =============================================================================
# submit_pipeline.sh
# What:    Submits every job of the benchmark to SLURM in the right order, using
#          job dependencies (afterok), so each step starts only after the steps
#          it needs have finished successfully. A failed job stops everything
#          that depends on it. All 16 configurations are produced.
# Input:   config/config.sh; run from the repository root on a SLURM login node.
#          Optional environment variables:
#            SKIP_DOWNLOADS=1  inputs are already in DATA_DIR; skip the download jobs
#            SKIP_INDEX=1      Giraffe indexes and grch38.paths.main already exist
#            DRY_RUN=1         print the sbatch commands without submitting
#            plus SBATCH_ACCOUNT / SBATCH_PARTITION, which sbatch reads itself.
# Output:  SLURM jobs; logs in logs/; results in ${WORK_DIR}/benchmark/.
#          When all jobs finish, run scripts/06_benchmark/summarise_results.sh
# Usage:   bash slurm/submit_pipeline.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../scripts/lib/common.sh"
cd "${REPO_DIR}" || die "Cannot cd to ${REPO_DIR}"
mkdir -p logs
[[ "${DRY_RUN:-0}" == 1 ]] || require_cmd sbatch

_fake_id=1000
# sub <variable name> "<dependency ids separated by spaces>" <sbatch arguments...>
sub() {
  local var="$1" deps="$2"; shift 2
  local dep_arg=() id
  deps="$(echo "${deps}" | xargs)"
  [[ -n "${deps}" ]] && dep_arg=(--dependency="afterok:${deps// /:}")
  if [[ "${DRY_RUN:-0}" == 1 ]]; then
    _fake_id=$((_fake_id + 1)); id="${_fake_id}"
    echo "sbatch --parsable ${dep_arg[*]} $*   -> ${id}"
  else
    id="$(sbatch --parsable "${dep_arg[@]}" "$@")" || die "sbatch failed for: $*"
    id="${id%%;*}"
    log "${var} -> job ${id}"
  fi
  printf -v "${var}" '%s' "${id}"
}

W="${WORK_DIR}"; B="${WORK_DIR}/benchmark"; R="${SMALL_VARIANT_REGION}"

# --- 00 downloads -------------------------------------------------------------
DL_READS=""; DL_REF=""; DL_SV=""
if [[ "${SKIP_DOWNLOADS:-0}" != 1 ]]; then
  sub DL_READS "" slurm/download_t2t_reads.sbatch
  sub DL_REF   "" slurm/download_reference_giab_v421.sbatch
  sub DL_SV    "" slurm/download_giab_v50q_graph.sbatch
fi

# --- 01 reads -----------------------------------------------------------------
sub EX_HIFI "${DL_READS}" slurm/extract_reads.sbatch hifi
sub EX_ONT  "${DL_READS}" slurm/extract_reads.sbatch ont
sub SS_HIFI "${EX_HIFI}"  slurm/subsample_hifi.sbatch
sub SS_ONT  "${EX_ONT}"   slurm/subsample_ont.sbatch

# --- 02 alignment -------------------------------------------------------------
IDX=""; PATHS=""
if [[ "${SKIP_INDEX:-0}" != 1 ]]; then
  sub IDX   "${DL_SV}" slurm/build_giraffe_index.sbatch
  sub PATHS "${DL_SV}" slurm/make_ref_paths.sbatch
fi
sub AL_HIFI "${SS_HIFI} ${DL_REF}" slurm/align_hg38.sbatch hifi
sub AL_ONT  "${SS_ONT} ${DL_REF}"  slurm/align_hg38.sbatch ont
sub SP_HIFI "${SS_HIFI}" slurm/split_fastq.sbatch hifi
sub SP_ONT  "${SS_ONT}"  slurm/split_fastq.sbatch ont
sub GI_HIFI "${SP_HIFI} ${IDX} ${PATHS}" --array="${GIRAFFE_ARRAY_HIFI}" slurm/giraffe_chunk_bam.sbatch hifi
sub GI_ONT  "${SP_ONT} ${IDX} ${PATHS}"  --array="${GIRAFFE_ARRAY_ONT}"  slurm/giraffe_chunk_bam.sbatch ont
sub GM_HIFI "${GI_HIFI}" slurm/merge_chunk_bams.sbatch hifi
sub GM_ONT  "${GI_ONT}"  slurm/merge_chunk_bams.sbatch ont
sub GAM_ONT "${SS_ONT} ${IDX}" slurm/giraffe_gam_ont.sbatch

# --- 03 small variants (chr20) and hap.py --------------------------------------
sub DV_HH "${AL_HIFI}" slurm/deepvariant.sbatch hifi hg38
sub DV_HG "${GM_HIFI}" slurm/deepvariant.sbatch hifi graph
sub DV_OH "${AL_ONT}"  slurm/deepvariant.sbatch ont hg38
sub DV_OG "${GM_ONT}"  slurm/deepvariant.sbatch ont graph
sub HP_HH "${DV_HH}" slurm/happy.sbatch "${W}/hifi/deepvariant_hg38_${R}/hifi_hg38_${R}.vcf.gz"  "${B}/happy_hifi_hg38"
sub HP_HG "${DV_HG}" slurm/happy.sbatch "${W}/hifi/deepvariant_graph_${R}/hifi_graph_${R}.vcf.gz" "${B}/happy_hifi_graph"
sub HP_OH "${DV_OH}" slurm/happy.sbatch "${W}/ont/deepvariant_hg38_${R}/ont_hg38_${R}.vcf.gz"    "${B}/happy_ont_hg38"
sub HP_OG "${DV_OG}" slurm/happy.sbatch "${W}/ont/deepvariant_graph_${R}/ont_graph_${R}.vcf.gz"   "${B}/happy_ont_graph"

# --- 04 structural variants and Truvari ----------------------------------------
sub SW_H "${AL_HIFI}" slurm/sawfish.sbatch hg38
sub SW_G "${GM_HIFI}" slurm/sawfish.sbatch graph
sub SN_H "${AL_ONT}"  slurm/sniffles.sbatch hg38
sub SN_G "${GM_ONT}"  slurm/sniffles.sbatch graph
sub VC   "${GAM_ONT}" slurm/vg_call.sbatch
sub VN   "${VC}"      slurm/normalize_sv_vcf.sbatch --strip-graph-prefix "${W}/ont/ont_vgcall.vcf.gz" "${W}/ont/ont_vgcall.split.vcf.gz"
sub TV_1 "${SW_H} ${DL_SV}" slurm/truvari.sbatch "${W}/hifi/sawfish_hg38_calls/genotyped.sv.vcf.gz"  "${B}/truvari_hifi_hg38_sawfish"
sub TV_2 "${SW_G} ${DL_SV}" slurm/truvari.sbatch "${W}/hifi/sawfish_graph_calls/genotyped.sv.vcf.gz" "${B}/truvari_hifi_graph_sawfish"
sub TV_3 "${SN_H} ${DL_SV}" slurm/truvari.sbatch "${W}/ont/ont_sv_hg38.vcf.gz"   "${B}/truvari_ont_hg38_sniffles"
sub TV_4 "${SN_G} ${DL_SV}" slurm/truvari.sbatch "${W}/ont/ont_sv_graph.vcf.gz"  "${B}/truvari_ont_graph_sniffles"
sub TV_5 "${VN} ${DL_SV}"   slurm/truvari.sbatch "${W}/ont/ont_vgcall.split.vcf.gz" "${B}/truvari_ont_graph_vgcall"

# --- 05 assembly route ---------------------------------------------------------
sub ASM "${SS_HIFI}" slurm/hifiasm.sbatch
sub GFA "${ASM}"     slurm/gfa_to_fasta.sbatch
sub DIP "${GFA} ${DL_REF}" slurm/dipcall.sbatch
sub HP_A "${DIP}" slurm/happy.sbatch "${W}/assembly/hg002_dipcall.dip.vcf.gz" "${B}/happy_hifi_assembly"
sub DN   "${DIP}" slurm/normalize_sv_vcf.sbatch --exclude-ref-mismatch "${W}/assembly/hg002_dipcall.dip.vcf.gz" "${W}/assembly/hg002_dipcall.split.vcf.gz"
sub TV_6 "${DN} ${DL_SV}" slurm/truvari.sbatch "${W}/assembly/hg002_dipcall.split.vcf.gz" "${B}/truvari_hifi_assembly_dipcall"

log "All jobs submitted. Watch them with: squeue -u \$USER"
log "When they have finished: bash scripts/06_benchmark/summarise_results.sh"
