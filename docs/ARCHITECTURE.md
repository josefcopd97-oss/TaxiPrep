# Arquitectura técnica

## 1. Principios

1. Una sola fuente de verdad para usuarios, cursos, contenido, progreso y derechos de acceso.
2. Web y móvil consumen los mismos servicios y reglas de negocio.
3. Cada municipio tiene su propio curso, temario, fuentes y parámetros de examen versionados.
4. Las respuestas correctas y la corrección se mantienen en servidor.
5. Los cambios de normativa no sobrescriben versiones históricas.
6. Todo contenido publicado debe tener trazabilidad editorial.

## 2. Stack

| Capa | Decisión | Motivo |
|---|---|---|
| Web | Next.js 16 + TypeScript | SEO público y aula web en el mismo producto |
| Móvil | React Native + Expo SDK 57 | Una base móvil para Android e iOS |
| Datos | PostgreSQL/Supabase | Relaciones, transacciones, consultas y RLS |
| Auth | Supabase Auth | Sesiones y cuentas compartidas |
| Archivos | Supabase Storage | Material propio y recursos |
| Validación | Zod | Validación de contratos y formularios |
| Pagos web | Stripe | Checkout y webhooks, con verificación en servidor |
| Observabilidad | Sentry + analítica de producto | Errores y embudos |
| Mapas | Leaflet/OpenStreetMap en web; integración nativa compatible en móvil | Mapa y ejercicios de ubicación |

Las versiones exactas de paquetes se fijarán en el primer commit de implementación y se mantendrán actualizadas mediante revisión de seguridad. A fecha de este documento, Next.js 16.4.x y Expo SDK 57 son líneas actuales consultadas en sus fuentes oficiales.

## 3. Forma de despliegue

- `web`: sitio público, área alumno y administración.
- `mobile`: app nativa Android/iOS.
- Supabase: Postgres, Auth, Storage y Edge Functions.
- Edge Functions: checkout, webhooks, creación/finalización de intentos, corrección, exportaciones y acciones administrativas.

No necesitamos una API Node separada al inicio. Las Edge Functions cubren operaciones privilegiadas; si el sistema crece, se podrá separar un servicio API sin cambiar los contratos públicos.

## 4. Separación de información sensible

- El navegador y móvil solo reciben opciones de respuesta, nunca la clave correcta antes de responder.
- `service_role` solo existe en entorno servidor/Edge Functions.
- Las compras se verifican mediante webhook firmado y evento idempotente.
- Los alumnos solo consultan sus perfiles, intentos, progreso, pedidos y derechos.
- Las tablas expuestas tienen RLS y privilegios explícitos.
- La administración de contenido utiliza endpoints protegidos; no se concede escritura directa de contenido a alumnos.

La documentación actual de Supabase insiste en aplicar tanto RLS como privilegios SQL, porque una policy por sí sola no retira grants existentes.

## 5. Modelo de contenido

`municipality → course_version → modules → lessons/questions → options`.

Cada versión de curso enlaza con `content_sources`. Preguntas tienen un estado editorial (`draft`, `review`, `approved`, `published`, `retired`), dificultad, explicación, fuente, fechas y autor/revisor.

Las claves de corrección viven en el esquema privado `private`, fuera del Data API accesible al cliente. Una función de servidor devuelve la explicación y corrección después de registrar la respuesta.

## 6. Intentos y exámenes

Una plantilla de examen contiene:
- Tipo: práctica, simulacro, diagnóstico o referencia histórica.
- Duración.
- Número de preguntas.
- Reglas de selección por módulo.
- Configuración de puntuación.
- Versión del curso.

Los valores de duración, número de preguntas, penalización y nota mínima son datos configurables, no constantes del código. El formato histórico de Málaga de 2025 puede guardarse como perfil histórico. La convocatoria municipal 2026 consultada confirma una hora y cuatro bloques, pero no especifica en su PDF el número de preguntas ni el baremo.

## 7. Pagos y tiendas móviles

El checkout web usará Stripe. Antes de habilitar compra dentro de las apps, se revisarán las políticas vigentes de Apple y Google para contenido digital, compras multiplataforma, IAP/Play Billing y condiciones regionales. No se diseñará el producto alrededor de una exención no confirmada.

## 8. Pruebas

- Unitarias: puntuación, selección, progreso y reglas del itinerario.
- Integración: Supabase, webhooks, permisos y persistencia.
- E2E web: registro, compra sandbox, curso, test, resultado y recuperación.
- Móvil: autenticación, offline, reintento de sincronización y navegación.
- Seguridad: matrices allow/deny de RLS, exposición de claves y respuestas correctas.
- Contenido: fuentes presentes, exactamente una respuesta correcta y fechas de vigencia.

## 9. Diagrama de alto nivel

```mermaid
flowchart TD
  W[Web Next.js] --> E[Supabase Auth / Data API]
  M[Apps Expo Android e iOS] --> E
  W --> F[Edge Functions]
  M --> F
  F --> DB[(PostgreSQL)]
  E --> DB
  F --> S[Storage]
  F --> P[Stripe Webhooks / Checkout]
  F --> O[Observabilidad]
  DB --> C[Contenido versionado por municipio]
```
