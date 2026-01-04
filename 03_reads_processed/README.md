# Processed Reads Directory

This directory contains quality-filtered sequencing reads.

## Structure

```
03_reads_processed/
├── short-reads/
│   ├── codanics_1_processed.fastq.gz
│   └── codanics_2_processed.fastq.gz
└── long_reads/
    ├── codanics_long_reads_processed.fastq.gz
    └── codanics_long_reads_processed_filtlong.fastq.gz
```

## Processing Details

### Short Reads (Fastp)
- Adapter detection and removal
- Quality filtering (Phred ≥ 25)

### Long Reads
- **NanoFilt**: Quality ≥ 8, Length ≥ 1000bp, Headcrop 50bp
- **Filtlong**: Keep top 90% quality reads, Min length 1000bp


