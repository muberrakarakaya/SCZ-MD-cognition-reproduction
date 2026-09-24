# SCZ-MD-cognition-reproduction

Reproduction pipeline for:

> Su Q, Li M, Qiu Y, et al. **The genetic overlap between schizophrenia and major depression with cognitive function.** *Molecular Psychiatry* (2026). https://doi.org/10.1038/s41380-026-03887-8

## Overview

This repository reproduces the public-GWAS portion of the study:

- LD Score Regression (heritability + genetic correlation)
- Bayesian colocalization (coloc.susie + coloc.abf)
- Sensitivity analyses (window size, sample overlap)
- Gene mapping via FUMA and over-representation analysis (WebGestalt)

## Data sources

| Trait | Source | N |
|-------|--------|---|
| SCZ | PGC SCZ Working Group (Trubetskoy 2022) | 175,799 |
| MD | PGC MD Working Group (Cell 2025) | 2,622,273 |
| Reaction time | UK Biobank (Davies 2018, GCST003497) | 330,069 |
| Memory | UK Biobank (Davies 2016, GCST003498) | 112,067 |
| Verbal-numerical reasoning | UK Biobank (Davies 2016, GCST003496) | 36,035 |
| Educational attainment | UK Biobank (Davies 2016, GCST006268) | 111,114 |

## Requirements

Create the conda environment and clone LDSC:

    conda env create -f environment.yml
    conda activate scz-md-cog
    git clone https://github.com/bulik/ldsc.git external/ldsc

## Usage

Run the pipeline step by step:

    bash scripts/00_download.sh
    bash scripts/01_munge.sh
    bash scripts/02_h2.sh
    bash scripts/03_rg.sh
    Rscript scripts/04_candidate_regions.R
    Rscript scripts/05_coloc.R
    Rscript scripts/06_sensitivity.R
    Rscript scripts/08_ora.R

Or with Snakemake:

    snakemake -j 8 --use-conda

Note: FUMA is web-based. Upload `results/fuma/snp2gene_input.txt` manually.

## Expected results

- SCZ h2SNP approximately 15.89 percent
- MD h2SNP approximately 2.11 percent
- Negative genetic correlations: SCZ with reaction time, memory, verbal-numerical reasoning
- Negative genetic correlations: MD with memory, verbal-numerical reasoning, educational attainment
- SCZ-cognition: 7 colocalized regions (6 strong + 1 supportive)
- MD-cognition: 2 supportive regions
- SCZ genes enriched in "negative regulation of transport"
- MD genes enriched in neural development (DLX1/DLX2)

## Limitations

- Public summary statistics only; clinical cohort (SCZ n=220, MD n=105) is not shared.
- Colocalization is statistical, not causal.
- MD has lower h2SNP; results are more conservative.

## License

MIT (see LICENSE)

## Citation

If you use this pipeline, cite the original paper and this repository.
