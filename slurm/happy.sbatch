#!/bin/bash
#SBATCH --job-name=happy
#SBATCH --cpus-per-task=4
#SBATCH --mem=32G
#SBATCH --time=04:00:00
#SBATCH --output=logs/%x_%j.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/06_benchmark/happy.sh
# Submit from the repository root:
#   sbatch slurm/happy.sbatch <query.vcf.gz> <output_prefix>
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/06_benchmark/happy.sh ]] || { echo "ERROR: scripts/06_benchmark/happy.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/06_benchmark/happy.sh "$@"
