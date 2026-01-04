# Genome Assembly Directory

This directory contains genome assembly outputs from Unicycler.

## Structure

```
05_hybrid_genome_assembly/
├── 01_short_reads_only_assembly/
│   ├── assembly.fasta
│   ├── assembly.gfa
│   └── unicycler.log
├── 02_long_reads_only_assembly/
│   ├── assembly.fasta
│   ├── assembly.gfa
│   └── unicycler.log
└── 03_hybrid_assembly/
    ├── assembly.fasta
    ├── assembly.gfa
    └── unicycler.log
```

## Assembly Types

| Type | Description | Expected Quality |
|------|-------------|------------------|
| Short-only | Illumina reads only | High accuracy, fragmented |
| Long-only | Nanopore/PacBio only | Complete, higher error rate |
| Hybrid | Both read types | Best of both worlds |


