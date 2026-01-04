################## short reads quality control tools ##################
# Initialize conda
eval "$(conda shell.bash hook)"

# 01_fastqc and fastp
conda create -n 01_short_read_qc -y
conda activate 01_short_read_qc

# for quality check
conda install bioconda::fastqc -y

# for quality check and trimming
conda install bioconda::fastp -y

# 02_multiqc
conda create -n 02_multiqc -y
conda activate 02_multiqc
conda install bioconda::multiqc -y

################### long reads quality control tools ###################
# NanoPlot
conda create -n 03a_long_read_nanoplot -y
conda activate 03a_long_read_nanoplot
conda install bioconda::nanoplot -y
python -m pip install 'kaleido>=1.0.0'
python -m pip install pillow
# nanofilt
conda create -n 03b_long_read_nanofilt -y
conda activate 03b_long_read_nanofilt
conda install bioconda::nanofilt -y
# filtlong
conda create -n 03c_long_read_filtlong -y
conda activate 03c_long_read_filtlong
conda install bioconda::filtlong -y

################### unicycler ###################
conda create -n 04_unicycler -y
conda activate 04_unicycler
conda install bioconda::unicycler -y

# install checkm2 for genome quality assessment
conda create -n 04a_checkm2 -c bioconda -c conda-forge checkm2
conda activate 04a_checkm2
checkm2 -h

# download databases
wget https://zenodo.org/api/records/14897628/files/checkm2_database.tar.gz/content -O /home/kpchuang/Documents/databases_important/checkm2_database.tar.gz
mkdir -p /home/kpchuang/Documents/databases_important/checkm2_database
tar -xzvf /home/kpchuang/Documents/databases_important/checkm2_database.tar.gz -C /home/kpchuang/Documents/databases_important/checkm2_database
export CHECKM2DB=/home/kpchuang/Documents/databases_important/checkm2_database/CheckM2_database/uniref100.KO.1.dmnd

# test run
checkm2 testrun

# install QUAST for additional genome quality assessment
conda create -n 04b_quast -c bioconda quast -y
# update quast to the latest version
pip install quast==5.2
conda activate 04b_quast
# check installation
quast -h
quast --version

# databases
# GRIDSS (needed for structural variant detection)
quast-download-gridss 
# SILVA 16 S rRNA database (needed for reference genome detection in metagenomic datasets)                                                                                                                                                                                                                        
quast-download-silva      
# BUSCO lineage datasets (needed for BUSCO analysis/for searching BUSCO genes)                                                                                                                                                                                                                   
quast-download-busco    

# install busco seperately for busco analysis
conda env remove -n 04c_busco -y
conda create -n 04c_busco -y
conda activate 04c_busco
conda install -c conda-forge -c bioconda busco sepp -y
# check installation
busco -h
busco --version
busco --list-datasets
# download busco lineage databases as per requirement, example for bacteria
# busco --download-lineage bacteria_odb12
# downloaded datasets will be stored in conda env path under /busco_downloads

# genome annotation
conda env remove -n 05_genome_annotation -y     
conda create -n 05_genome_annotation -c bioconda -c conda-forge prokka bakta -y
conda activate 05_genome_annotation
# check installation
prokka --listdb
bakta --version

## bakta database download
# bakta_db download --output /home/kpchuang/Documents/databases_important/bakta_db --type full
## manual way will end with 4GB
mkdir -p /home/kpchuang/Documents/databases_important/bakta_db
wget https://zenodo.org/records/14916843/files/db-light.tar.xz \
    -O /home/kpchuang/Documents/databases_important/bakta_db/db-light.tar.xz
tar -xJvf /home/kpchuang/Documents/databases_important/bakta_db/db-light.tar.xz -C /home/kpchuang/Documents/databases_important/bakta_db/
rm /home/kpchuang/Documents/databases_important/bakta_db/db-light.tar.xz
# set BAKTA_DB environment variable
export BAKTA_DB=/home/kpchuang/Documents/databases_important/bakta_db/db-light
# update amrfinderplus database if needed (optional, bakta includes its own)
# Note: The command is 'amrfinder_update' (with underscore)
amrfinder_update --force_update --database /home/kpchuang/Documents/databases_important/amrfinder_db

# plasmid finder with plassembler
# conda install mamba -y
conda create -n 06_plassembler -y
conda activate 06_plassembler
conda install conda-forge::mamba -y
mamba install -c conda-forge -c bioconda plassembler=1.8.1 -y
# download databases and please try several times if you see errors
mkdir -p /home/kpchuang/Documents/databases_important/plassembler_db
plassembler download -d /home/kpchuang/Documents/databases_important/plassembler_db -f

# Identification of antibiotic resistance genes using abricate
conda create -n 07_abricate -y
conda activate 07_abricate
conda install -c conda-forge -c bioconda abricate -y
abricate --check
abricate --list

# geNomad
conda env remove -n 08_genomad -y
conda create -n 08_genomad -y
conda activate 08_genomad
conda install -c conda-forge -c bioconda genomad=1.8 -y
genomad --help
mkdir -p /home/kpchuang/Documents/databases_important/genomad_db
genomad download-database /home/kpchuang/Documents/databases_important/genomad_db
