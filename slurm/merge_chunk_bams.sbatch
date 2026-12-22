#!/bin/bash
#SBATCH --job-name=merge_chunk_bams
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=04:00:00
#SBATCH --output=logs/%x_%j.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/02_align/merge_chunk_bams.sh
# Submit from the repository root:
#   sbatch slurm/merge_chunk_bams.sbatch <hifi|ont>
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/02_align/merge_chunk_bams.sh ]] || { echo "ERROR: scripts/02_align/merge_chunk_bams.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/02_align/merge_chunk_bams.sh "$@"
