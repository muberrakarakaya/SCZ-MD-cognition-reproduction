#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Public GWAS verilerini indir
# Çalıştır: bash scripts/00_download_public_data.sh
# Not: Bazı kaynaklar form gerektirir (PGC).
#      Bu durumda README'deki manuel adımları izle.
# ============================================================

cd "$(dirname "${BASH_SOURCE[0]}")/.."

mkdir -p data/raw/{scz,md,cog} data/ref
mkdir -p external

# ─────────────────────────────────────────
# 1) SCZ — PGC 2022 (Trubetskoy, Nature)
# ─────────────────────────────────────────
# Figshare DOI: 10.6084/m9.figshare.19426775
# Dosya: PGC3_SCZ_wave3.primary.autosome.public.v3.vcf.tsv.gz
SCZ_URL="https://figshare.com/ndownloader/files/<FILE_ID>"
SCZ_OUT="data/raw/scz/scz2022_primary.vcf.tsv.gz"

if [[ ! -f "$SCZ_OUT" ]]; then
  echo "SCZ indiriliyor..."
  # Figshare URL'yi web arayüzünden al, buraya yapıştır
  # wget -c "$SCZ_URL" -O "$SCZ_OUT"
  echo "MANUEL: https://doi.org/10.6084/m9.figshare.19426775"
  echo "Dosya: PGC3_SCZ_wave3.primary.autosome.public.v3.vcf.tsv.gz"
  echo "Konum: data/raw/scz/"
fi

# ─────────────────────────────────────────
# 2) MD — PGC 2025 (Cell)
# ─────────────────────────────────────────
# Figshare DOI: 10.6084/m9.figshare.27061255
# Ana analiz: pgc-mdd2025_no23andMe_div_v3-49-46-01.tsv.gz
# Duyarlılık: pgc-mdd2025_no23andMe-noUKBB_eur_v3-49-24-11.tsv.gz
MD_URL="https://figshare.com/ndownloader/files/<FILE_ID>"
MD_OUT="data/raw/md/mdd2025_div.tsv.gz"

if [[ ! -f "$MD_OUT" ]]; then
  echo "MD indiriliyor..."
  # Figshare URL'yi web arayüzünden al
  # wget -c "$MD_URL" -O "$MD_OUT"
  echo "MANUEL: https://doi.org/10.6084/m9.figshare.27061255"
  echo "Dosyalar: pgc-mdd2025_no23andMe_div_v3-49-46-01.tsv.gz"
  echo "         pgc-mdd2025_no23andMe-noUKBB_eur_v3-49-24-11.tsv.gz"
  echo "Konum: data/raw/md/"
fi

# ─────────────────────────────────────────
# 3) Bilişsel trait'ler — GWAS Catalog
# ─────────────────────────────────────────
# Harmonised dosyalar FTP'de şu şablonda:
#   https://ftp.ebi.ac.uk/pub/databases/gwas/summary_statistics/GCST003001-GCST004000/GCST003497/...

declare -A COG=(
  ["reaction_time"]="GCST003497"
  ["memory"]="GCST003498"
  ["verbal_numerical"]="GCST003496"
  ["educational_attainment"]="GCST006268"
)

for trait in "${!COG[@]}"; do
  acc="${COG[$trait]}"
  echo "Bilişsel trait: $trait ($acc)"
  echo "MANUEL: https://www.ebi.ac.uk/gwas/studies/$acc"
  echo "Konum: data/raw/cog/"
done

# ─────────────────────────────────────────
# 4) LDSC referans panelleri
# ─────────────────────────────────────────
if [[ ! -d "data/ref/eur_w_ld_chr" ]]; then
  echo "LDSC referansları indiriliyor..."
  cd data/ref
  wget -c https://storage.googleapis.com/broad-alkesgroup-public/LDSCORE/eur_w_ld_chr.tar.gz
  tar -xzf eur_w_ld_chr.tar.gz
  rm eur_w_ld_chr.tar.gz

  wget -c https://storage.googleapis.com/broad-alkesgroup-public/LDSCORE/w_hm3.snplist.bz2
  bunzip2 w_hm3.snplist.bz2
  cd ../..
fi

# ─────────────────────────────────────────
# 5) LDSC (araç)
# ─────────────────────────────────────────
if [[ ! -d "external/ldsc" ]]; then
  echo "LDSC klonlanıyor..."
  cd external
  git clone https://github.com/bulik/ldsc.git
  cd ..
fi

echo
echo "============================================================"
echo "Tüm public veriler ve araçlar hazır."
echo "Manuel indirme gereken dosyalar (figshare/PGC) için"
echo "README.md → Data Sources bölümüne bak."
echo "============================================================"
