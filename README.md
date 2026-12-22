# longread-variant-benchmark

Benchmark of three ways to call variants from long reads on HG002, run on PacBio HiFi and Oxford Nanopore (ONT) data from the T2T project at about 20x coverage.

## Summary

Long reads can be analysed in more than one way. They can be aligned to a single linear reference, aligned to a pangenome graph that already contains common variation from many people, or assembled into the sample's own genome and compared with the reference directly. This repository compares those three routes side by side, on both major long-read platforms, for SNPs, indels and structural variants (SVs, 50 bp and larger). Every call set is scored against the Genome in a Bottle (GIAB) truth sets for HG002: v4.2.1 for small variants and v5.0q for SVs. The aim is to show how much the result depends on the platform, the alignment route and the calling tool, and which combinations work best together. There are 16 platform × route × method configurations in total.

## The three routes

```
                        T2T HG002 reads (HiFi and ONT), subsampled to ~20x
                                              |
        +-------------------------------------+-------------------------------------+
        |                                     |                                     |
  1. LINEAR REFERENCE                  2. PANGENOME GRAPH                    3. DE NOVO ASSEMBLY
  minimap2 -> GRCh38                   vg Giraffe -> HPRC v1.1 d9 graph      hifiasm (HiFi only)
        |                              projected to GRCh38 (BAM)             hap1 + hap2
        |                                |                      |                   |
        |                                |              ONT only: native GAM        |
        |                                |              vg pack + vg call           |
        v                                v                      v                   v
  DeepVariant (small, chr20)     DeepVariant (small, chr20)     SVs           dipcall vs GRCh38
  Sawfish (HiFi SVs)             Sawfish (HiFi SVs)                           (small + SVs)
  Sniffles2 (ONT SVs)            Sniffles2 (ONT SVs)
        |                                |                      |                   |
        +--------------------------------+----------------------+-------------------+
                                              |
                       hap.py vs GIAB v4.2.1 (SNPs, indels; chr20)
                       Truvari vs GIAB v5.0q (SVs; genome-wide)
```

1. **Linear reference:** reads aligned to the GRCh38 no-alt analysis set with minimap2.
2. **Pangenome graph:** reads aligned to the HPRC v1.1 Minigraph-Cactus graph with vg Giraffe, then projected onto GRCh38 coordinates so the standard callers can be used. For ONT, SVs were also called straight from the graph alignment with vg call.
3. **De novo assembly:** HiFi reads assembled into two haplotypes with hifiasm, then compared with GRCh38 using dipcall.

## Data sources

All inputs are public.

