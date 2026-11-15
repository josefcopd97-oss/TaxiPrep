# Criterios de aceptación del MVP

## Contenido

- Cada pregunta publicada tiene municipio, versión, módulo, fuente, explicación, revisor y fecha de revisión.
- Existe exactamente una respuesta correcta por pregunta.
- Las preguntas caducadas o ligadas a una fuente sustituida no aparecen en nuevos simulacros hasta revisión.
- La cobertura de módulos se puede auditar.

## Exámenes

- El examen es una plantilla versionada, no valores hardcodeados.
- El simulacro tiene cronómetro y guarda inicio/fin.
- Se puede terminar manualmente y gestionar preguntas sin responder.
- Las preguntas y opciones se barajan sin alterar la respuesta correcta.
- El servidor calcula nota, aciertos, errores y blancos.
- El cliente no recibe la opción correcta antes de enviar respuesta/finalizar según el modo.
- El resultado conserva snapshots de pregunta, opciones y baremo utilizados.

## Progreso

- El progreso se sincroniza en dos dispositivos.
- El usuario solo ve sus propios resultados.
- La práctica no se mezcla con los simulacros oficiales/históricos.
- El indicador de preparación muestra resultados por materia y consistencia.

## Pagos

- El usuario no puede activar su propio entitlement desde el cliente.
- El checkout se valida en servidor.
- El webhook verifica la firma y es idempotente.
- Reembolsos y contracargos revocan o ajustan acceso según una regla explícita.

## Seguridad

- Todas las tablas expuestas tienen RLS y grants mínimos.
- No se envían claves secretas al cliente.
- Las claves correctas viven en esquema privado.
- Las pruebas de RLS cubren acceso permitido y denegado.

## Publicación

- La app no es un simple WebView.
- Móvil dispone de experiencia nativa, estados offline, sincronización y manejo de errores.
- Política de privacidad, soporte y demo para revisores están preparados.
- Las compras digitales cumplen las reglas vigentes de cada tienda y territorio.
