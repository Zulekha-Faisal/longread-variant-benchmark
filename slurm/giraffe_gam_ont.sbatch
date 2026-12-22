#!/bin/bash
#SBATCH --job-name=giraffe_gam_ont
#SBATCH --cpus-per-task=16
#SBATCH --mem=100G
#SBATCH --time=24:00:00
#SBATCH --output=logs/%x_%j.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/02_align/giraffe_gam_ont.sh
# Submit from the repository root:
#   sbatch slurm/giraffe_gam_ont.sbatch
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/02_align/giraffe_gam_ont.sh ]] || { echo "ERROR: scripts/02_align/giraffe_gam_ont.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/02_align/giraffe_gam_ont.sh "$@"
