# TP5 — Unidad Procesadora Harvard (Punto 4)

**Materia:** Técnicas Digitales II (4to Año) — UTN Facultad Regional Córdoba  
**Comisión:** 4R2  
**Docente Teórico:** Dr. Ing. Guillermo Steiner  
**Docente Práctico:** Dra. Ing. Estefanía Pereyra  
**Integrantes del Grupo:**
1. **Braida Agustín** (Legajo: 404621)
2. **Ernst Pedro** (Legajo: 400624)
3. **Polizze Tomás** (Legajo: 400793)
4. **Rao Valentino** (Legajo: 402308)

**Modalidad:** Entrega Grupal UV (Punto 4 de `ejercicio_adicional.pdf` como evidencia)  
**Formato de Informe:** IEEE Journal Standard (`plantilla.cls` basada en `IEEEtran`, 2 páginas compactas, ahorro de tinta / *light fonts*, captura real de simulación ModelSim).

---

## 📦 Entregables Listos para la UV

- 📑 **Informe IEEE (PDF):** [`td2_informe_tp5_punto4.pdf`](file:///mnt/c/Users/valen/Documents/Valen/Facultad/4to/tecnicas_digitales_2/practico/tps/tp5/td2_informe_tp5_punto4.pdf) (2 páginas en 2 columnas, formato oficial IEEEtran).
- 📦 **Fuentes del informe (ZIP):** [`td2_informe_tp5_punto4.zip`](file:///mnt/c/Users/valen/Documents/Valen/Facultad/4to/tecnicas_digitales_2/practico/tps/tp5/td2_informe_tp5_punto4.zip) (`.tex`, plantilla IEEE y captura de las ondas).
- 💻 **Directorio de Fuentes:** [`punto4/`](file:///mnt/c/Users/valen/Documents/Valen/Facultad/4to/tecnicas_digitales_2/practico/tps/tp5/punto4/) (SystemVerilog, script ModelSim y Makefile).

---

## 🛠️ Arquitectura Implementada (Morris Mano / Harvard)

A diferencia del módulo preliminar (Punto 3, con 7 registros en serie ALU $\to$ Shifter), el **Punto 4** implementa la arquitectura canónica de **M. Morris Mano** bajo arquitectura **Harvard**:

```mermaid
graph TD
    CLK((clk)) --> RF[Banco de Registros: R0..R3]
    RESET((reset_n)) --> RF
    
    DA[D_address 2b] --> RF
    AA[A_address 2b] --> RF
    BA[B_address 2b] --> RF
    LOAD[Load_Enable 1b] --> RF
    
    RF -->|A_data| BUS_A[BUS A]
    RF -->|B_data| MUX_B{MUX B}
    CONST[Constant_IN] --> MUX_B
    MB[MB_select] --> MUX_B
    
    BUS_A --> ADDR_OUT[Address out]
    BUS_A --> FU[Function Unit: ALU paralela a Shifter]
    MUX_B -->|BUS B| DATA_OUT[Data out]
    MUX_B -->|BUS B| FU
    
    FS[FS 4:0] --> FU
    FU -->|F| MUX_D{MUX D}
    FU --> V[Flag V: Desborde Ca2]
    FU --> C[Flag C: Acarreo Cout]
    FU --> N[Flag N: Bit Signo MSB]
    FU --> Z[Flag Z: Zero Detect]
    
    DATA_IN[Data in] --> MUX_D
    MD[MD_select] --> MUX_D
    
    MUX_D -->|D_data| RF
```

---

## 🚩 Banderas de Estado $\{V, C, N, Z\}$ según la Cátedra (Clases 14 y 15)

Las cuatro banderas se exponen como salidas booleanas individuales (`output logic v, c, n, z`) en el módulo de jerarquía superior `unidad_procesadora.sv`:

1. **Cero ($Z$):** Activo en nivel alto ($1$) cuando todos los bits del resultado son cero. Implementado mediante un detector de cero ($NOR$ de todos los bits de $F$).
2. **Negativo ($N$):** Copia directa del bit más significativo ($F[3]$). En Complemento a 2, $1$ indica que el número es estrictamente negativo.
3. **Acarreo ($C$):** Acarreo de salida ($C_4$) del sumador. En suma indica acarreo no signado; en resta por complemento a 2 ($A + \overline{B} + 1$), $C=1$ indica ausencia de préstamo ($A \geq B$ sin signo). En operaciones lógicas se fuerza a $0$.
4. **Desborde ($V$):** Señal de desborde aritmético en Complemento a 2 ($[-8, +7]$ en 4 bits). Se calcula mediante $V = C_4 \oplus C_3$. En operaciones lógicas se fuerza a $0$.

---

## 🧪 Operaciones Aritméticas Verificadas en el Testbench

| Paso | Microoperación | Palabra de Control | Destino | Resultado | $V$ | $C$ | $N$ | $Z$ | Banderas $\{V,C,N,Z\}$ |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **1** | Carga desde Memoria: $R_0 \leftarrow Data\_in$ | `0x2001` | $R_0$ | **`0x5`** (`5`) | `0` | `0` | `0` | `0` | `0000` |
| **2** | Carga desde Memoria: $R_1 \leftarrow Data\_in$ | `0x2801` | $R_1$ | **`0x3`** (`3`) | `0` | `0` | `0` | `0` | `0000` |
| **3** | **Operación Aritmética 1 (Adición):** $R_2 \leftarrow R_0 + R_1 = 5 + 3$ | `0x3084` | $R_2$ | **`0x8`** (`8`) | **`1`** | **`0`** | **`1`** | **`0`** | **`1010`** |
| **4** | **Operación Aritmética 2 (Sustracción):** $R_3 \leftarrow R_2 - R_1 = 8 - 3$ | `0x3C8A` | $R_3$ | **`0x5`** (`5`) | **`1`** | **`1`** | **`0`** | **`0`** | **`1100`** |
| **5** | Adición con Constante Inmediata: $R_0 \leftarrow R_0 + 2 = 5 + 2$ | `0x2044` | $R_0$ | **`0x7`** (`7`) | `1` | `0` | `1` | `0` | `1010` |
| **6** | Desplazamiento Shifter: $R_1 \leftarrow \text{SHL}(R_1) = \text{SHL}(3)$ | `0x28A2` | $R_1$ | **`0x6`** (`6`) | `1` | `0` | `1` | `0` | `1010` |

---

## 💻 Verificación Paso a Paso en WSL

```bash
cd practico/tps/tp5/punto4
make clean
make sim
```

Para abrir las ondas en GTKWave y visualizar `v`, `c`, `n`, `z`:
```bash
gtkwave up.vcd &
```

Para recompilar el informe IEEE:
```bash
# descomprimir td2_informe_tp5_punto4.zip en un directorio de WSL
pdflatex informe_up_punto4.tex
```

---

## 🖥️ Ejecución en ModelSim / QuestaSim

En la consola de ModelSim (`Transcript`):
```tcl
do run_modelsim.do
```
El script agrega las banderas individuales `V (Desborde)`, `C (Acarreo)`, `N (Negativo)` y `Z (Cero)` con código de colores temático y ejecuta la simulación completa ajustando el zoom.
