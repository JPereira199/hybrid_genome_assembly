# 🧬 Hybrid Genome Assembly Pipeline

**Nanopore → Canu → Racon → Pilon**
Implementado en **Snakemake**

Este repositorio contiene un pipeline modular para ensamblaje híbrido usando lecturas **Nanopore** (construcción) y **Illumina** (pulido final). El workflow está dividido en módulos (`rules/`) y usa entornos Conda específicos para cada etapa.

---

## 📦 Estructura del proyecto

```
.
├── Snakefile
├── rules/
│   ├── qc.smk
│   ├── canu.smk
│   ├── racon.smk
│   ├── pilon.smk
│   └── stats.smk
├── config/config.yaml
├── envs/
├── results/
├── logs/
├── benchmarks/
└── report/
```

---

## ⚙️ Configuración

Edita `config/config.yaml`:

```yaml
ont_reads: "data/nanopore.fastq.gz"
illumina_r1: "data/r1.fastq.gz"
illumina_r2: "data/r2.fastq.gz"

prefix: "assembly"
genome_size: "30m"
threads: 32
racon_rounds: 3
canu_max_memory: "64g"
```

---

## ▶️ Ejecución

Dry-run:

```bash
snakemake -n
```

Ejecutar el pipeline:

```bash
snakemake -c 32 --use-conda
```

---

## 📊 Generar reporte

```bash
snakemake --report assembly_report.html
```

El reporte incluye QC, ensamblaje (Canu), pulido (Racon y Pilon) y estadísticas comparativas.

---

## 📌 Requerimientos

* Snakemake
* Conda/Mamba
* Python ≥ 3.10

Las herramientas bioinformáticas se instalan automáticamente mediante los entornos declarados en `envs/`.

---

## 👤 Autor

Joaquín Pereira — 2025
