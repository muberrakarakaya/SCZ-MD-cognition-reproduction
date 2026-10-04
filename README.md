# SCZ-MD-cognition-reproduction

Reproduction of the public-GWAS portion of:

> Su Q, Li M, Qiu Y, et al. **The genetic overlap between schizophrenia and major depression with cognitive function.** *Molecular Psychiatry* (2026). https://doi.org/10.1038/s41380-026-03887-8

**Reproduction by:** Müberra Karakaya
**Date:** 2026-09-30

## Overview

This repository reproduces the following analyses from the paper:

- LD Score Regression (SNP-heritability, h2SNP)
- Genetic correlation (rg) across 6 traits (15 pairwise tests)
- Bayesian colocalization using coloc.abf
- Documentation of data version differences between public and internal data

## Data sources

| Trait | Source | N |
|-------|--------|---|
| SCZ | PGC SCZ Working Group (Trubetskoy 2022) | 175,799 |
| MD | PGC MD Working Group (Cell 2025) | 2,622,273 |
| Reaction time | Neale Lab UKB Round 2 (field 20023) | 358,695 |
| Memory | UK Biobank (Davies 2016, GCST003498) | 112,067 |
| Verbal-numerical reasoning | UK Biobank (Davies 2016, GCST003496) | 36,035 |
| Educational attainment | Loh 2018 (GCST90029013) | 461,457 |

## Requirements

    conda env create -f environment.yml
    conda activate scz-md-cog
    git clone https://github.com/bulik/ldsc.git external/ldsc

Additional R packages: coloc, susieR, data.table
Additional tools: PLINK 1.9, 1000 Genomes Phase 3 EUR reference

## Usage

Run the pipeline step by step:

    bash scripts/01_munge.sh
    bash scripts/02_h2.sh
    bash scripts/03_rg_all_pairs.sh
    bash scripts/04_clump_all.sh
    bash scripts/07_batch_coloc.sh

## Figures

### Genetic correlation heatmap

![Genetic correlation heatmap](figures/fig1_rg_heatmap.png)

### SNP-based heritability: reproduction vs paper

![Heritability comparison](figures/fig2_h2_comparison.png)

### Colocalization PP.H4 distribution

![Coloc PP.H4 distribution](figures/fig3_coloc_ppH4.png)

### Chr17 colocalization locus (SCZ x reaction time)

![Chr17 locus](figures/fig4_chr17_locus.png)

The paper's #1 finding: SCZ and reaction time share the same causal
signal on Chr17 (~1.3 Mb), PP.H4 = 0.977.

### Cross-trait sample overlap

![Sample overlap](figures/fig5_overlap.png)

Cells with * indicate gcov_int > 0.05, warning of sample overlap.
Notably VNR × EA = 0.346 and Memory × VNR = 0.200 (both from UK
Biobank).

### Reproduction accuracy

![Scatter](figures/fig6_scatter.png)

Pearson correlation with paper:
- h2SNP: r = 0.83
- genetic correlation rg: r = 0.86

## Heritability results (h2SNP)

| Trait | This reproduction | Paper |
|-------|-------------------|-------|
| SCZ | 28.96% (SE 1.04%) | 15.89% |
| MD | 4.53% (SE 0.14%) | 2.11% |
| Reaction time | 8.10% (SE 0.29%) | 6.76% |
| Memory | 6.36% (SE 0.57%) | 4.36% |
| Verbal-numerical | 46.99% (SE 2.33%) | 19.12% |
| Educational attainment | 12.78% (SE 0.36%) | 16.41% |

## Genetic correlations (15 pairs)

| Trait 1 | Trait 2 | rg | Paper | Match |
|---------|---------|-----|-------|-------|
| SCZ | MD | +0.352 | + | Yes |
| SCZ | Reaction time | -0.223 | - | Yes |
| SCZ | Memory | -0.288 | - | Yes |
| SCZ | Verbal-numerical | +0.052 | - | No |
| SCZ | Educational attainment | +0.009 | weak + | Yes |
| MD | Reaction time | -0.017 | NS | ~ |
| MD | Memory | -0.233 | - | Yes |
| MD | Verbal-numerical | -0.265 | - | Yes |
| MD | Educational attainment | -0.244 | -0.265 | Yes |
| Reaction time | Memory | +0.168 | + | Yes |
| Reaction time | Verbal-numerical | +0.021 | + | Yes |
| Reaction time | Educational attainment | +0.082 | weak + | Yes |
| Memory | Verbal-numerical | +0.731 | + | Yes (inflated) |
| Memory | Educational attainment | +0.758 | + | Yes |
| Verbal-numerical | Educational attainment | +1.001 | +0.756 | Yes (inflated) |

Match rate: 13/15 directionally consistent.

## Interpreting coloc PP values

Coloc.abf tests 5 hypotheses at each locus:

| Hyp | Meaning | Interpretation |
|-----|---------|----------------|
| PP.H0 | No association in either trait | Empty region |
| PP.H1 | Association in trait 1 only | Trait-specific |
| PP.H2 | Association in trait 2 only | Trait-specific |
| PP.H3 | Both traits associated, different causal SNPs | Coincidental overlap |
| PP.H4 | Both traits associated, same causal SNP | **Shared signal** |

Only **PP.H4** indicates colocalization (shared causal variant).
PP.H3 means the signals overlap by LD but are not shared.

Evidence levels:
- PP.H4 > 0.8 → strong colocalization
- PP.H4 0.6-0.8 → supportive
- PP.H4 < 0.6 → no evidence

