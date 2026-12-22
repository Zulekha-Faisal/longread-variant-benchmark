#!/bin/bash
#SBATCH --job-name=download_reference_giab_v421
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=06:00:00
#SBATCH --output=logs/%x_%j.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/00_download/download_reference_and_giab_v421.sh
# Submit from the repository root:
#   sbatch slurm/download_reference_giab_v421.sbatch
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/00_download/download_reference_and_giab_v421.sh ]] || { echo "ERROR: scripts/00_download/download_reference_and_giab_v421.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/00_download/download_reference_and_giab_v421.sh "$@"
