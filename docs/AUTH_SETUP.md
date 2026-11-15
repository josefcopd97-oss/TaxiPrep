# TaxiPrep — sistema inicial de cuentas

## Alcance de esta entrega

- Registro con email y contraseña.
- Confirmación de email mediante callback PKCE o `token_hash`.
- Inicio y cierre de sesión.
- Solicitud de recuperación y actualización de contraseña.
- Página privada `/alumno` protegida en servidor.
- Lectura del perfil propio desde `public.profiles` bajo RLS.

No se crean tablas nuevas ni se cambia el esquema. La migración `0001_initial_schema.sql` ya contiene `public.profiles` y un trigger `auth.users -> public.handle_new_user()` que crea el perfil al registrarse. La migración `0002_security_hardening.sql` concede al alumno lectura de su perfil y actualización limitada de `display_name`. Esta entrega no realiza escrituras directas del perfil.

## Configuración de Supabase Auth

En el Dashboard del proyecto:

1. Authentication → URL Configuration.
2. Site URL para el desarrollo local: `http://localhost:3000`.
3. Añadir a Redirect URLs: `http://localhost:3000/auth/callback`.
4. Mantener habilitada la confirmación de email para pruebas realistas.
5. Revisar Authentication → Sign In / Providers → Email.

Para producción, sustituir Site URL y añadir el callback del dominio desplegado. No añadir comodines amplios si no son necesarios.

El callback admite tanto el flujo PKCE basado en `code` como los enlaces de plantilla basados en `token_hash`.

## SMTP y entrega de emails

El proveedor de correo integrado de Supabase es solo para pruebas. Según la documentación vigente, limita los envíos a direcciones autorizadas de la organización y aplica un límite global bajo (actualmente 2 emails por hora). Para pruebas puede ser necesario usar un correo miembro del equipo de Supabase. Antes de abrir el registro a usuarios externos hay que configurar SMTP propio, verificar el dominio remitente y ajustar límites y plantillas.

## Variables de entorno

No se necesitan variables nuevas. La web sigue usando:

- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`

La clave `SUPABASE_SECRET_KEY` sigue siendo solo de servidor para las rutas que ya la necesitan. El flujo de autenticación del navegador no usa la secret key.

## Pruebas manuales

1. Abrir `/registro` y crear una cuenta de prueba con un email autorizado por el SMTP configurado.
2. Abrir el enlace de confirmación. Debe volver a `/auth/callback` y acabar en `/alumno`.
3. Cerrar sesión y volver a entrar desde `/iniciar-sesion`.
4. Abrir `/alumno` en una ventana privada sin sesión: debe redirigir a `/iniciar-sesion?next=/alumno`.
5. Probar `/recuperar-contrasena`, abrir el email, guardar una contraseña nueva y verificar el acceso.
6. Revisar Supabase Auth → Users y confirmar que existe un usuario y que `public.profiles` contiene su fila correspondiente.

## Seguridad y límites

- La página `/alumno` usa `auth.getUser()` en servidor y vuelve a consultar el perfil bajo RLS.
- El destino `next` solo acepta rutas internas relativas; no permite redirecciones externas.
- El trigger de base de datos crea el perfil; el navegador no puede insertar perfiles directamente.
- No se otorgan privilegios de compra ni de acceso a cursos.
- Los intentos de examen aún no se guardan en el expediente del alumno.
- El texto `/privacidad` es deliberadamente provisional. No abrir registro público hasta completar la documentación legal y revisar RGPD/LOPDGDD con asesoramiento competente.
- El proyecto todavía no está listo para producción ni para procesar pagos.
