# Instrucciones para agentes de programación

Antes de modificar el repositorio, leer `README.md` y todos los documentos pertinentes de `docs/`.

## Reglas del proyecto

1. No asumir que el APK de referencia representa el examen oficial actual.
2. No añadir una cuarta/quinta materia ni eliminar una materia oficial sin fuente documental.
3. No crear preguntas de examen de producción inventadas. Los datos de prueba deben marcarse claramente como `DEMO` y nunca mezclarse con contenido real.
4. No reutilizar el banco del APK ni copiar textos de documentos protegidos sin permiso verificado.
5. No colocar respuestas correctas, explicaciones de corrección ni claves en payloads enviados antes de contestar.
6. No usar `SUPABASE_SERVICE_ROLE_KEY`, claves privadas o secretos en código cliente.
7. No modificar el baremo, tiempo o número de preguntas del examen mediante constantes. Son parámetros versionados por municipio y convocatoria.
8. TypeScript estricto; validación de entradas en servidor y cliente con esquemas compartidos cuando tenga sentido.
9. Cada cambio debe incluir pruebas proporcionadas al riesgo.
10. No crear commits, publicar, desplegar, migrar producción ni gastar dinero sin una orden expresa del propietario del proyecto.

## Forma de trabajar

- Un hito y una tarea concreta por cambio.
- Inspeccionar el estado actual antes de editar.
- Presentar un plan corto cuando el cambio afecte a varias capas.
- No sobrescribir trabajo de otra sesión ni borrar archivos no relacionados.
- Ejecutar las pruebas pertinentes y comunicar qué se ejecutó realmente.
- Separar hechos verificados, hipótesis y pendientes.
- Si una fuente oficial no permite confirmar un dato, dejarlo pendiente; no rellenarlo con una suposición.

## Definition of done

Una tarea está terminada solo si cumple sus criterios de aceptación, tiene pruebas relevantes, no introduce secretos ni fugas de respuestas, y la documentación afectada queda actualizada.
