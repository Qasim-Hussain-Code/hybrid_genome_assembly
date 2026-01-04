# Raw Reads Directory

This directory contains raw sequencing data files.

## Structure

```
01_raw_reads/
├── short-reads/
│   ├── codanics_1.fastq.gz    # Forward reads (R1)
│   └── codanics_2.fastq.gz    # Reverse reads (R2)
└── long_reads/
    └── codanics_long_reads.fastq.gz  # Long reads (Nanopore/PacBio)
```

## Data Download Example

```bash
# Using SRA Toolkit
prefetch SRR_ACCESSION
fastq-dump --split-files --gzip SRR_ACCESSION
```
