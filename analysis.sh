#!/bin/bash

eval "$(conda shell.bash hook)"

# Rename raw reads
mv 01_raw_reads/short-reads/SRR*_1.fastq.gz 01_raw_reads/short-reads/codanics_1.fastq.gz
mv 01_raw_reads/short-reads/SRR*_2.fastq.gz 01_raw_reads/short-reads/codanics_2.fastq.gz
mv 01_raw_reads/long_reads/SRR*.fastq.gz 01_raw_reads/long_reads/codanics_long_reads.fastq.gz

################## directories setup ##################
# QC before processing
mkdir -p 02_reads_QC_before_processing
mkdir -p 02_reads_QC_before_processing/short-reads
mkdir -p 02_reads_QC_before_processing/long_reads

# processed reads
mkdir -p 03_reads_processed
mkdir -p 03_reads_processed/short-reads
mkdir -p 03_reads_processed/long_reads

# QC after processing
mkdir -p 04_reads_QC_after_processing
mkdir -p 04_reads_QC_after_processing/short-reads
mkdir -p 04_reads_QC_after_processing/long_reads

# hybrid genome assembly
mkdir -p 05_hybrid_genome_assembly

# Genome quality assessment
mkdir -p 06_genome_quality_assessment
mkdir -p 06_genome_quality_assessment/01_checkm2
mkdir -p 06_genome_quality_assessment/01_checkm2/01_short_reads_only_assembly
mkdir -p 06_genome_quality_assessment/01_checkm2/02_long_reads_only_assembly
mkdir -p 06_genome_quality_assessment/01_checkm2/03_hybrid_genome_assembly
mkdir -p 06_genome_quality_assessment/02_quast
mkdir -p 06_genome_quality_assessment/02_quast/01_short_reads_only_assembly
mkdir -p 06_genome_quality_assessment/02_quast/02_long_reads_only_assembly
mkdir -p 06_genome_quality_assessment/02_quast/03_hybrid_genome_assembly
mkdir -p 06_genome_quality_assessment/03_busco
mkdir -p 06_genome_quality_assessment/03_busco/01_short_reads_only_assembly
mkdir -p 06_genome_quality_assessment/03_busco/02_long_reads_only_assembly
mkdir -p 06_genome_quality_assessment/03_busco/03_hybrid_genome_assembly

# Genome annotation
mkdir -p 07_genome_annotation
mkdir -p 07_genome_annotation/01_prokka
mkdir -p 07_genome_annotation/01_prokka/01_short_reads_only_assembly
mkdir -p 07_genome_annotation/01_prokka/02_long_reads_only_assembly
mkdir -p 07_genome_annotation/01_prokka/03_hybrid_genome_assembly
mkdir -p 07_genome_annotation/02_bakta
mkdir -p 07_genome_annotation/02_bakta/01_short_reads_only_assembly
mkdir -p 07_genome_annotation/02_bakta/02_long_reads_only_assembly
mkdir -p 07_genome_annotation/02_bakta/03_hybrid_genome_assembly

