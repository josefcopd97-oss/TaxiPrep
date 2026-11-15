# Motor de demostración — primer corte vertical

## Alcance

Esta entrega añade un simulador funcional de demostración a la web Next.js:

- Modo aprendizaje con corrección y explicación después de responder.
- Modo simulacro sin revelar respuestas hasta el envío final.
- Filtro por las cuatro materias usadas como estructura inicial de Málaga.
- Temporizador técnico de demostración: un minuto por pregunta, con máximo de doce minutos.
- Informe de resultados, preguntas sin responder y revisión de explicaciones.
- Reordenación aleatoria de preguntas y opciones.

## Datos y límites

El banco contiene doce preguntas sintéticas (tres por materia). No son preguntas oficiales, no se han validado contra el temario municipal y no deben utilizarse como material de preparación comercial.

La puntuación de la demo es el porcentaje de aciertos entre las preguntas respondidas. No aplica penalizaciones, nota de corte ni baremo municipal. El temporizador tampoco representa una duración oficial.

## Seguridad de respuestas

`GET /api/demo/questions` devuelve enunciados y opciones, pero excluye identificador de respuesta correcta y explicación.

`POST /api/demo/answer` devuelve la corrección y explicación únicamente después de recibir la respuesta del modo aprendizaje.

`POST /api/demo/submit` realiza la corrección final en servidor y devuelve el informe después de finalizar el modo simulacro.

Esto es una primera implementación de demostración sin autenticación, persistencia, limitación de peticiones ni trazabilidad de sesión. No usar estos endpoints como motor de evaluación comercial. Antes de producción se deberán vincular a una sesión de examen generada en servidor, guardar intentos en PostgreSQL, aplicar controles de abuso y auditar las respuestas.

## Rutas

- `/simulador`: interfaz del simulador.
- `/api/demo/questions`: catálogo público sin claves de respuesta.
- `/api/demo/answer`: corrección individual del modo aprendizaje.
- `/api/demo/submit`: corrección final.

## Criterios manuales de aceptación

1. La página de inicio enlaza al simulador.
2. El banco carga 12 preguntas, distribuidas en cuatro categorías.
3. En modo aprendizaje no aparece la explicación antes de contestar.
4. En modo simulacro se pueden cambiar respuestas y navegar hacia atrás y adelante.
5. El temporizador llega a cero y envía el intento automáticamente.
6. El resultado distingue correctas, incorrectas y no contestadas.
7. La respuesta correcta y su explicación solo se muestran después de la corrección.
8. La interfaz funciona en escritorio y móvil.
9. Todas las preguntas están claramente identificadas como sintéticas y no oficiales.
