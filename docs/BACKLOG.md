# Backlog y orden de ejecución

## Hito 0 — Cerrar las incógnitas críticas

- [ ] Obtener los DOCX originales del callejero y de ejemplos de examen.
- [ ] Descargar todos los PDF enlazados desde el portal municipal.
- [ ] Registrar versiones y hashes.
- [ ] Solicitar aclaración municipal si la convocatoria siguiente no publica baremo/número de preguntas.
- [ ] Comprobar permisos de uso de los documentos y preguntas.
- [ ] Revisar el formato real de la convocatoria 2026 celebrada en noviembre cuando se publique su anuncio de normas/resultados.

**Salida:** matriz de temario y parámetros del examen con fuente para cada dato.

## Hito 1 — Fundaciones técnicas

- [ ] Crear proyecto Supabase de desarrollo.
- [ ] Aplicar migración y probar RLS.
- [ ] Configurar variables de entorno y secretos.
- [ ] Implementar Auth y perfiles.
- [ ] Implementar separación alumno/editor/admin.
- [ ] Incorporar pipeline de contenido.

**Salida:** cuenta segura y catálogo de cursos versionado.

## Hito 2 — Primera experiencia educativa vertical

- [ ] Diagnóstico inicial.
- [ ] Lecciones y progreso.
- [ ] Práctica por materia.
- [ ] Corrección en servidor.
- [ ] Historial y repaso de errores.
- [ ] Simulacro cronometrado configurable.

**Salida:** alumno completa un ciclo real desde diagnóstico hasta informe.

## Hito 3 — Contenido Málaga

- [ ] Cuatro módulos oficiales.
- [ ] Lecciones originales.
- [ ] Banco propio revisado.
- [ ] Callejero buscable y práctica de itinerarios.
- [ ] Material de accesibilidad.
- [ ] Auditoría de respuesta/fuente/fecha.

**Salida:** contenido suficiente para una cohorte piloto, con cobertura documentada.

## Hito 4 — Comercial y administración

- [ ] Página de venta.
- [ ] Checkout web y webhooks.
- [ ] Pedidos y derechos de acceso.
- [ ] Devoluciones/soporte.
- [ ] Panel de contenido y alumnos.
- [ ] Condiciones comerciales y privacidad revisadas.

**Salida:** flujo comercial de prueba completo.

## Hito 5 — Móvil y lanzamiento

- [ ] App Expo Android/iOS.
- [ ] Sincronización y modo offline con resolución de conflictos.
- [ ] Notificaciones configurables.
- [ ] Reglas de compras digitales verificadas para cada tienda/región.
- [ ] Pruebas en dispositivos físicos y simuladores.
- [ ] Preparación de App Store / Google Play.
- [ ] Monitorización, copias y soporte.

**Salida:** web y apps listas para revisión/publicación. La aprobación final depende de Apple y Google.

## Orden recomendado

No construir las tres interfaces completas en paralelo desde el primer día. Primero se completa un vertical funcional en web con backend y reglas compartidas; después se implementa el cliente móvil contra el mismo backend. Esto reduce duplicación y descubre antes los errores del motor.
