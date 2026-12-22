# Benchmark results

HG002, ~20x coverage. Small variants (SNP, INDEL) scored with hap.py against GIAB v4.2.1 on chr20; structural variants (SV, 50 bp and larger) scored genome-wide with Truvari (`--passonly`) against GIAB v5.0q. Bold marks the best F1 within each variant type.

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
