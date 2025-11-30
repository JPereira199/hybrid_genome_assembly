########################
# 5) Estadísticas de ensamblado
########################

rule assembly_stats_canu:
    """
    Estadísticas del ensamblado bruto de Canu
    (antes de cualquier ronda de Racon).
    """
    input:
        RES_DIR / "assembly" / f"{PREFIX}.contigs.fasta"
    output:
        RES_DIR / "stats" / "assembly_canu.tsv"
    threads: 1
    log:
        LOGS_DIR / "assembly_stats" / "canu.log"
    benchmark:
        BENCH_DIR / "assembly_stats" / "canu.tsv"
    conda:
        ENV_DIR / "assembly_stats.yaml"
    shell:
        r"""
        mkdir -p {RES_DIR}/stats \
                 $(dirname {log})

        assembly-stats {input} > {output} 2> {log}
        """


rule assembly_stats_racon:
    """
    Estadísticas del ensamblado después de Racon.
    """
    input:
        FINAL_RACON
    output:
        RES_DIR / "stats" / "assembly_racon.tsv"
    threads: 1
    log:
        LOGS_DIR / "assembly_stats" / "racon.log"
    benchmark:
        BENCH_DIR / "assembly_stats" / "racon.tsv"
    conda:
        ENV_DIR / "assembly_stats.yaml"
    shell:
        r"""
        mkdir -p {RES_DIR}/stats \
                 $(dirname {log})

        assembly-stats {input} > {output} 2> {log}
        """


rule assembly_stats_pilon:
    """
    Estadísticas del ensamblado final después de Pilon.
    """
    input:
        FINAL_PILON
    output:
        RES_DIR / "stats" / "assembly_pilon.tsv"
    threads: 1
    log:
        LOGS_DIR / "assembly_stats" / "pilon.log"
    benchmark:
        BENCH_DIR / "assembly_stats" / "pilon.tsv"
    conda:
        ENV_DIR / "assembly_stats.yaml"
    shell:
        r"""
        mkdir -p {RES_DIR}/stats \
                 $(dirname {log})

        assembly-stats {input} > {output} 2> {log}
        """
