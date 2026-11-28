# ADC y adaptación de señal: ejercicios resueltos para el 2do parcial práctico de TD2

Técnicas Digitales II, UTN-FRC, 2026. TP7: Conversores ADC.

## Alcance según la profe

"Unidad ADC: los primeros ejercicios." Lo central: cantidad de bits, ganancia del adaptador, desplazamiento de nivel para señales bipolares, resolución del sistema y valor máximo medible.

## Fórmulas

| Qué | Fórmula |
|---|---|
| Cuentas necesarias | `cuentas = rango / resolución` |
| Bits | el menor `N` con `2^N ≥ cuentas` |
| Escalón del ADC | `V_LSB = Vref / 2^N` |
| Tensión de un paso del sensor | `V_paso = sensibilidad · resolución` |
| Ganancia, si dan resolución | `G = V_LSB / V_paso` |
| Ganancia, si piden aprovechar todo el ADC | `G = Vref / rango de tensión` |
| Resolución del sistema | `res = rango físico / 2^N` |
| Máximo medible | `(2^N − 1) · resolución` |

- Si la señal viene de un sensor, primero se pasa todo a tensión: `V = sensibilidad · magnitud`.
- Antes de dividir, pasar todo a la misma unidad (g y mg, V y mV).
- Se usa `2^N − 1` en el máximo porque el código más alto es `2^N − 1`: el 0 también es un código.

**La trampa de la ganancia:** fijarse qué da el enunciado. Con resolución, `G = V_LSB / V_paso` (ejemplo 2: G = 2,441). Sin resolución y pidiendo aprovechar el ADC, `G = Vref / rango` (ejemplo 1: G = 1,25).

## Señal bipolar

El ADC unipolar solo acepta de 0 a Vref. Dos pasos:

1. **Desplazar:** sumar `|Vmín|` para que la señal arranque en 0.
2. **Amplificar:** con la ganancia que corresponda.

Se hace con un **sumador no inversor**: la señal `vi` entra por R1, la continua `V2` por R2, las dos al terminal no inversor; R3 y R4 son la realimentación. Con `R1 ∥ R2 = R3 ∥ R4` y además `R1 = R2`:

```text
vo = (vi + V2) · R3 / (2·R1)
```

Si la señal ya arranca en 0, alcanza con un **no inversor**: `G = 1 + Rf / R1`.

## Código de salida a tensión

Con truncamiento, el código `k` representa todo un escalón:

```text
k · V_LSB  ≤  Vin  <  (k + 1) · V_LSB
```

## Ejemplos resueltos del TP7 (solución de la cátedra)

### Ejemplo 1: señal bipolar

Señal de −2 V a 2 V. ADC de 0 a 5 V.

- Se suma `V2 = 2 V`: la señal queda de 0 a 4 V.
- `G = 5 V / 4 V = 1,25`.
- Con `R1 = R2 = 12 kΩ`: `R3 / (2·12 kΩ) = 1,25`, entonces `R3 = 15 kΩ`.
- `R1 ∥ R2 = 6 kΩ`, así que `R3 ∥ R4 = 6 kΩ` y `R4 = 10 kΩ`.

### Ejemplo 2: bits y ganancia con resolución dada

Señal de 0 a 2 V, resolución 0,5 mV, Vref = 5 V.

```text
cuentas = 2 V / 0,5 mV = 4000
N ≥ log2(4000) = 11,97  →  N = 12 bits (4096 niveles)
V_LSB = 5 V / 4096 = 1,2207 mV
G = 1,2207 mV / 0,5 mV = 2,441
```

Con esa ganancia, 2 V a la entrada dan unos 4,883 V y 4000 cuentas.

## Ejercicios del TP7 (resultados calculados por mí, no por la cátedra)

### Ejercicio 1

Señal de 0 a 3 V, resolución 0,5 mV, Vref = 5 V.

```text
cuentas = 3 V / 0,5 mV = 6000
2^12 = 4096 < 6000 ≤ 8192 = 2^13  →  N = 13 bits
V_LSB = 5 V / 8192 = 0,6104 mV
G = 0,6104 mV / 0,5 mV ≈ 1,221
```

### Ejercicio 2

Señal de −1 a 1 V, resolución 0,1 mV, ADC unipolar con Vref = 5 V.

```text
cuentas = 2 V / 0,1 mV = 20000
2^14 = 16384 < 20000 ≤ 32768 = 2^15  →  N = 15 bits
V_LSB = 5 V / 32768 = 0,1526 mV
G = 0,1526 mV / 0,1 mV ≈ 1,526
```

Adaptación: sumar `V2 = 1 V` (la señal queda de 0 a 2 V) y amplificar por 1,526 con un sumador no inversor: `R3 / (2·R1) = 1,526`.

### Ejercicio 3

Balanza: sensor de 0 a 100 mV para 0 a 5 kg. ADC de 12 bits, Vref = 3,3 V.

```text
G = 3,3 V / 0,1 V = 33          (aprovechar toda la excursión)
V_LSB = 3,3 V / 4096 = 0,806 mV
resolución = 5000 g / 4096 ≈ 1,22 g/cuenta
```

