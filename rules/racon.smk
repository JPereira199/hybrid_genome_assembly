########################
# 3) Pulido ONT: minimap2 + Racon (varias rondas)
########################

def racon_input_assembly(wildcards):
    """
    Para la ronda 1, usamos el ensamblado de Canu.
    Para las rondas >1, usamos el resultado de la ronda anterior de Racon.
    """
    round_i = int(wildcards.round)
    if round_i == 1:
        return RES_DIR / "assembly" / f"{PREFIX}.contigs.fasta"
    else:
        prev = round_i - 1
        return RES_DIR / "polishing" / f"racon_round{prev}.fa"


rule minimap2_racon:
    """
    Alineación de lecturas ONT contra el ensamblado actual,
    para servir de entrada a Racon.
    """
    input:
        assembly = racon_input_assembly,
        reads    = ONT_READS
    output:
        RES_DIR / "mapping" / "minimap2.round{round}.paf"
    threads: THREADS
    log:
        LOGS_DIR / "minimap2" / "racon_round{round}.log"
    benchmark:
        BENCH_DIR / "minimap2" / "racon_round{round}.tsv"
    conda:
        ENV_DIR / "minimap2.yaml"
    shell:
        r"""
        mkdir -p {RES_DIR}/mapping \
                 $(dirname {log})

        minimap2 -x map-ont -t {threads} {input.assembly} {input.reads} \
          > {output} 2> {log}
        """


rule racon:
    """
    Pulido de ensamblado con Racon usando lecturas ONT.
    """
    input:
        reads    = ONT_READS,
        assembly = racon_input_assembly,
        mapping  = RES_DIR / "mapping" / "minimap2.round{round}.paf"
    output:
        RES_DIR / "polishing" / "racon_round{round}.fa"
    threads: THREADS
    log:
        LOGS_DIR / "racon" / "racon_round{round}.log"
    benchmark:
        BENCH_DIR / "racon" / "racon_round{round}.tsv"
    conda:
        ENV_DIR / "racon.yaml"
    shell:
        r"""
        mkdir -p {RES_DIR}/polishing \
                 $(dirname {log})

        racon \
          -t {threads} \
          {input.reads} \
          {input.mapping} \
          {input.assembly} \
          > {output} 2> {log}
        """
