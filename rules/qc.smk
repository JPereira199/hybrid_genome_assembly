########################
# 1) QC de lecturas Nanopore
########################

rule nanostat:
    """
    Estadísticas básicas de las lecturas Nanopore.
    """
    input:
        ONT_READS
    output:
        RES_DIR / "qc" / "nanostat.txt"
    threads: 2
    log:
        LOGS_DIR / "nanostat" / "nanostat.log"
    benchmark:
        BENCH_DIR / "nanostat" / "nanostat.tsv"
    conda:
        ENV_DIR / "nanostat.yaml"
    shell:
        r"""
        mkdir -p {RES_DIR}/qc \
                 $(dirname {log})

        NanoStat --fastq {input} > {output} 2> {log}
        """