################### short reads quality assessment tools ###################
# run fastqc
conda activate 01_short_read_qc
fastqc -o 02_reads_QC_before_processing/short-reads --extract --svg -t 12 01_raw_reads/short-reads/*.fastq.gz

# run multiqc on fastqc files
conda activate 02_multiqc
multiqc -p -o 02_reads_QC_before_processing/short-reads 02_reads_QC_before_processing/short-reads/

# run fastp for read trimming and filtering
conda activate 01_short_read_qc
fastp -i "01_raw_reads/short-reads/codanics_1.fastq.gz" -I "01_raw_reads/short-reads/codanics_2.fastq.gz" \
    -o "03_reads_processed/short-reads/codanics_1_processed.fastq.gz" -O "03_reads_processed/short-reads/codanics_2_processed.fastq.gz" \
    --detect_adapter_for_pe \
    --qualified_quality_phred 25 \
    --thread 12 \
    --html 04_reads_QC_after_processing/short-reads/fastp_report.html \
    --json 04_reads_QC_after_processing/short-reads/fastp_report.json

# fastqc and multiqc quality check on processed reads
fastqc -o 04_reads_QC_after_processing/short-reads --extract --svg -t 12 03_reads_processed/short-reads/*.fastq.gz
conda activate 02_multiqc
multiqc -p -o 04_reads_QC_after_processing/short-reads 04_reads_QC_after_processing/short-reads/

################### long reads quality assessment tools ###################
conda activate 03a_long_read_nanoplot
NanoPlot --fastq 01_raw_reads/long_reads/codanics_long_reads.fastq.gz \
    -o 02_reads_QC_before_processing/long_reads/ \
    --threads 12

################### long reads processing ###################
# Nanofilt
conda activate 03b_long_read_nanofilt
zcat 01_raw_reads/long_reads/codanics_long_reads.fastq.gz | \
    NanoFilt -q 8 --length 1000 --headcrop 50 | \
    gzip > 03_reads_processed/long_reads/codanics_long_reads_processed.fastq.gz

# Filtlong
conda activate 03c_long_read_filtlong
filtlong --min_length 1000 --keep_percent 90 \
    03_reads_processed/long_reads/codanics_long_reads_processed.fastq.gz | \
    gzip > 03_reads_processed/long_reads/codanics_long_reads_processed_filtlong.fastq.gz

################## long reads quality assessment after processing ###################
conda activate 03a_long_read_nanoplot
NanoPlot --fastq 03_reads_processed/long_reads/codanics_long_reads_processed.fastq.gz \
    -o 04_reads_QC_after_processing/long_reads/ \
    --threads 12

################### hybrid genome assembly ###################
conda activate 04_unicycler
mkdir -p 05_hybrid_genome_assembly/01_short_reads_only_assembly
# short reads only assembly
unicycler -1 03_reads_processed/short-reads/codanics_1_processed.fastq.gz \
    -2 03_reads_processed/short-reads/codanics_2_processed.fastq.gz \
    -o 05_hybrid_genome_assembly/01_short_reads_only_assembly/ \
    -t 12 --verbosity 2

# long reads only assembly
mkdir -p 05_hybrid_genome_assembly/02_long_reads_only_assembly
unicycler -l 03_reads_processed/long_reads/codanics_long_reads_processed.fastq.gz \
    -o 05_hybrid_genome_assembly/02_long_reads_only_assembly/ \
    -t 12 --verbosity 2

# hybrid genome assembly
mkdir -p 05_hybrid_genome_assembly/03_hybrid_assembly
unicycler -1 03_reads_processed/short-reads/codanics_1_processed.fastq.gz \
    -2 03_reads_processed/short-reads/codanics_2_processed.fastq.gz \
    -l 03_reads_processed/long_reads/codanics_long_reads_processed.fastq.gz \
    -o 05_hybrid_genome_assembly/03_hybrid_assembly/ \
    -t 12 --verbosity 2 --min_fasta_length 500

################### genome quality assessment using checkm2 ###################
conda activate 04a_checkm2
export CHECKM2DB=/home/kpchuang/Documents/databases_important/checkm2_database/CheckM2_database/uniref100.KO.1.dmnd
# short reads only assembly 
checkm2 predict --threads 4 --input 05_hybrid_genome_assembly/01_short_reads_only_assembly/assembly.fasta \
    --output_dir 06_genome_quality_assessment/01_checkm2/01_short_reads_only_assembly/  
# long reads only assembly
checkm2 predict --threads 4 --input 05_hybrid_genome_assembly/02_long_reads_only_assembly/assembly.fasta \
    --output_dir 06_genome_quality_assessment/01_checkm2/02_long_reads_only_assembly/  
# hybrid genome assembly
checkm2 predict --threads 4 --input 05_hybrid_genome_assembly/03_hybrid_assembly/assembly.fasta \
    --output_dir 06_genome_quality_assessment/01_checkm2/03_hybrid_genome_assembly/        

################### genome quality assessment using quast ###################
conda activate 04b_quast
# short reads only assembly
quast -o 06_genome_quality_assessment/02_quast/01_short_reads_only_assembly/quast_results \
    -t 4 \
    05_hybrid_genome_assembly/01_short_reads_only_assembly/assembly.fasta \
    --circos --glimmer --rna-finding --conserved-genes-finding

# long reads only assembly
quast -o 06_genome_quality_assessment/02_quast/02_long_reads_only_assembly/quast_results \
    -t 4 \
    05_hybrid_genome_assembly/02_long_reads_only_assembly/assembly.fasta \
    --circos --glimmer --rna-finding --conserved-genes-finding

# hybrid genome assembly
quast -o 06_genome_quality_assessment/02_quast/03_hybrid_genome_assembly/quast_results \
    -t 4 \
    05_hybrid_genome_assembly/03_hybrid_assembly/assembly.fasta \
    --circos --glimmer --rna-finding --conserved-genes-finding

################### genome quality assessment using busco ###################
conda activate 04c_busco
# short reads only assembly         
busco -i 05_hybrid_genome_assembly/01_short_reads_only_assembly/assembly.fasta \
    -o busco_results_short \
    --out_path 06_genome_quality_assessment/03_busco/01_short_reads_only_assembly/ \
    -l bacteria_odb10 -m genome -c 4

# long reads only assembly
busco -i 05_hybrid_genome_assembly/02_long_reads_only_assembly/assembly.fasta \
    -o busco_results_long \
    --out_path 06_genome_quality_assessment/03_busco/02_long_reads_only_assembly/ \
    -l bacteria_odb10 -m genome -c 4

# hybrid genome assembly
busco -i 05_hybrid_genome_assembly/03_hybrid_assembly/assembly.fasta \
    -o busco_results_hybrid \
    --out_path 06_genome_quality_assessment/03_busco/03_hybrid_genome_assembly/ \
    -l bacteria_odb10 -m genome -c 4

# Generate BUSCO plots (run after all BUSCO analyses complete)
generate_plot.py -wd 06_genome_quality_assessment/03_busco/01_short_reads_only_assembly/busco_results_short
generate_plot.py -wd 06_genome_quality_assessment/03_busco/02_long_reads_only_assembly/busco_results_long
generate_plot.py -wd 06_genome_quality_assessment/03_busco/03_hybrid_genome_assembly/busco_results_hybrid

################### genome annotation using prokka ###################
conda activate 05_genome_annotation
# short reads only assembly
prokka --outdir 07_genome_annotation/01_prokka/01_short_reads_only_assembly/ \
    --prefix codanics_prokka_short_reads_only \
    --kingdom Bacteria --addgenes --cpus 4 \
    05_hybrid_genome_assembly/01_short_reads_only_assembly/assembly.fasta --force
# long reads only assembly
prokka --outdir 07_genome_annotation/01_prokka/02_long_reads_only_assembly/ \
    --prefix codanics_prokka_long_reads_only \
    --kingdom Bacteria --addgenes --cpus 4 \
    05_hybrid_genome_assembly/02_long_reads_only_assembly/assembly.fasta --force
# hybrid genome assembly
prokka --outdir 07_genome_annotation/01_prokka/03_hybrid_genome_assembly/ \
    --prefix codanics_prokka_hybrid_genome_assembly \
    --kingdom Bacteria --addgenes --cpus 4 \
    05_hybrid_genome_assembly/03_hybrid_assembly/assembly.fasta --force

################### genome annotation using bakta ###################
conda activate 05_genome_annotation
# short reads only assembly
bakta 05_hybrid_genome_assembly/01_short_reads_only_assembly/assembly.fasta --db /home/kpchuang/Documents/databases_important/bakta_db/db-light \
    -t 4 --verbose -o 07_genome_annotation/02_bakta/01_short_reads_only_assembly/ \
    --prefix codanics_bakta_short_reads_only \
    --force

# long reads only assembly
bakta 05_hybrid_genome_assembly/02_long_reads_only_assembly/assembly.fasta --db /home/kpchuang/Documents/databases_important/bakta_db/db-light \
    -t 4 --verbose -o 07_genome_annotation/02_bakta/02_long_reads_only_assembly/ \
    --prefix codanics_bakta_long_reads_only \
    --force

# hybrid genome assembly
bakta 05_hybrid_genome_assembly/03_hybrid_assembly/assembly.fasta --db /home/kpchuang/Documents/databases_important/bakta_db/db-light \
    -t 4 --verbose -o 07_genome_annotation/02_bakta/03_hybrid_genome_assembly/ \
    --prefix codanics_bakta_hybrid_genome_assembly \
    --force

################## plassembler for plasmid finding #####################
conda activate 06_plassembler
mkdir -p 08_plassembler_output
# this will take around 10-15 minutes to run
plassembler run \
    -d /home/kpchuang/Documents/databases_important/plassembler_db \
    -1 03_reads_processed/short-reads/codanics_1_processed.fastq.gz \
    -2 03_reads_processed/short-reads/codanics_2_processed.fastq.gz \
    -l 03_reads_processed/long_reads/codanics_long_reads_processed.fastq.gz \
    -o 08_plassembler_output/ \
    -t 4 \
    -c 1000000 \
    --min_length 500 \
    --min_quality 8 \
    -f

################## Abricate for AMR genes #####################
mkdir -p 9_abricate_results
conda activate 07_abricate
abricate --list
abricate --db ncbi \
    05_hybrid_genome_assembly/03_hybrid_assembly/assembly.fasta > \
    9_abricate_results/abricate_ncbi_results.tsv
abricate --db resfinder \
    05_hybrid_genome_assembly/03_hybrid_assembly/assembly.fasta > \
    9_abricate_results/abricate_resfinder_results.tsv
abricate --db card \
    05_hybrid_genome_assembly/03_hybrid_assembly/assembly.fasta > \
    9_abricate_results/abricate_card_results.tsv
abricate --db vfdb \
    05_hybrid_genome_assembly/03_hybrid_assembly/assembly.fasta > \
    9_abricate_results/abricate_vfdb_results.tsv
# combine
abricate --summary 9_abricate_results/*.tsv > 9_abricate_results/abricate_summary.tsv

################## genomad #####################
mkdir -p 10_genomad_results
cp 07_genome_annotation/01_prokka/03_hybrid_genome_assembly/codanics_prokka_hybrid_genome_assembly.fna \
    10_genomad_results/
conda activate 08_genomad
cd 10_genomad_results

# for relaxed run
genomad \
    end-to-end \
    --cleanup \
    --splits 8 \
    codanics_prokka_hybrid_genome_assembly.fna \
    genomad_output_relaxed \
    /home/kpchuang/Documents/databases_important/genomad_db/genomad_db \
    --relaxed

# for conservative run
genomad \
    end-to-end \
    --cleanup \
    --splits 8 \
    codanics_prokka_hybrid_genome_assembly.fna \
    genomad_output_conservative \
    /home/kpchuang/Documents/databases_important/genomad_db/genomad_db \
    --conservative

# you may also run genomad one by one module as per your requirement
# Run genomad modules one by one
genomad annotate codanics_prokka_hybrid_genome_assembly.fna genomad_output \
    /home/kpchuang/Documents/databases_important/genomad_db/genomad_db
genomad find-proviruses codanics_prokka_hybrid_genome_assembly.fna genomad_output \
    /home/kpchuang/Documents/databases_important/genomad_db/genomad_db
genomad marker-classification codanics_prokka_hybrid_genome_assembly.fna genomad_output \
    /home/kpchuang/Documents/databases_important/genomad_db/genomad_db
genomad nn-classification codanics_prokka_hybrid_genome_assembly.fna genomad_output
genomad aggregated-classification codanics_prokka_hybrid_genome_assembly.fna genomad_output
genomad score-calibration codanics_prokka_hybrid_genome_assembly.fna genomad_output
genomad summary codanics_prokka_hybrid_genome_assembly.fna genomad_output

# Return to original directory
cd ..
