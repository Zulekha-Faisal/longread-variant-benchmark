#!/bin/bash
#SBATCH --job-name=normalize_sv_vcf
#SBATCH --cpus-per-task=2
#SBATCH --mem=16G
#SBATCH --time=02:00:00
#SBATCH --output=logs/%x_%j.log
# -----------------------------------------------------------------------------
# SLURM job for scripts/04_call_sv/normalize_sv_vcf.sh
# Submit from the repository root:
#   sbatch slurm/normalize_sv_vcf.sbatch [options] <in.vcf.gz> <out.vcf.gz>
# Account and partition are not set here. Add them on the command line
# (sbatch -A <account> -p <partition> ...) or export SBATCH_ACCOUNT and
# SBATCH_PARTITION in your shell. Resources are what the original run used.
# -----------------------------------------------------------------------------
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?run this with sbatch from the repository root}"
[[ -f scripts/04_call_sv/normalize_sv_vcf.sh ]] || { echo "ERROR: scripts/04_call_sv/normalize_sv_vcf.sh not found; submit from the repository root" >&2; exit 1; }
bash scripts/04_call_sv/normalize_sv_vcf.sh "$@"
