# Auditoría del APK aportado — referencia funcional

## 1. Qué incluye el archivo inspeccionado

El APK contiene `assets/www/index.html`; la interfaz principal es HTML/JavaScript empaquetado dentro de una aplicación Android. El HTML extraído y la vista de PC suministrada son idénticos en esta inspección.

### Inventario del banco embebido

- 344 preguntas.
- 224 preguntas etiquetadas como `Callejero`.
- 61 preguntas etiquetadas como `Tarifas`.
- 59 preguntas etiquetadas como `Normativa`.
- Todas tienen cuatro opciones, explicación y referencia textual.
- Se detecta una pregunta duplicada literalmente: «¿Cuál es el servicio mínimo con origen en el Palacio FYCMA?».
- No existe categoría `Accesibilidad`.

### Comportamiento del simulador

- 30 modelos predefinidos.
- 60 preguntas por modelo.
- El generador selecciona 20 preguntas de cada una de las categorías Tarifas, Normativa y Callejero.
- Baraja preguntas y opciones.
- Muestra la respuesta correcta y explicación inmediatamente tras responder.
- Acierto: +1; error: -0,10; blanco: 0; umbral mostrado: 30/60.
- No se encontró cronómetro en el HTML.
- Resultados en `localStorage`, máximo 200 registros, exportación CSV.
- No se encontró `fetch`, `XMLHttpRequest` ni WebSocket en el HTML inspeccionado.

## 2. Interpretación

Es una referencia útil para el alcance mínimo de un simulador: cuatro opciones, explicación por pregunta, banco por materia, simulacros y revisión de resultados. No debe tomarse como modelo completo ni como fuente de verdad del examen.

La proporción 20/20/20 es una decisión del generador del APK, no una distribución acreditada por la convocatoria municipal consultada.

El umbral y la penalización coinciden con anuncios municipales de examen de 2025 consultados, pero no aparecen en la convocatoria general 2026 revisada. Deben modelarse como configuración histórica hasta confirmar las normas de desarrollo de la siguiente prueba.

## 3. Qué aprovechamos como concepto

- Simulacro con preguntas aleatorias.
- Explicación pedagógica posterior a la respuesta.
- Referencia de fuente junto a la explicación.
- Historial y revisión de errores.
- Resultados por materia.

## 4. Qué hacemos mejor

- Cuatro bloques oficiales de contenido, incluida accesibilidad.
- Cronómetro configurable y modo examen sin mostrar soluciones hasta finalizar.
- Separar práctica guiada de simulacro realista.
- No fijar porcentajes por materia sin evidencia oficial.
- Diagnóstico de nivel y plan adaptativo.
- Banco central y versionado remoto.
- Progreso sincronizado entre dispositivos.
- Preguntas verificadas y trazables.
- Callejero con localización e itinerarios, no solo preguntas de memoria.
- Seguridad: las respuestas correctas no se descargan al cliente antes de contestar.

## 5. Límite de reutilización

El APK se utiliza solo como referencia de comportamiento y alcance. No se copiarán código, diseño distintivo, textos, preguntas o explicaciones sin comprobar titularidad y permiso. TaxiPrep tendrá un banco editorial propio basado en fuentes oficiales y contenido original.
