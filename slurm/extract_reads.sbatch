#!/bin/bash
#SBATCH --job-name=extract_reads
#SBATCH --cpus-per-task=12
#SBATCH --mem=16G
#SBATCH --time=06:00:00
#SBATCH --output=logs/%x_%j.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/01_subsample/extract_reads.sh
# Submit from the repository root:
#   sbatch slurm/extract_reads.sbatch <hifi|ont>
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/01_subsample/extract_reads.sh ]] || { echo "ERROR: scripts/01_subsample/extract_reads.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/01_subsample/extract_reads.sh "$@"