| Resource | Description | Location |
|---|---|---|
| HG002 PacBio HiFi (Revio) | T2T project; reads aligned to the HG002 Q100 assembly (hg002v1.0.1), primary alignments, 77.7 GiB | `s3://human-pangenomics/T2T/HG002/assemblies/polishing/HG002/v1.0/mapping/hifi_revio_pbmay24/hg002v1.0.1_hifi_revio_pbmay24.pri.bam` ([browse](https://s3-us-west-2.amazonaws.com/human-pangenomics/index.html?prefix=T2T/HG002/assemblies/polishing/HG002/v1.0/mapping/hifi_revio_pbmay24/)) |
| HG002 ONT (R10, Q28) | T2T project; EPI2ME Q28 reads aligned to the same assembly, primary alignments, 88.3 GiB | `s3://human-pangenomics/T2T/HG002/assemblies/polishing/HG002/v1.0/mapping/epi2me_q28/all_pass.vhg002v1.pri.bam` ([browse](https://s3-us-west-2.amazonaws.com/human-pangenomics/index.html?prefix=T2T/HG002/assemblies/polishing/HG002/v1.0/mapping/epi2me_q28/)) |
| T2T HG002 project | Overview of the Q100 assembly and its data | https://github.com/marbl/HG002 |
| GRCh38 (hg38) | GRCh38 no-alt analysis set | https://ftp.ncbi.nlm.nih.gov/genomes/all/GCA/000/001/405/GCA_000001405.15_GRCh38/seqs_for_alignment_pipelines.ucsc_ids/ |
| HPRC v1.1 pangenome graph | Minigraph-Cactus GRCh38 graph, 90 haplotypes (HG002 not included), allele-frequency filtered "d9" version | https://github.com/human-pangenomics/hpp_pangenome_resources |
| GIAB v4.2.1 | HG002 small-variant benchmark, GRCh38 | https://ftp-trace.ncbi.nlm.nih.gov/ReferenceSamples/giab/release/AshkenazimTrio/HG002_NA24385_son/NISTv4.2.1/GRCh38/ |
| GIAB v5.0q | HG002 structural-variant benchmark, GRCh38 (draft, assembly-based, built from the T2T Q100 assembly) | https://ftp-trace.ncbi.nlm.nih.gov/ReferenceSamples/giab/release/AshkenazimTrio/HG002_NA24385_son/v5.0q/ |

## Software

| Tool | Version | Used for |
|---|---|---|
| [minimap2](https://github.com/lh3/minimap2) | 2.31 | Alignment to hg38 (`-ax map-hifi -Y`, `-ax map-ont`) |
| [vg](https://github.com/vgteam/vg) (Giraffe, autoindex, pack, call) | 1.76.1 | Graph indexing, alignment (`-b hifi`, `-b r10`) and graph-based calling |
| [samtools](https://github.com/samtools/samtools) | 1.24 | FASTQ extraction, sorting, merging, indexing, stats |
| [seqtk](https://github.com/lh3/seqtk) | 1.5-r133 | Subsampling (seed 42) and base counting |
| [mosdepth](https://github.com/brentp/mosdepth) | 0.3.14 | Coverage |
| [DeepVariant](https://github.com/google/deepvariant) | 1.6.1 | Small variants (PACBIO and ONT_R104 models), Singularity image |
| [Sawfish](https://github.com/PacificBiosciences/sawfish) | 2.2.1 | SVs from HiFi |
| [Sniffles2](https://github.com/fritzsedlazeck/Sniffles) | 2.8.1 | SVs from ONT |
| [hifiasm](https://github.com/chhylp123/hifiasm) | 0.25.0 | De novo assembly |
| [dipcall](https://github.com/lh3/dipcall) | 0.3 | Assembly-based variant calling |
| [bcftools](https://github.com/samtools/bcftools) | 1.17 | Splitting multiallelic records, normalising, sorting |
| [hap.py](https://github.com/Illumina/hap.py) | 0.3.15 | Small-variant benchmarking |
| [Truvari](https://github.com/ACEnglish/truvari) | 5.5.0 | SV benchmarking |

Conda environment files with these versions are in `envs/`; the same list is in `config/tool_versions.tsv`.

## How to run

The pipeline is a set of Bash scripts, one per step, plus a SLURM job file for each. It was run on a SLURM cluster; every script can also be run directly with `bash` on a large machine.

**1. Get the code and install the software**

```bash
git clone https://github.com/Zulekha-Faisal/longread-variant-benchmark.git
cd longread-variant-benchmark
for f in envs/*.yml; do conda env create -f "$f"; done
singularity pull deepvariant_1.6.1.sif docker://google/deepvariant:1.6.1
```

Download the Sawfish 2.2.1 release from its GitHub page. It contains the `sawfish` binary and the expected copy-number and CNV-excluded-region files used here.

**2. Configure**

```bash
cp config/config.example.sh config/config.sh
```

Edit `config/config.sh` and set at least:

- `DATA_DIR` (downloaded inputs) and `WORK_DIR` (outputs). Plan for well over 1 TB in total.
- `CONDA_SETUP` if `conda` is not available in batch jobs (for example a `module load` line), and the `ENV_*` environment names if yours differ.
- `DV_SIF` and the three `SAWFISH_*` paths.

`config/config.sh` is ignored by git, so your paths stay private.

**3. Run everything on SLURM**

```bash
export SBATCH_ACCOUNT=<your account> SBATCH_PARTITION=<your partition>   # if your cluster needs them
DRY_RUN=1 bash slurm/submit_pipeline.sh     # show what would be submitted
bash slurm/submit_pipeline.sh               # submit all jobs with dependencies
```

Each job starts only after the jobs it needs have finished successfully, and a failure stops everything downstream. Logs go to `logs/`. Use `SKIP_DOWNLOADS=1` or `SKIP_INDEX=1` if the inputs or the Giraffe indexes already exist.

When everything has finished, collect the numbers:

```bash
bash scripts/06_benchmark/summarise_results.sh   # writes $WORK_DIR/benchmark/benchmark_summary.tsv
```

### Resources per step

The SLURM requests below are what the original run used (set in each `slurm/*.sbatch` file). Wall-clock times are given where they were recorded in the job logs of the original run; the others were not recorded. All runs were at ~20x on one HG002 sample.

| Step | CPUs | Memory | Time limit | Recorded run time |
|---|---:|---:|---:|---|
| Download T2T reads (two BAMs, ~166 GiB) | 4 | 16 GB | 12 h | not recorded |
| Extract reads (samtools fastq) | 12 | 16 GB | 6 h | not recorded |
| Align to hg38 (minimap2), per platform | 12 | 64 GB | 12 h | not recorded |
| Build Giraffe indexes (vg autoindex) | 12 | 300 GB | 24 h | not recorded |
| Giraffe, per chunk of 1M reads (array) | 12 | 100 GB | 12 h | not recorded |
| Giraffe, whole ONT read set to GAM | 16 | 100 GB | 24 h | not recorded |
| DeepVariant, chr20, per platform and route | 12 | 64 GB | 12 h | about 1 h (HiFi, graph route) |
| Sawfish, genome-wide, per route | 12 | 100 GB | 8 h | about 20 min (hg38), 14 min (graph) |
| Sniffles2, genome-wide, per route | 12 | 32 GB | 6 h | not recorded |
| vg pack + vg call (ONT) | 32 | 200 GB | 24 h | not recorded |
| hifiasm (20x HiFi) | 16 | 100 GB | 24 h | not recorded |
| dipcall | 16 | 160 GB | 8 h | not recorded |
| hap.py, chr20 | 4 | 32 GB | 4 h | not recorded |
| Truvari, genome-wide | 1 | 16 GB | 1 h | about 3 min |

The heaviest steps are building the Giraffe indexes (memory), vg call (memory and CPUs), and hifiasm and dipcall. Plan for well over 1 TB of disk for the downloaded BAMs, FASTQs, BAMs and the assembly.

**4. Or run the steps one at a time**

Every step can be submitted alone (`sbatch slurm/<step>.sbatch <args>`) or run directly (`bash scripts/<stage>/<step>.sh <args>`). In order:

| Stage | Step | Arguments |
|---|---|---|
| 00 download | `download_t2t_reads.sh`, `download_reference_and_giab_v421.sh`, `download_giab_v50q_and_graph.sh` | none |
| 01 subsample | `extract_reads.sh` | `hifi` / `ont` |
| | `subsample_hifi.sh`, `subsample_ont.sh` | none |
| 02 align | `align_hg38.sh` | `hifi` / `ont` |
| | `build_giraffe_index.sh`, `make_ref_paths.sh` | none |
| | `split_fastq.sh`, then `giraffe_chunk_bam.sh` (SLURM array, one task per chunk), then `merge_chunk_bams.sh` | `hifi` / `ont` |
| | `giraffe_gam_ont.sh` (native graph alignment for vg call) | none |
| 03 small variants | `deepvariant.sh` | `hifi`/`ont` and `hg38`/`graph` |
| 04 SVs | `sawfish.sh` (HiFi), `sniffles.sh` (ONT) | `hg38` / `graph` |
| | `vg_call.sh`, then `normalize_sv_vcf.sh --strip-graph-prefix` | see script header |
| 05 assembly | `hifiasm.sh`, `gfa_to_fasta.sh`, `dipcall.sh`, then `normalize_sv_vcf.sh --exclude-ref-mismatch` | none / see header |
| 06 benchmark | `happy.sh` (small variants), `truvari.sh` (SVs), `summarise_results.sh` | query VCF and output path |

Each script starts with a short header saying what it does, what it needs and what it writes. All scripts use `set -euo pipefail`, check their inputs before starting, and stop with an error message if anything fails.

## Results

HG002, ~20x. Small variants scored on chr20 against GIAB v4.2.1 (hap.py, PASS calls); SVs scored genome-wide against GIAB v5.0q (Truvari `--passonly`). Bold marks the best F1 within each variant type. The same table is in `results/benchmark_summary.tsv`.

| Variant | Platform | Route | Method | Recall (%) | Precision (%) | F1 (%) |
|---|---|---|---|---:|---:|---:|
| SNP | HiFi | hg38 | DeepVariant | 99.82 | 99.94 | **99.88** |
| SNP | HiFi | graph | DeepVariant | 99.69 | 99.90 | 99.80 |
| SNP | HiFi | assembly | hifiasm + dipcall | 96.99 | 99.81 | 98.38 |
| SNP | ONT | hg38 | DeepVariant | 99.74 | 99.80 | 99.77 |
| SNP | ONT | graph | DeepVariant | 99.77 | 99.72 | 99.75 |
| INDEL | HiFi | hg38 | DeepVariant | 97.57 | 97.86 | **97.72** |
| INDEL | HiFi | graph | DeepVariant | 94.08 | 93.95 | 94.02 |
| INDEL | HiFi | assembly | hifiasm + dipcall | 92.85 | 91.52 | 92.18 |
| INDEL | ONT | hg38 | DeepVariant | 78.28 | 88.08 | 82.89 |
| INDEL | ONT | graph | DeepVariant | 76.09 | 81.15 | 78.54 |
| SV | HiFi | hg38 | Sawfish | 72.46 | 89.66 | 80.15 |
| SV | HiFi | graph | Sawfish | 72.01 | 91.21 | 80.48 |
| SV | HiFi | assembly | hifiasm + dipcall | 78.39 | 98.64 | **87.35** |
| SV | ONT | hg38 | Sniffles2 | 70.86 | 90.89 | 79.63 |
| SV | ONT | graph | Sniffles2 | 65.66 | 78.02 | 71.31 |
| SV | ONT | graph (native GAM) | vg call | 57.58 | 64.92 | 61.03 |

## Key findings

- **SNPs were easy everywhere.** Every route and platform reached at least 98.4% F1, with HiFi on hg38 best at 99.88%.
- **The platform affected indel accuracy more than the alignment route did.** The weakest HiFi indel result (94.02% F1, graph route) was still well above the best ONT result (82.89%, hg38 route). Changing the route moved indel F1 by only a few points within a platform.
- **Assembly-based calling was best for SVs.** hifiasm + dipcall reached 87.35% F1 with 98.64% precision, well ahead of every read-based caller (about 80% F1 for both HiFi routes and ONT on hg38). It was weaker for small variants than read-based calling at 20x.
- **ONT on the graph route lost SV accuracy.** With Sniffles2, F1 dropped from 79.63% on hg38 to 71.31% on the graph route, mostly through a drop of about 13 points in precision. This was traced to the step that projects graph alignments back onto linear GRCh38 coordinates. Calling directly from the native graph alignment with vg call did not fix it (61.03% F1).
- **Route, platform and caller have to be chosen together.** No single route was best for every platform and variant type.

## Limitations

- **Small variants were scored on chr20 only**, to keep DeepVariant run times manageable. Genome-wide numbers may differ.
- **Single run at about 20x coverage.** There are no replicates or confidence intervals, so small differences (for example 80.15% vs 80.48% SV F1 for the two HiFi routes) should not be read as real differences.
- **The SV truth set shares its T2T origin with the reads.** GIAB v5.0q is a draft built from the T2T HG002 Q100 assembly, and the reads come from the same T2T project, so SV scores may be somewhat optimistic. The small-variant truth set (v4.2.1) is not affected.
- **dipcall was run without a PAR file.** HG002 is male, but no pseudoautosomal-region BED (`-x hs38.PAR.bed`) was given, so chrX and chrY outside the PARs were treated as diploid in the assembly route. Small variants (chr20) are unaffected; some assembly SV calls on chrX/chrY may be genotyped wrongly. Set `DIPCALL_PAR_BED` in the config to run it the corrected way.
- **The d9 graph removes rare variation.** The filtered graph keeps only nodes supported by at least 9 of the 90 haplotypes; it is the recommended graph for Giraffe, but rare alleles are absent from it.

## Notes on reproducibility

The scripts are the ones used for the reported results, cleaned up and made configurable. A few steps were originally run by hand rather than from a script. They have been written as scripts here, following the methods described in the project report, and each is marked with a NOTE in its header:

- `download_giab_v50q_and_graph.sh`: download of the v5.0q truth set and the d9 graph.
- `subsample_ont.sh`: ONT subsampling using a fraction computed from the real base count.
- `make_ref_paths.sh`: list of GRCh38 paths for Giraffe's `--ref-paths`.
- `gfa_to_fasta.sh`: hifiasm GFA to FASTA conversion before dipcall.
- `normalize_sv_vcf.sh` for the vg call output.

Graph alignments were projected to GRCh38 inside vg Giraffe (`-o BAM --ref-paths`), which does the same job as running `vg surject` separately.

## Repository layout

```
config/     config.example.sh (copy to config.sh), sources.sh (download URLs), tool_versions.tsv
envs/       conda environment files
scripts/    00_download ... 06_benchmark, plus lib/common.sh (shared settings and checks)
slurm/      one .sbatch file per step, and submit_pipeline.sh to run everything
results/    benchmark_summary.tsv and benchmark_summary.md
logs/       SLURM logs (not committed)
```

## Author and licence

Zulekha Faisal, MSc Computational Biology, University of Cologne. Written for a Master's project module.

Released under the MIT licence (see `LICENSE`). The input data belong to their providers (T2T, HPRC, GIAB, NCBI) and keep their own terms of use.
