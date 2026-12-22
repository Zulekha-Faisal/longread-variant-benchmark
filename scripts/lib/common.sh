#!/usr/bin/env bash
# =============================================================================
# common.sh: shared setup sourced by every pipeline script.
# What it does: turns on strict error handling, loads config/config.sh and
#   config/sources.sh, defines the standard file layout and small helpers.
# Expects: config/config.sh (copy of config/config.example.sh), or LRVB_CONFIG.
# Produces: nothing on disk; only variables and functions for the caller.
# =============================================================================
set -Eeuo pipefail


REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONFIG_FILE="${LRVB_CONFIG:-${REPO_DIR}/config/config.sh}"

log() { echo "[$(date '+%F %T')] $*" >&2; }
die() { echo "[$(date '+%F %T')] ERROR: $*" >&2; exit 1; }
# shellcheck disable=SC2154  # _rc is set inside the trap itself
trap '_rc=$?; echo "[$(date "+%F %T")] ERROR: command or pipeline \"${BASH_COMMAND}\" failed with exit code ${_rc} (line ${LINENO} of $(basename "$0"))" >&2' ERR

[[ -f "${CONFIG_FILE}" ]] || die "Config file not found: ${CONFIG_FILE}. Run: cp config/config.example.sh config/config.sh and edit it."
# shellcheck source=/dev/null
source "${CONFIG_FILE}"
# shellcheck source=../../config/sources.sh
source "${REPO_DIR}/config/sources.sh"

require_vars() { local v; for v in "$@"; do [[ -n "${!v:-}" ]] || die "Variable ${v} is not set in ${CONFIG_FILE}"; done; }
require_file() { local f; for f in "$@"; do [[ -s "${f}" ]] || die "Required file missing or empty: ${f}"; done; }
require_cmd()  { local c; for c in "$@"; do command -v "${c}" >/dev/null 2>&1 || die "Command not found on PATH: ${c}"; done; }

require_vars DATA_DIR WORK_DIR
[[ "${DATA_DIR}" != /path/to/* && "${WORK_DIR}" != /path/to/* ]] || die "Edit DATA_DIR and WORK_DIR in ${CONFIG_FILE} first."
TMP_DIR="${TMP_DIR:-${WORK_DIR}/tmp}"
THREADS="${SLURM_CPUS_PER_TASK:-${THREADS:-4}}"
mkdir -p "${DATA_DIR}" "${WORK_DIR}" "${TMP_DIR}"

# Make conda usable in non-interactive shells, if a setup command is given.
_conda_ready=0
_init_conda() {
  [[ ${_conda_ready} -eq 1 ]] && return 0
  if [[ -n "${CONDA_SETUP:-}" ]]; then eval "${CONDA_SETUP}"; fi
  command -v conda >/dev/null 2>&1 || die "conda not found. Set CONDA_SETUP in ${CONFIG_FILE}, or leave the ENV_* values empty to use tools on PATH."
  eval "$(conda shell.bash hook)"
  _conda_ready=1
}
# activate_env <env name or prefix> [stack]
# An empty name means "use tools already on PATH". "stack" keeps the current env active too.
activate_env() {
  local env="${1:-}" mode="${2:-}"
  [[ -z "${env}" ]] && return 0
  _init_conda
  set +u
  if [[ "${mode}" == "stack" ]]; then conda activate --stack "${env}"; else conda activate "${env}"; fi
  set -u
  log "Activated environment: ${env}"
}

# --- Standard file layout -----------------------------------------------------
REF="${DATA_DIR}/reference/GRCh38_no_alt_analysis_set.fasta"
TRUTH_SMALL_VCF="${DATA_DIR}/truth/HG002_GRCh38_1_22_v4.2.1_benchmark.vcf.gz"
TRUTH_SMALL_BED="${DATA_DIR}/truth/HG002_GRCh38_1_22_v4.2.1_benchmark_noinconsistent.bed"
TRUTH_SV_VCF="${DATA_DIR}/truth_sv/HG002_GRCh38_v5.0q_stvar.vcf.gz"
TRUTH_SV_BED="${DATA_DIR}/truth_sv/HG002_GRCh38_v5.0q_stvar.benchmark.bed"
GRAPH_DIR="${DATA_DIR}/graph"
GRAPH_BASENAME="hprc-v1.1-mc-grch38.d9"
GRAPH_PREFIX="${GRAPH_DIR}/${GRAPH_BASENAME}"
GRAPH_REF_PATHS="${GRAPH_DIR}/grch38.paths.main"

# set_platform <hifi|ont>: defines the per-platform paths and tool presets.
set_platform() {
  PLATFORM="${1:-}"
  case "${PLATFORM}" in
    hifi)
      RAW_BAM="${DATA_DIR}/t2t/hifi/hg002v1.0.1_hifi_revio_pbmay24.pri.bam"
      MM2_PRESET="map-hifi"
      MM2_EXTRA="-Y"          # soft-clip supplementary alignments, needed by Sawfish
      GIRAFFE_PRESET="hifi"
      DV_MODEL="PACBIO"
      GIRAFFE_ARRAY="${GIRAFFE_ARRAY_HIFI:-0-3}" ;;
    ont)
      RAW_BAM="${DATA_DIR}/t2t/ont/all_pass.vhg002v1.pri.bam"
      MM2_PRESET="map-ont"
      MM2_EXTRA=""
      GIRAFFE_PRESET="r10"
      DV_MODEL="ONT_R104"
      GIRAFFE_ARRAY="${GIRAFFE_ARRAY_ONT:-0-2}" ;;
    *) die "Platform must be 'hifi' or 'ont' (got '${PLATFORM}')" ;;
  esac
  PLATFORM_DIR="${WORK_DIR}/${PLATFORM}"
  FASTQ_FULL="${WORK_DIR}/reads/hg002_${PLATFORM}_full.fastq"
  FASTQ_20X="${WORK_DIR}/reads/${PLATFORM}_20x.fastq"
  BAM_HG38="${PLATFORM_DIR}/${PLATFORM}_20x_hg38.sorted.bam"
  BAM_GRAPH="${PLATFORM_DIR}/${PLATFORM}_20x_giraffe.sorted.bam"
  CHUNK_DIR="${WORK_DIR}/graph_chunks/${PLATFORM}"
  mkdir -p "${PLATFORM_DIR}" "${WORK_DIR}/reads"
}

# route_bam <hg38|graph>: prints the BAM for the current platform and route.
route_bam() {
  case "${1:-}" in
    hg38)  echo "${BAM_HG38}" ;;
    graph) echo "${BAM_GRAPH}" ;;
    *) die "Route must be 'hg38' or 'graph' (got '${1:-}')" ;;
  esac
}
