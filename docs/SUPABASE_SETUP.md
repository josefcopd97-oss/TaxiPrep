# Conectar TaxiPrep con Supabase

## 1. Variables locales

Next.js se ejecuta desde `apps/web`, por eso el archivo local debe estar en `apps/web/.env.local` (no en la raíz del monorepo).

Copia `apps/web/.env.local.example` como `apps/web/.env.local` y rellena:

```dotenv
NEXT_PUBLIC_SUPABASE_URL=https://tu-proyecto.supabase.co
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

La publishable key está diseñada para estar en cliente web y móvil. No proporciona por sí sola acceso a los datos: las políticas RLS y los permisos SQL son la barrera de acceso. Nunca pongas una `sb_secret_...`, `service_role` ni credenciales de base de datos en variables `NEXT_PUBLIC_*`.

## 2. Aplicar el esquema inicial

En Supabase Dashboard → SQL Editor → New query:

1. Abre `supabase/migrations/0001_initial_schema.sql` en VS Code.
2. Copia el archivo completo en la consulta SQL.
3. Revisa que el proyecto sea el entorno de desarrollo correcto y que esté vacío.
4. Ejecuta el SQL una sola vez.
5. Comprueba en Table Editor que aparecen las tablas creadas.

La migración inicial crea el esquema de TaxiPrep, RLS y la separación de respuestas correctas en el esquema privado. No contiene preguntas oficiales ni datos de alumnos.

No ejecutes de nuevo esta migración sobre un proyecto que ya tenga el esquema aplicado. Si la ejecución falla, conserva el mensaje completo y no intentes arreglarlo aplicando fragmentos aleatorios.

## 3. Instalar dependencias y reiniciar

Desde la raíz del repositorio:

```powershell
pnpm --filter @taxiprep/web add @supabase/ssr@0.12.7 @supabase/supabase-js@2.119.0
```

Si se ha usado el ZIP de integración que ya incorpora estas dependencias, no hace falta repetir la instalación con `pnpm add`; ejecuta simplemente:

```powershell
pnpm install
```

Detén Next.js con `Ctrl+C` y arráncalo de nuevo:

```powershell
pnpm --filter @taxiprep/web dev
```

Next.js solo carga las variables nuevas al reiniciar el proceso.

## 4. Comprobar conexión

Abre:

`http://localhost:3000/api/health/supabase`

Respuesta esperada tras aplicar la migración:

```json
{
  "status": "connected",
  "service": "supabase",
  "checkedTable": "public.municipalities",
  "visibleRows": 0
}
```

`visibleRows: 0` es correcto si todavía no se han insertado municipios activos. Si aparece `PGRST205`, normalmente la migración no se ha aplicado o la tabla no está en el esquema Data API esperado.

## 5. Seguridad

- `.env.local` no debe subirse a Git. Está cubierto por el patrón `.env.*` del `.gitignore` raíz.
- La publishable key puede ser visible en el navegador. Eso es normal.
- No compartas claves `sb_secret_...`, `service_role`, contraseña de PostgreSQL ni connection strings.
- No desactives RLS para resolver errores.
- No añadas políticas de escritura para alumnos en pedidos, derechos de acceso, claves de respuesta ni intentos de examen.
- Antes de producción hay que revisar grants SQL, RLS y operaciones privilegiadas con pruebas allow/deny.

## 6. Lo que aún no se ha activado

Esta integración prepara clientes SSR, persistencia de cookies para futuras rutas autenticadas y una comprobación de solo lectura. Todavía no crea pantallas de registro/login ni persiste resultados de simulacros. Eso será el siguiente hito después de verificar la conexión.
