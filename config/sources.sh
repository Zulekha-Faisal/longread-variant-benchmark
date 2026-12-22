#!/usr/bin/env bash
# =============================================================================
# sources.sh: public download locations for every input. No credentials needed.
# Sourced by scripts/lib/common.sh. Edit only if a file moves.
# =============================================================================

# T2T HG002 reads (human-pangenomics bucket, read with --no-sign-request)
T2T_MAPPING_S3="s3://human-pangenomics/T2T/HG002/assemblies/polishing/HG002/v1.0/mapping"
HIFI_BAM_S3="${T2T_MAPPING_S3}/hifi_revio_pbmay24/hg002v1.0.1_hifi_revio_pbmay24.pri.bam"
ONT_BAM_S3="${T2T_MAPPING_S3}/epi2me_q28/all_pass.vhg002v1.pri.bam"

# GRCh38 no-alt analysis set
GRCH38_URL="https://ftp.ncbi.nlm.nih.gov/genomes/all/GCA/000/001/405/GCA_000001405.15_GRCh38/seqs_for_alignment_pipelines.ucsc_ids/GCA_000001405.15_GRCh38_no_alt_analysis_set.fna.gz"

# GIAB truth sets
GIAB_HG002="https://ftp-trace.ncbi.nlm.nih.gov/ReferenceSamples/giab/release/AshkenazimTrio/HG002_NA24385_son"
GIAB_V421_DIR="${GIAB_HG002}/NISTv4.2.1/GRCh38"
GIAB_V50Q_DIR="${GIAB_HG002}/v5.0q"   # check the README there for the exact sub-folder

# HPRC v1.1 Minigraph-Cactus GRCh38 graph, allele-frequency filtered (d9)
# Listed at https://github.com/human-pangenomics/hpp_pangenome_resources
HPRC_GRAPH_URL="https://s3-us-west-2.amazonaws.com/human-pangenomics/pangenomes/freeze/freeze1/minigraph-cactus/hprc-v1.1-mc-grch38/hprc-v1.1-mc-grch38.d9.gbz"
