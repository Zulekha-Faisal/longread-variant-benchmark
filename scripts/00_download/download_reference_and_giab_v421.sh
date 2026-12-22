#!/usr/bin/env bash
# =============================================================================
# download_reference_and_giab_v421.sh
# What:    Downloads the GRCh38 no-alt analysis set and the GIAB v4.2.1 HG002
#          small-variant benchmark (VCF, index, benchmark regions BED), then
#          indexes the reference with samtools faidx.
# Input:   none (public NCBI FTP over HTTPS).
# Output:  ${DATA_DIR}/reference/GRCh38_no_alt_analysis_set.fasta (+ .fai)
#          ${DATA_DIR}/truth/HG002_GRCh38_1_22_v4.2.1_benchmark.vcf.gz (+ .tbi)
#          ${DATA_DIR}/truth/HG002_GRCh38_1_22_v4.2.1_benchmark_noinconsistent.bed
# Usage:   bash scripts/00_download/download_reference_and_giab_v421.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
activate_env "${ENV_LONGREAD:-}"
require_cmd curl gunzip samtools

mkdir -p "${DATA_DIR}/reference" "${DATA_DIR}/truth"

log "Downloading GRCh38 no-alt analysis set"
curl -fsSL "${GRCH38_URL}" | gunzip > "${REF}"
samtools faidx "${REF}"

log "Downloading GIAB v4.2.1 small-variant benchmark"
for f in HG002_GRCh38_1_22_v4.2.1_benchmark.vcf.gz \
         HG002_GRCh38_1_22_v4.2.1_benchmark.vcf.gz.tbi \
         HG002_GRCh38_1_22_v4.2.1_benchmark_noinconsistent.bed; do
  curl -fsSL "${GIAB_V421_DIR}/${f}" -o "${DATA_DIR}/truth/${f}"
done

require_file "${REF}" "${REF}.fai" "${TRUTH_SMALL_VCF}" "${TRUTH_SMALL_BED}"
log "Reference and GIAB v4.2.1 downloads complete"
