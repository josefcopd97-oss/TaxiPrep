# Banco de preguntas PostgreSQL — TaxiPrep

## Flujo

1. `/api/demo/questions` consulta `public.questions` mediante el cliente Supabase SSR con clave publishable. La consulta respeta la sesión, los permisos SQL y RLS. Solo toma preguntas publicadas, accesibles, asociadas a un módulo categorizado y a Málaga.
2. Si no encuentra preguntas, devuelve el banco local sintético que ya existía. No oculta errores de SQL: una consulta fallida devuelve 503 y pide revisar la migración.
3. Modo aprendizaje llama a `/api/demo/answer`. Para UUIDs de base de datos, el endpoint usa `public.grade_question_batch`.
4. Modo simulacro llama a `/api/demo/submit`, que envía todas las respuestas de la sesión a la misma función. Las respuestas correctas no se incluyen en el catálogo inicial.

## Modelo

- `modules.category_key`: una de `callejero-itinerarios`, `normativa`, `tarifas`, `accesibilidad`.
- `questions.reference_label`: etiqueta editorial opcional si todavía no existe una fila enlazada de `content_sources`.
- `private.question_keys`: mantiene `correct_option_id` y `explanation` fuera del esquema público.

## RPC `grade_question_batch`

La función se ejecuta como `SECURITY DEFINER`, por eso no confía en RLS por sí sola. Repite explícitamente las comprobaciones de publicación, módulo, versión publicada, municipio activo, fechas de vigencia y acceso preview o entitlement. Comprueba que cada opción pertenece a su pregunta. Solo devuelve `correctOption` y `explanation` cuando el usuario ha enviado una opción. Una pregunta sin contestar no revela su clave.

La función está expuesta únicamente con `EXECUTE` para `anon` y `authenticated`, y no concede lectura a `private.question_keys`.

## Seed de demostración

`0001_demo_question_bank.sql` inserta las doce preguntas sintéticas que ya se utilizaban en el simulador. Conserva en PostgreSQL sus textos, cuatro opciones, respuesta, explicación y referencia editorial. Las guarda en un curso `DEMO-ONLY-2026-01`, con `is_preview=true`, por lo que se pueden probar sin crear cuentas. No son contenido oficial, no están verificadas contra la convocatoria y deben retirarse antes de un lanzamiento comercial.

## Fuera de alcance

Todavía no se persisten intentos ni estadísticas de alumnos en `exam_attempts`. Eso requiere registro/autenticación y funciones de inicio/cierre de intentos con usuario autenticado. Tampoco se ha fijado un baremo oficial: la nota es porcentaje de aciertos.
