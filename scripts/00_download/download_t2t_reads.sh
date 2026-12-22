#!/usr/bin/env bash
# =============================================================================
# download_t2t_reads.sh
# What:    Downloads the T2T HG002 PacBio HiFi (Revio) and ONT (R10, EPI2ME Q28)
#          BAMs from the public human-pangenomics S3 bucket. Both contain reads
#          aligned to the HG002 Q100 assembly (primary alignments only).
# Input:   none (public bucket, no AWS account needed); needs the aws CLI.
# Output:  ${DATA_DIR}/t2t/hifi/hg002v1.0.1_hifi_revio_pbmay24.pri.bam (~78 GiB)
#          ${DATA_DIR}/t2t/ont/all_pass.vhg002v1.pri.bam (~88 GiB)
# Usage:   bash scripts/00_download/download_t2t_reads.sh
# =============================================================================
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"
activate_env "${ENV_LONGREAD:-}"
require_cmd aws

mkdir -p "${DATA_DIR}/t2t/hifi" "${DATA_DIR}/t2t/ont"
log "Downloading HiFi BAM"
aws --no-sign-request s3 cp "${HIFI_BAM_S3}" "${DATA_DIR}/t2t/hifi/"
log "Downloading ONT BAM"
aws --no-sign-request s3 cp "${ONT_BAM_S3}" "${DATA_DIR}/t2t/ont/"

require_file "${DATA_DIR}/t2t/hifi/$(basename "${HIFI_BAM_S3}")" "${DATA_DIR}/t2t/ont/$(basename "${ONT_BAM_S3}")"
log "T2T read downloads complete"
