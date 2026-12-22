#!/bin/bash
#SBATCH --job-name=deepvariant
#SBATCH --cpus-per-task=12
#SBATCH --mem=64G
#SBATCH --time=12:00:00
#SBATCH --output=logs/%x_%j.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/03_call_small/deepvariant.sh
# Submit from the repository root:
#   sbatch slurm/deepvariant.sbatch <hifi|ont> <hg38|graph>
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/03_call_small/deepvariant.sh ]] || { echo "ERROR: scripts/03_call_small/deepvariant.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/03_call_small/deepvariant.sh "$@"
