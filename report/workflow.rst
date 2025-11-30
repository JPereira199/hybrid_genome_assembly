Pipeline de ensamblado híbrido
==============================

Este pipeline realiza el ensamblado de un genoma usando lecturas Nanopore
y pulido con lecturas Illumina.

Pasos principales:

- QC de lecturas Nanopore con NanoStat.
- Ensamblado de lecturas largas con Canu.
- Pulido iterativo con Racon (ONT).
- Pulido final del ensamblado con Pilon (Illumina).

Los parámetros clave (por ejemplo `genome_size`, `racon_rounds`, `threads`)
se especifican en `config/config.yaml`.
