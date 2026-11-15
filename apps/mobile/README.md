# Aplicación móvil

Se implementará con React Native + Expo SDK 57 y Expo Router, compartiendo backend, tipos y reglas de negocio con la web.

Generar el proyecto móvil cuando se abra el hito móvil:

```bash
npx create-expo-app@latest apps/mobile-client --template default@sdk-57
```

El comando crea temporalmente `apps/mobile-client`; después se integrará el contenido en este directorio `apps/mobile`. La app no será un WebView. Su alcance mínimo: login persistente, cursos, lecciones, práctica nativa, simulacro con temporizador, progreso offline y sincronización con resolución de conflictos.

Antes de decidir la compra dentro de la app, comprobar las políticas vigentes de App Store y Google Play para cursos digitales en España/EEE. No implementar enlaces de pago externos ni desbloqueos manuales hasta cerrar esa revisión.
