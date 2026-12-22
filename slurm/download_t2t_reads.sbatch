#!/bin/bash
#SBATCH --job-name=download_t2t_reads
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=12:00:00
#SBATCH --output=logs/%x_%j.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/00_download/download_t2t_reads.sh
# Submit from the repository root:
#   sbatch slurm/download_t2t_reads.sbatch
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/00_download/download_t2t_reads.sh ]] || { echo "ERROR: scripts/00_download/download_t2t_reads.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/00_download/download_t2t_reads.sh "$@"
