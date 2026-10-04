# Gene Mapping and ORA Workflow

After colocalization, characterize the biology of colocalized regions.

## Step 1 - Prepare FUMA input

    python3 scripts/16_prep_fuma_input.py

Extracts SNPs in regions with PP.H4 > 0.8, writes FUMA input files
to results/fuma/.

## Step 2 - Run FUMA SNP2GENE (web)

1. https://fuma.ctglab.nl/
2. Choose SNP2GENE
3. Upload results/fuma/fuma_input_*.txt
4. Parameters:
   - 1000G Phase 3 EUR
   - Positional mapping: +/- 10 kb
   - eQTL mapping: GTEx v8, 13 brain tissues, FDR < 0.05
   - Chromatin: Hi-C, 5 neural datasets, FDR < 1e-6
5. Download Genes table as results/fuma/genes.txt

## Step 3 - Prepare ORA input

    python3 scripts/17_prep_ora_input.py

## Step 4 - Run WebGestalt ORA (web)

1. https://www.webgestalt.org/
2. ORA, Homo sapiens
3. Upload results/ora/genes_*.txt
4. GO Biological Process, FDR < 0.05

## Step 5 - Exploratory association (private data)

    Rscript scripts/18_exploratory_association.R

Requires private clinical cohort - see paper methods.

## References

- FUMA: Watanabe K, et al. Nat Commun 2017;8:1826.
- WebGestalt: Liao Y, et al. Nucleic Acids Res 2019;47:W199-W205.
