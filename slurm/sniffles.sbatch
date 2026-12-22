#!/bin/bash
#SBATCH --job-name=sniffles
#SBATCH --cpus-per-task=12
#SBATCH --mem=32G
#SBATCH --time=06:00:00
#SBATCH --output=logs/%x_%j.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/04_call_sv/sniffles.sh
# Submit from the repository root:
#   sbatch slurm/sniffles.sbatch <hg38|graph>
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/04_call_sv/sniffles.sh ]] || { echo "ERROR: scripts/04_call_sv/sniffles.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/04_call_sv/sniffles.sh "$@"