## Colocalization results

Coloc.abf on 8 trait pairs using 500 kb windows around each trait's
lead SNPs (from PLINK clumping against 1000 Genomes EUR reference).
Total: 148 tests.

### Top findings

| Trait 1 | Trait 2 | Region | nSNP | PP.H4 |
|---------|---------|--------|------|-------|
| SCZ | Reaction time | Chr17: 0.78-1.80 Mb | 327 | 0.977 |
| SCZ | Educational attainment | Chr14: 99.2-100.2 Mb | 516 | 0.999 |
| SCZ | Reaction time | Chr6: 108.5-109.5 Mb | 295 | 0.994 |
| SCZ | Verbal-numerical | Chr5: 60.1-61.1 Mb | 371 | 0.994 |
| MD | Educational attainment | Chr6: 151.7-152.7 Mb | 543 | 0.9999 |
| MD | Educational attainment | Chr18: 34.65-35.86 Mb | 420 | 0.998 |
| MD | Educational attainment | Chr18: 77.1-78.1 Mb | 146 | 0.9998 |

### Summary

- 16 very strong (PP.H4 > 0.9)
- 5 strong (PP.H4 0.8-0.9)
- 4 supportive (PP.H4 0.6-0.8)
- 25 total significant regions

### Match with paper

The paper's strongest finding was SCZ x reaction time on Chr17
(rs75543711, PP.H4 = 0.989). I reproduced this at Chr17: 0.78-1.80 Mb
with PP.H4 = 0.977.

Additional matches:
- Paper: MD x EA Chr18 (34.67-35.67 Mb) -> Mine: PP.H4 = 0.998
- Paper: MD x cognition Chr2 (172.36-173.36 Mb) -> Mine: MD x RT PP.H4 = 0.734

See docs/coloc_vs_paper.md for full comparison and references.

## Notes on differences

Absolute values differ from the paper because:

1. Public GWAS summary statistics were used instead of original UK
   Biobank full data.
2. Two files required sign flips (reaction time, initially educational
   attainment).
3. Sample overlap in UK Biobank inflates some cognitive-cognitive
   correlations.
4. Different EA data version (Loh 2018 vs paper's internal).

## Gene mapping and ORA

Terminal-based alternative to FUMA + WebGestalt.

### Method

1. Extract SNPs from 22 colocalized regions (PP.H4 > 0.8)
2. Positional gene mapping using refGene hg19 (+/- 10 kb)
3. ORA using gprofiler2 (GO-BP, KEGG, Reactome) and clusterProfiler

### Paper's findings reproduced

**1. DLX1/DLX2 for MD**

The paper reports DLX1 and DLX2 as core genes controlling GABAergic
interneuron differentiation. We found them at Chr2:172.9 Mb:

| Gene | Position (hg19) | Function |
|------|-----------------|----------|
| DLX1 | 172,950,234-172,954,401 | GABAergic interneuron development |
| DLX2 | 172,964,165-172,967,628 | GABAergic interneuron development |
| DLX2-DT | 172,967,733-172,974,710 | DLX2 divergent transcript |

**2. Transport pathways for SCZ**

The paper reports SCZ genes enriched in "negative regulation of
transport". We found 56 significant terms. Top terms:

| Term | P-value |
|------|---------|
| early endosome to late endosome transport | 0.0072 |
| intralumenal vesicle formation | 0.0072 |
| vesicle-mediated transport between endosomal compartments | 0.0083 |
| membrane organization | 0.0093 |

### ORA summary

| Trait pair | Genes | Sig. terms | Top term |
|------------|-------|------------|----------|
| SCZ x Reaction time | 36 | 56 | early endosome to late endosome transport |
| MD x Educational attainment | 87 | 6 | Thiamine metabolism |
| SCZ x Educational attainment | 7 | 42 | somatic diversification of T cell receptor genes |
| MD x Verbal numerical | 5 | 20 | regulation of retina development |
| SCZ x Verbal numerical | 11 | 13 | transcription-coupled nucleotide-excision repair |
| SCZ x Memory | 36 | 1 | Glycosphingolipid biosynthesis |
| MD x Reaction time (DLX region) | 10 | DLX1, DLX2, DLX2-DT | GABAergic interneuron development |

### Scripts

- `scripts/16_prep_fuma_input.py` — extract SNPs from coloc regions
- `scripts/16b_gene_mapping_positional.R` — positional mapping
- `scripts/17b_run_ora.R` — ORA (gprofiler2 + clusterProfiler)
- `scripts/18_exploratory_association.R` — template for clinical data

See `docs/gene_mapping_results.md` for full details.

### Gene mapping and ORA figures

**Genes mapped per trait pair:**

![Gene count](figures/fig8_gene_count.png)

**DLX1/DLX2 locus (Chr2:172.4-173.4 Mb):**

![DLX locus](figures/fig9_DLX_locus.png)

**SCZ x Reaction time top enriched pathways:**

![SCZ x RT ORA](figures/fig10_scz_rt_ora.png)

**Top enriched terms across trait pairs:**

![Pathway heatmap](figures/fig11_pathway_heatmap.png)


## Limitations

- Public summary statistics only; clinical cohort (SCZ n=220, MD n=105)
  is not shared.
- Colocalization is statistical, not causal.
- MD has lower h2SNP; results are more conservative.

## License

MIT (see LICENSE)

## Citation

If you use this pipeline, please cite the original paper and this
repository. See docs/coloc_vs_paper.md for full references.
