# Results Comparison — My Reproduction vs Paper

**Reproduction by:** Müberra Karakaya
**Date:** 2026-09-30

## Heritability (h²SNP)

| Trait | My value | Paper | Ratio |
|-------|----------|-------|-------|
| SCZ | 28.96% (0.0104) | 15.89% | 1.82x |
| MD | 4.53% (0.0014) | 2.11% | 2.15x |
| MD sensitivity | 4.96% (0.0016) | — | — |
| Reaction time | 8.10% (0.0029) | 6.76% | 1.20x |
| Memory | 6.36% (0.0057) | 4.36% | 1.46x |
| Verbal-numerical | 46.99% (0.0233) | 19.12% | 2.46x |
| Educational attainment | 12.78% (0.0036) | 16.41% | 0.78x |

Reaction time and Educational attainment were corrected by switching to
Neale Lab (RT) and Loh 2018 (EA) public summary statistics, which
better match the paper's original data versions.

## Genetic correlations (15 pairs)

| Pair | My rg | Paper direction | Match |
|------|-------|-----------------|-------|
| SCZ × MD | +0.352 | + | Yes |
| SCZ × RT | -0.223 | - | Yes |
| SCZ × Memory | -0.288 | - | Yes |
| SCZ × VNR | +0.052 | - | No |
| SCZ × EA | +0.009 | weak + | Yes |
| MD × RT | -0.017 | NS | ~ |
| MD × Memory | -0.233 | - | Yes |
| MD × VNR | -0.265 | - | Yes |
| MD × EA | -0.244 | -0.265 | Yes |
| RT × Memory | +0.168 | + | Yes |
| RT × VNR | +0.021 | + | Yes (weak) |
| RT × EA | +0.082 | weak + | Yes |
| Memory × VNR | +0.731 | + | Yes |
| Memory × EA | +0.758 | + | Yes |
| VNR × EA | +1.001 | +0.756 | Yes (inflated) |

Match rate: 13/15 directionally consistent.

## Sign flips applied

Two files required sign flips to match the paper's convention:

1. **Reaction time**: UK Biobank measures response latency (higher =
   slower = worse). I flipped the Z-scores so higher = better.
2. **Educational attainment**: Initially had EA flipped, but after
   switching to Loh 2018, no flip was needed.

## Sample overlap warnings

Some trait pairs show elevated cross-trait intercepts (gcov_int > 0.05),
indicating sample overlap in UK Biobank:

| Pair | gcov_int | Concern |
|------|----------|---------|
| Memory × VNR | 0.2004 | rg likely inflated |
| RT × Memory | 0.0993 | rg likely inflated |
| SCZ × MD | 0.0513 | borderline |

For Memory × VNR, my rg = +0.731 vs paper +0.453. The difference is
consistent with the elevated gcov_int.

## Environment

- LDSC v3.0.1 (patched for Python 3.10)
- Python 3.10.21 (arm64 via miniforge)
- R 4.x with coloc 6.0.1, susieR
- PLINK 1.9
- Reference panel: 1000 Genomes Phase 3 EUR LD scores
- HapMap3 SNPs (1,217,311)
- OS: macOS (Apple Silicon, arm64)

## References

See `docs/coloc_vs_paper.md` for full references.
