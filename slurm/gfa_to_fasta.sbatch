#!/bin/bash
#SBATCH --job-name=gfa_to_fasta
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --time=02:00:00
#SBATCH --output=logs/%x_%j.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/05_assembly/gfa_to_fasta.sh
# Submit from the repository root:
#   sbatch slurm/gfa_to_fasta.sbatch
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/05_assembly/gfa_to_fasta.sh ]] || { echo "ERROR: scripts/05_assembly/gfa_to_fasta.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/05_assembly/gfa_to_fasta.sh "$@"
