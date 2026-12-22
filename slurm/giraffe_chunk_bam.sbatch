#!/bin/bash
#SBATCH --job-name=giraffe_chunk_bam
#SBATCH --cpus-per-task=12
#SBATCH --mem=100G
#SBATCH --time=12:00:00
#SBATCH --output=logs/%x_%A_%a.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/02_align/giraffe_chunk_bam.sh
# Submit from the repository root:
#   sbatch --array=0-3 slurm/giraffe_chunk_bam.sbatch <hifi|ont>
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/02_align/giraffe_chunk_bam.sh ]] || { echo "ERROR: scripts/02_align/giraffe_chunk_bam.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/02_align/giraffe_chunk_bam.sh "$@"
