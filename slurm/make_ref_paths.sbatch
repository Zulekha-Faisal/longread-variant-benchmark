#!/bin/bash
#SBATCH --job-name=make_ref_paths
#SBATCH --cpus-per-task=1
#SBATCH --mem=16G
#SBATCH --time=01:00:00
#SBATCH --output=logs/%x_%j.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/02_align/make_ref_paths.sh
# Submit from the repository root:
#   sbatch slurm/make_ref_paths.sbatch
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/02_align/make_ref_paths.sh ]] || { echo "ERROR: scripts/02_align/make_ref_paths.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/02_align/make_ref_paths.sh "$@"
