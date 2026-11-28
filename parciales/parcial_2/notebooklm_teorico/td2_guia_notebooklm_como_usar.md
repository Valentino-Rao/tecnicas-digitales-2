# Cómo usar esta carpeta en NotebookLM (parcial 2 teórico de TD2)

Para repasar con multiple choice desde el celular, por ejemplo en el colectivo.

## 1. Qué subir

Creá un notebook nuevo, por ejemplo "TD2 parcial 2 teórico", y subí estos tres archivos como fuentes:

| Archivo | Qué tiene |
|---|---|
| `td2_resumen_parcial_2do_teorico_teoria.md` | La teoría de las clases 12 a 29, de RTL a ADC |
| `td2_resumen_parcial_2do_teorico_banco_preguntas.md` | Las 26 preguntas de los parciales teóricos de 2018, 2019, 2024 y 2025, con respuesta |
| `td2_guia_parcial_2do_teorico_multiple_choice.md` | 80 preguntas de opción múltiple con respuesta y justificación, más las trampas frecuentes |

Opcional: el PDF `resumenes/td2_resumen_parcial_2do_teorico.pdf` tiene lo mismo, con los diagramas. Este archivo de instrucciones no hace falta subirlo.

## 2. Configurar el chat (una sola vez)

En el chat, tocá el ícono de configuración (**Configurar notebook** o **Personalizar**), elegí el estilo **Personalizado** y pegá esto:

> Sos mi profesor de Técnicas Digitales II y me estás preparando para el segundo parcial teórico del Prof. Steiner (UTN-FRC). Hablame en castellano rioplatense. Usá solo las fuentes del notebook. Cuando te pida preguntas, haceme multiple choice de a una por vez, con 4 opciones (a, b, c y d) y una sola correcta. Esperá mi respuesta antes de corregir. Al corregir, decime si acerté, cuál es la correcta y por qué en dos o tres líneas, y en qué pregunta de parcial (P1 a P26) aparece el tema, si aparece. Las opciones incorrectas tienen que ser errores creíbles, como los de la sección "Trampas frecuentes". Las respuestas tienen que ser cortas porque las leo en el celular.

## 3. Prompts para el chat

Copiá uno y mandalo. Respondé solo con la letra.

**Repaso general (el más útil)**

> Haceme 10 preguntas de multiple choice, de a una, mezclando las tres unidades. Priorizá los temas que más se repitieron en parciales: archivo de registros, stack, SAR, R-2R, pipeline y banderas. No repitas preguntas literales del banco: armá variantes nuevas con otros números o con la idea al revés. Al final decime cuántas acerté y qué tema tengo que repasar.

**Un tema por vez**

> Haceme 8 preguntas de multiple choice solo sobre [ARM: banderas y condiciones / stack y funciones / modos de direccionamiento / corrimientos / archivo de registros y unidad procesadora / datapath y unidad de control / DAC / ADC SAR / sobremuestreo y sigma-delta / pipeline y subrango], de a una.

**Las preguntas reales del profe**

> Tomá las preguntas P1 a P26 del banco de parciales y convertí cada una en una pregunta de multiple choice. Haceme 10 al azar, de a una.

**Verdadero o falso (estilo 2025)**

> Haceme 10 afirmaciones de verdadero o falso sobre preservación de registros, load-store, stack y banderas, de a una. Si es falsa y contesto bien, pedime que justifique en una línea.

**Cuentas rápidas**

> Haceme 6 ejercicios cortos de multiple choice con números: pasos de un SAR de 6 bits con una entrada que elijas, salida de un R-2R de 4 bits, banderas de una suma de 8 bits y dirección de un LDR pre o post-indexado. De a uno.

**Trampas**

> Haceme 8 preguntas de multiple choice pensadas para hacerme caer en las trampas frecuentes de las fuentes. De a una.

**Repaso de errores**

> De las preguntas que erré en esta conversación, haceme otra versión de cada una para ver si ahora las sé.

## 4. Cuestionario automático (Studio)

En la pestaña **Studio**, tocá el lápiz de **Cuestionario** para personalizarlo. Elegí la cantidad de preguntas y la dificultad (difícil sirve más) y pegá en el tema:

> Preguntas conceptuales para el segundo parcial teórico de Técnicas Digitales II: archivo de registros, microoperaciones, banderas con y sin signo, corrimientos de ARM, modos de direccionamiento, stack full descending, preservación de registros, pipeline, lógica condicional del datapath, Sample & Hold, DAC R-2R y Kelvin, ADC SAR, sobremuestreo, sigma-delta y ADC pipeline. En castellano.

Si queda un tema flojo, generá otro cuestionario solo con ese tema.

## 5. Tarjetas didácticas (Studio)

Personalizá las **Tarjetas** con:

> Tarjetas cortas en castellano: de un lado la pregunta o el concepto y del otro la respuesta en una o dos líneas. Incluí las trampas frecuentes, las condiciones con y sin signo, los modos de direccionamiento, cuántas llaves tienen el Kelvin y el R-2R, los pasos del SAR y las ventajas y desventajas de cada ADC.

## 6. Sin mirar la pantalla: resumen de audio

Para cuando no podés leer, personalizá el **Resumen de audio** con:

> En castellano. Hacelo como un quiz entre dos personas: una hace preguntas de opción múltiple del parcial, deja unos segundos para pensar y la otra responde y explica por qué las otras opciones están mal. Cubrí primero los temas que más se repiten en parciales: archivo de registros, stack, SAR, R-2R, pipeline y banderas.
