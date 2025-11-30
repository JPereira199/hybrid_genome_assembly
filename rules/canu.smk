########################
# 2) Ensamblado con Canu
########################

rule canu_assemble:
    """
    Ensamblado de lecturas largas con Canu.
    """
    input:
        ONT_READS
    output:
        assembly = RES_DIR / "assembly" / "{prefix}.contigs.fasta"
    params:
        genome_size = GENOME_SIZE
    threads: THREADS
    log:
        LOGS_DIR / "canu" / "{prefix}.log"
    benchmark:
        BENCH_DIR / "canu" / "{prefix}.tsv"
    conda:
        ENV_DIR / "canu.yaml"
    shell:
        r"""
        mkdir -p {RES_DIR}/assembly \
                 $(dirname {log})

        canu \
          -p {wildcards.prefix} \
          -d {RES_DIR}/assembly \
          maxThreads={threads} \
          maxMemory={config[canu.max_memory]} \
          genomeSize={params.genome_size} \
          stopOnLowCoverage=0 \
          minInputCoverage=0 \
          useGrid=false \
          -nanopore {input} \
          2> {log}

        # Canu produce {RES_DIR}/assembly/{wildcards.prefix}.contigs.fasta
        # que coincide con el output declarado.
        """
