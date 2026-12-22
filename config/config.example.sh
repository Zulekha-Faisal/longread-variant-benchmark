#!/usr/bin/env bash
# =============================================================================
# config.example.sh
# Copy this file to config/config.sh and edit the values for your system.
#   cp config/config.example.sh config/config.sh
# config/config.sh is ignored by git, so your own paths never get committed.
# Every script reads it through scripts/lib/common.sh. To use a different file,
# set LRVB_CONFIG=/path/to/my_config.sh before running a script.
# =============================================================================

# --- Directories --------------------------------------------------------------
# Downloaded inputs: reads, reference, truth sets, pangenome graph.
DATA_DIR="/path/to/data"
# All outputs: FASTQs, BAMs, VCFs, benchmark results.
WORK_DIR="/path/to/work"
# Temporary space for sorting (can be a fast local or scratch disk).
TMP_DIR="${WORK_DIR}/tmp"

# --- Compute ------------------------------------------------------------------
# Threads used when a script is run outside SLURM. Under SLURM the scripts use
# SLURM_CPUS_PER_TASK instead.
THREADS=12

# --- Software environments ----------------------------------------------------
# Command that makes `conda` available in a non-interactive shell, for example
#   CONDA_SETUP='module load Miniconda3'
#   CONDA_SETUP='source "$HOME/miniconda3/etc/profile.d/conda.sh"'
# Leave empty if conda is already on PATH.
CONDA_SETUP=""

# Conda environment names or prefixes (see envs/ for the package lists).
# Leave a value empty to use whatever is already on PATH for that step.
ENV_LONGREAD="longread"   # minimap2, samtools, seqtk, mosdepth, htslib, awscli
ENV_VG="vg"               # vg 1.76.1
ENV_SNIFFLES="sniffles"   # Sniffles2 2.8.1
ENV_HAPPY="happy"         # hap.py 0.3.15 and bcftools 1.17
ENV_HIFIASM="hifiasm"     # hifiasm 0.25.0
ENV_DIPCALL="dipcall"     # dipcall 0.3
ENV_TRUVARI="truvari"     # Truvari 5.5.0

# DeepVariant 1.6.1 container, e.g. built with
#   singularity pull deepvariant_1.6.1.sif docker://google/deepvariant:1.6.1
DV_SIF="/path/to/deepvariant_1.6.1.sif"
SINGULARITY_BIN="singularity"   # or "apptainer"

# Sawfish 2.2.1 release (binary plus the annotation files shipped with it).
SAWFISH_BIN="/path/to/sawfish-v2.2.1/bin/sawfish"
SAWFISH_EXPECTED_CN="/path/to/sawfish-v2.2.1/data/expected_cn/expected_cn.hg38.XY.bed"
SAWFISH_CNV_EXCLUDED="/path/to/sawfish-v2.2.1/data/cnv_excluded_regions/annotation_and_common_cnv.hg38.bed.gz"

# dipcall PAR BED for a male sample (hs38.PAR.bed from the dipcall package).
# Empty = as in the reported results (no PAR file). Set it to treat chrX/chrY
# correctly as haploid outside the pseudoautosomal regions.
DIPCALL_PAR_BED=""

# --- Sample settings ----------------------------------------------------------
SAMPLE="HG002"
SEED=42                         # same seed for both platforms
HIFI_SUBSAMPLE_FRACTION=0.3     # fraction of Revio reads kept (gave 19.61x)
ONT_TARGET_COVERAGE=20          # ONT fraction is computed from the real base count
GENOME_SIZE=3100000000          # genome size used for that calculation
SMALL_VARIANT_REGION="chr20"    # small variants are called and scored here only
FASTQ_CHUNK_LINES=4000000       # 1,000,000 reads per Giraffe chunk
# SLURM array ranges for chunked Giraffe; must match the number of chunks that
# split_fastq.sh produces (0-3 = four chunks for HiFi, 0-2 = three for ONT at 20x).
GIRAFFE_ARRAY_HIFI="0-3"
GIRAFFE_ARRAY_ONT="0-2"