Circuito: amplificador no inversor, `1 + Rf / R1 = 33`, o sea `Rf / R1 = 32`. Con `R1 = 1 kΩ`, `Rf = 32 kΩ`. Con valores comerciales, `Rf = 31,6 kΩ` (E96) da G = 32,6: 100 mV dan 3,26 V y no satura. Un valor más grande, como 33 kΩ, da G = 34 y 3,4 V, que se pasa de Vref.

### Ejercicio 4

ADC de 10 bits, Vref = 3,5 V, salida `1100011010`.

```text
1100011010 = 512 + 256 + 16 + 8 + 2 = 794
V_LSB = 3,5 V / 1024 = 3,418 mV
794 · 3,418 mV = 2,7139 V
795 · 3,418 mV = 2,7173 V
```

Con truncamiento: `2,7139 V ≤ Vin < 2,7173 V`.

## Cuestionario de repaso 2 (respuestas de la UV)

### Pregunta 10: balanza de alta precisión

Rango de 0 a 250 g, resolución 5 mg, celda de carga de 10 µV/mg, Vref = 5 V.

```text
250 g = 250000 mg
cuentas = 250000 mg / 5 mg = 50000
2^15 = 32768 < 50000 ≤ 65536 = 2^16  →  N = 16 bits

V_LSB  = 5 V / 65536 = 76,29 µV
V_paso = 10 µV/mg · 5 mg = 50 µV
G = 76,29 / 50 ≈ 1,526  →  la UV acepta 1,52

máximo = (2^16 − 1) · 5 mg = 65535 · 5 mg = 327675 mg
```

| Bits | Ganancia | Máximo |
|---|---|---|
| 16 | 1,52 | 327675 mg |

**La trampa:** el máximo no es 250000 mg (el rango pedido). Es lo que puede contar el ADC elegido: 16 bits dan más cuentas de las necesarias.

Comprobación: 327675 mg · 10 µV/mg = 3,277 V en la celda; por 1,526 da unos 5 V = Vref.

### Pregunta 11: transductor

Transductor de 40 µV/kg, carga de hasta 4 kg, ADC de 12 bits. Máxima resolución entera en gramos.

```text
4000 g / 4096 = 0,977 g  →  resolución entera: 1 g
```

Respuesta: **1 g**.

## Otros ejercicios del TP7, por si acaso (calculados por mí)

**Ejercicio 5 (Sample & Hold).** ADC de 10 bits, Vref = 5 V, `tc = 10 ms`, señal que cambia 0,5 mV/ms. `1 LSB = 5 V / 1024 = 4,88 mV`. Durante la conversión la señal cambia `0,5 mV/ms · 10 ms = 5 mV`, que es más que 1 LSB: **hace falta Sample & Hold**.

**Ejercicio 6 (temperatura).** 1 mV/K, de −10 °C a 100 °C: la señal va de −10 mV a 100 mV. Desplazamiento de +10 mV, rango 110 mV, `G = 3,3 V / 0,11 V = 30`. Resolución: `110 °C / 1024 ≈ 0,107 °C/LSB`.

**Ejercicio 7 (muestreo).** Filtro de 1 MHz: ancho de banda máximo 1 MHz. Nyquist: `fs ≥ 2 MHz`. Tiempo máximo por muestra: `1 / 2 MHz = 0,5 µs`.

**Ejercicio 8 (multiplexor).** 12 canales, `tc = 12,5 µs`. Una vuelta completa tarda `12 · 12,5 µs = 150 µs`, así que cada señal se muestrea a `1 / 150 µs ≈ 6,67 kHz`.

**Ejercicio 9 (aproximaciones sucesivas).** 4 bits, Vref = 5 V, `Vin = 1,3 V`, `LSB = 0,3125 V`.

| Paso | Prueba | DAC | ¿DAC ≤ Vin? | Bit |
|---|---|---|---|---|
| 1 | 1000 | 2,5 V | no | 0 |
| 2 | 0100 | 1,25 V | sí | 1 |
| 3 | 0110 | 1,875 V | no | 0 |
| 4 | 0101 | 1,5625 V | no | 0 |

Resultado: `0100` = 4.

**Ejercicio 10.** 10 bits, Vref = 1 V, `Vin = 0,6 V`: `0,6 / (1/1024) = 614,4`, código **614** = `1001100110`. Con reloj de 10 kHz y un bit por ciclo: `tc = 10 / 10 kHz = 1 ms`.

**Ejercicio 11 (batería).** De 0 a 15 V con ADC de 12 bits y Vref = 3,3 V. Relación del divisor: `3,3 / 15 = 0,22`. Con `R1 = 39 kΩ` arriba y `R2 = 11 kΩ` abajo: `11 / 50 = 0,22`. Resolución en tensión de batería: `15 V / 4096 ≈ 3,66 mV`.

## Receta

1. Pasar todo a tensión y a la misma unidad. Calcular el rango.
2. Si es bipolar, sumar el desplazamiento.
3. Calcular cuentas, bits y `V_LSB`.
4. Elegir la fórmula de ganancia según si dan resolución o no.
5. Elegir el circuito y las resistencias. Calcular la resolución y el máximo.
