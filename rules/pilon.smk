########################
# 4) Pulido final con Illumina: BWA + Pilon
########################

rule bwa_index:
    """
    Indexar el ensamblado pulido (ONT) para BWA y crear
    results/pilon{{prefix}}.fa.
    """
    input:
        FINAL_RACON
    output:
        ref  = RES_DIR / "pilon" / "{prefix}.fa",
        done = RES_DIR / "pilon" / "{prefix}.bwa.index.done"
    threads: 2
    log:
        LOGS_DIR / "bwa" / "index_{prefix}.log"
    benchmark:
        BENCH_DIR / "bwa" / "index_{prefix}.tsv"
    conda:
        ENV_DIR / "bwa.yaml"
    shell:
        r"""
        mkdir -p {RES_DIR}/pilon \
                 $(dirname {log})

        ln -sf $(realpath {input}) {output.ref}

        bwa index {output.ref} 2> {log}

        touch {output.done}
        """


rule bwa_mem:
    """
    Mapear lecturas Illumina al ensamblado pulido para que Pilon pueda corregir errores.
    """
    input:
        index_done = RES_DIR / "pilon" / "{prefix}.bwa.index.done",
        r1 = ILL_R1,
        r2 = ILL_R2
    output:
        bam = RES_DIR / "pilon" / "{prefix}.illumina.bam",
        bai = RES_DIR / "pilon" / "{prefix}.illumina.bam.bai"
    params:
         ref = lambda wildcards: RES_DIR / "pilon" / f"{wildcards.prefix}.fa"
    threads: THREADS
    log:
        LOGS_DIR / "bwa" / "mem_{prefix}.log"
    benchmark:
        BENCH_DIR / "bwa" / "mem_{prefix}.tsv"
    conda:
        ENV_DIR / "bwa_samtools.yaml"
    shell:
        r"""
        mkdir -p $(dirname {log})

        bwa mem -t {threads} {params.ref} {input.r1} {input.r2} \
          2> {log} \
          | samtools sort -@ {threads} -o {output.bam}

        samtools index {output.bam}
        """


rule pilon:
    """
    Pulido final del ensamblado usando Illumina con Pilon.
    """
    input:
        ref = RES_DIR / "pilon" / "{prefix}.fa",
        bam = RES_DIR / "pilon" / "{prefix}.illumina.bam"
    output:
        fasta = RES_DIR / "pilon" / "{prefix}.pilon.fasta"
    threads: THREADS
    log:
        LOGS_DIR / "pilon" / "{prefix}.log"
    benchmark:
        BENCH_DIR / "pilon" / "{prefix}.tsv"
    conda:
        ENV_DIR / "pilon.yaml"
    shell:
        r"""
        mkdir -p $(dirname {log})

        pilon \
          --genome {input.ref} \
          --frags {input.bam} \
          --output {wildcards.prefix}.pilon \
          --outdir {RES_DIR}/pilon \
          --threads {threads} \
          > {log} 2>&1
        """
