# Hybrid Genome Assembly Pipeline

A comprehensive bioinformatics pipeline for bacterial hybrid genome assembly using both short (Illumina) and long (Nanopore) reads.

## Table of Contents

- [Overview](#overview)
- [Directory Structure](#directory-structure)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Pipeline Workflow](#pipeline-workflow)
- [Usage](#usage)
- [Output Description](#output-description)
- [Tools Used](#tools-used)
- [Citation](#citation)

## Overview

This pipeline performs:
- Quality control of raw sequencing reads (short and long reads)
- Read preprocessing and filtering
- Hybrid genome assembly using Unicycler
- Genome quality assessment (CheckM2, QUAST, BUSCO)
- Genome annotation (Prokka, Bakta)
- Plasmid detection (Plassembler)
- Antimicrobial resistance gene detection (ABRicate)
- Viral and plasmid sequence identification (geNomad)

## Directory Structure

```
hybrid_genome_assembly/
├── 01_raw_reads/
│   ├── short-reads/          # Illumina paired-end reads
│   └── long_reads/           # Nanopore/PacBio reads
├── 02_reads_QC_before_processing/
│   ├── short-reads/          # FastQC & MultiQC reports
│   └── long_reads/           # NanoPlot reports
├── 03_reads_processed/
│   ├── short-reads/          # Fastp processed reads
│   └── long_reads/           # NanoFilt & Filtlong processed reads
├── 04_reads_QC_after_processing/
│   ├── short-reads/          # Post-processing QC
│   └── long_reads/           # Post-processing NanoPlot
├── 05_hybrid_genome_assembly/
│   ├── 01_short_reads_only_assembly/
│   ├── 02_long_reads_only_assembly/
│   └── 03_hybrid_assembly/
├── 06_genome_quality_assessment/
│   ├── 01_checkm2/
│   ├── 02_quast/
│   └── 03_busco/
├── 07_genome_annotation/
│   ├── 01_prokka/
│   └── 02_bakta/
├── 08_plassembler_output/    # Plasmid detection results
├── 9_abricate_results/       # AMR gene detection
├── 10_genomad_results/       # Viral/plasmid identification
└── analysis.sh               # Main pipeline script
```

## Prerequisites

### Conda Environments Required

Create the following conda environments before running the pipeline:

| Environment Name | Tools |
|-----------------|-------|
| `01_short_read_qc` | FastQC, Fastp |
| `02_multiqc` | MultiQC |
| `03a_long_read_nanoplot` | NanoPlot |
| `03b_long_read_nanofilt` | NanoFilt |
| `03c_long_read_filtlong` | Filtlong |
| `04_unicycler` | Unicycler |
| `04a_checkm2` | CheckM2 |
| `04b_quast` | QUAST |
| `04c_busco` | BUSCO |
| `05_genome_annotation` | Prokka, Bakta |
| `06_plassembler` | Plassembler |
| `07_abricate` | ABRicate |
| `08_genomad` | geNomad |

### Databases Required

| Database | Path (example) |
|----------|----------------|
| CheckM2 | `/path/to/checkm2_database/uniref100.KO.1.dmnd` |
| Bakta | `/path/to/bakta_db/db-light` |
| Plassembler | `/path/to/plassembler_db` |
| geNomad | `/path/to/genomad_db/genomad_db` |

## Installation

### 1. Clone this repository

```bash
git clone https://github.com/Qasim-Hussain-Code/hybrid_genome_assembly.git
cd hybrid_genome_assembly
```

### 2. Create conda environments

```bash
# Short read QC
conda create -n 01_short_read_qc -c bioconda fastqc fastp -y

# MultiQC
conda create -n 02_multiqc -c bioconda multiqc -y

# Long read QC
conda create -n 03a_long_read_nanoplot -c bioconda nanoplot -y
conda create -n 03b_long_read_nanofilt -c bioconda nanofilt -y
conda create -n 03c_long_read_filtlong -c bioconda filtlong -y

# Assembly
conda create -n 04_unicycler -c bioconda unicycler -y

# Quality assessment
conda create -n 04a_checkm2 -c bioconda checkm2 -y
conda create -n 04b_quast -c bioconda quast -y
conda create -n 04c_busco -c bioconda busco -y

# Annotation
conda create -n 05_genome_annotation -c bioconda prokka bakta -y

# Additional analyses
conda create -n 06_plassembler -c bioconda plassembler -y
conda create -n 07_abricate -c bioconda abricate -y
conda create -n 08_genomad -c bioconda genomad -y
```

### 3. Download required databases

```bash
# CheckM2 database
checkm2 database --download --path /path/to/checkm2_database

# Bakta database
bakta_db download --output /path/to/bakta_db --type light

# Plassembler database
plassembler download -d /path/to/plassembler_db

# geNomad database
genomad download-database /path/to/genomad_db
```

## Pipeline Workflow

```
┌─────────────────────────────────────────────────────────────┐
│                      RAW READS INPUT                        │
│              (Short reads + Long reads)                     │
└─────────────────────────┬───────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│                  QUALITY CONTROL (QC)                       │
│         FastQC/MultiQC (short) | NanoPlot (long)           │
└─────────────────────────┬───────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│                   READ PROCESSING                           │
│      Fastp (short) | NanoFilt + Filtlong (long)            │
└─────────────────────────┬───────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│                  GENOME ASSEMBLY                            │
│                    (Unicycler)                              │
│   Short-only | Long-only | Hybrid Assembly                  │
└─────────────────────────┬───────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│               QUALITY ASSESSMENT                            │
│          CheckM2 | QUAST | BUSCO                           │
└─────────────────────────┬───────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│                 GENOME ANNOTATION                           │
│                  Prokka | Bakta                             │
└─────────────────────────┬───────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│              DOWNSTREAM ANALYSES                            │
│   Plassembler (plasmids) | ABRicate (AMR) | geNomad        │
└─────────────────────────────────────────────────────────────┘
```

## Usage

### 1. Place your raw reads in the appropriate directories

```bash
# Short reads (paired-end)
01_raw_reads/short-reads/SRR*_1.fastq.gz
01_raw_reads/short-reads/SRR*_2.fastq.gz

# Long reads
01_raw_reads/long_reads/SRR*.fastq.gz
```

### 2. Update database paths in `analysis.sh`

Edit the following paths according to your system:
- `CHECKM2DB`
- Bakta database path
- Plassembler database path
- geNomad database path

### 3. Run the pipeline

```bash
# Make script executable
chmod +x analysis.sh

# Run the complete pipeline
./analysis.sh

# Or run sections individually by copying specific blocks
```

## Output Description

| Directory | Contents |
|-----------|----------|
| `02_reads_QC_before_processing/` | Initial quality metrics |
| `03_reads_processed/` | Cleaned and filtered reads |
| `04_reads_QC_after_processing/` | Post-processing quality metrics |
| `05_hybrid_genome_assembly/` | Assembly FASTA files and logs |
| `06_genome_quality_assessment/` | Completeness, contamination, N50 stats |
| `07_genome_annotation/` | GFF, GBK, protein FASTA files |
| `08_plassembler_output/` | Plasmid sequences and annotations |
| `9_abricate_results/` | AMR gene tables |
| `10_genomad_results/` | Viral and plasmid predictions |

## Tools Used

| Tool | Version | Purpose |
|------|---------|---------|
| [FastQC](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/) | - | Short read QC |
| [MultiQC](https://multiqc.info/) | - | QC report aggregation |
| [Fastp](https://github.com/OpenGene/fastp) | - | Short read preprocessing |
| [NanoPlot](https://github.com/wdecoster/NanoPlot) | - | Long read QC |
| [NanoFilt](https://github.com/wdecoster/nanofilt) | - | Long read filtering |
| [Filtlong](https://github.com/rrwick/Filtlong) | - | Long read filtering |
| [Unicycler](https://github.com/rrwick/Unicycler) | - | Hybrid assembly |
| [CheckM2](https://github.com/chklovski/CheckM2) | - | Genome completeness |
| [QUAST](https://github.com/ablab/quast) | - | Assembly statistics |
| [BUSCO](https://busco.ezlab.org/) | - | Gene completeness |
| [Prokka](https://github.com/tseemann/prokka) | - | Genome annotation |
| [Bakta](https://github.com/oschwengers/bakta) | - | Genome annotation |
| [Plassembler](https://github.com/gbouras13/plassembler) | - | Plasmid detection |
| [ABRicate](https://github.com/tseemann/abricate) | - | AMR gene detection |
| [geNomad](https://github.com/apcamargo/genomad) | - | Viral/plasmid identification |


