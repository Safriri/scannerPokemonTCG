# Scanner Pokémon TCG

Aplicación móvil en Flutter para identificar cartas Pokémon mediante la cámara, confirmar la carta y organizar una biblioteca local. El objetivo incluye comparar precios de Cardmarket en euros y ofrecer una estimación orientativa de estado PSA con precios de ventas de cartas gradeadas.

El proyecto está en desarrollo. Consulta [claude.md](claude.md) y [AGENTS.md](AGENTS.md) para conocer el progreso y las tareas.

## Desarrollo

Se requiere Flutter 3.50.4. Ejecuta `flutter pub get`, `flutter analyze` y `flutter test`. Para iniciar la app usa `flutter run` con un dispositivo compatible.

## Firma de Android

Para generar el APK de release en CI, crea una clave con `keytool -genkeypair -v -keystore upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000`. Conserva una copia segura fuera del repositorio. En Settings → Secrets and variables → Actions añade `ANDROID_KEYSTORE_BASE64` (archivo codificado en base64), `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD` y `ANDROID_KEY_ALIAS`. Usa siempre la misma clave para poder actualizar la aplicación sin perder sus datos. Sin estos secretos los pushes fallan en CI. Las solicitudes de cambios pueden compilar en depuración.

