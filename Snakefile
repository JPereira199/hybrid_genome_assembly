# Snakefile
# Pipeline de ensamblado con:
# Nanopore -> Canu -> Racon (ONT) -> Pilon (Illumina)

configfile: "config/config.yaml"

import os
from pathlib import Path

ONT_READS    = config["ont_reads"]
ILL_R1       = config["illumina_r1"]
ILL_R2       = config["illumina_r2"]
PREFIX       = config.get("prefix", "assembly")
GENOME_SIZE  = config.get("genome_size", "30m")
THREADS      = int(config.get("threads", 8))
RACON_ROUNDS = int(config.get("racon_rounds", 2))

# Base directories (absolute, based on the workflow root)
BASE_DIR   = Path(workflow.basedir)
ENV_DIR    = BASE_DIR / "envs"
LOGS_DIR   = BASE_DIR / "logs"
RES_DIR    = BASE_DIR / "results"
BENCH_DIR  = BASE_DIR / "benchmarks"

FINAL_RACON = RES_DIR / "polishing" / f"racon_round{RACON_ROUNDS}.fa"
FINAL_PILON = RES_DIR / "pilon" / f"{PREFIX}.pilon.fasta"

# === Global report description (top-level, outside any rule) ===
report: "report/workflow.rst"

include: "rules/qc.smk"
include: "rules/canu.smk"
include: "rules/racon.smk"
include: "rules/pilon.smk"
include: "rules/stats.smk"


########################
# Regla principal
########################

rule all:
    input:
        report(str(RES_DIR / "qc" / "nanostat.txt"),
               caption="report/nanostat_caption.rst",
               category="QC"),
        report(str(FINAL_PILON),
               caption="report/pilon_caption.rst",
               category="Assembly"),
        report(str(RES_DIR / "stats" / "assembly_canu.tsv"),
               caption="report/asm_canu_caption.rst",
               category="Assembly stats"),
        report(str(RES_DIR / "stats" / "assembly_racon.tsv"),
               caption="report/asm_racon_caption.rst",
               category="Assembly stats"),
        report(str(RES_DIR / "stats" / "assembly_pilon.tsv"),
               caption="report/asm_pilon_caption.rst",
               category="Assembly stats")
