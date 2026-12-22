#!/bin/bash
#SBATCH --job-name=subsample_hifi
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --time=04:00:00
#SBATCH --output=logs/%x_%j.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/01_subsample/subsample_hifi.sh
# Submit from the repository root:
#   sbatch slurm/subsample_hifi.sbatch
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/01_subsample/subsample_hifi.sh ]] || { echo "ERROR: scripts/01_subsample/subsample_hifi.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/01_subsample/subsample_hifi.sh "$@"
