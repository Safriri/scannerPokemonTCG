# Informe para Claude

## Estado
Hechas: 1, 2, 3, 4, 5, 6. Pendientes: 7, 8, 9, 10, 11.

## Tarea 1
Se creó la base Flutter para Android e iOS, una pantalla vacía, permisos de cámara y fotos, configuración de firma y CI. Los archivos principales son lib/main.dart, android/, ios/ y .github/workflows/ci.yml. La versión de Flutter está fijada en .flutter-version y CI.

## Verificación
flutter analyze y flutter test pasaron en Windows. La ejecución inicial de GitHub Actions 51981225645 completó con éxito los trabajos Android e iOS sin firma de iOS y produjo un APK. La prueba de widgets comprueba la pantalla vacía. La compilación inicial pudo usar depuración antes de configurar los secretos. Se configuraron los secretos de firma de Android y la siguiente ejecución verificará el release firmado.

## Problemas
No hay dispositivo físico conectado ni macOS local. La compilación de iOS se verificó en Actions. La apertura del APK en un dispositivo queda pendiente de prueba física.

## Decisiones
Se usa Flutter 3.50.4, la versión estable publicada al iniciar el proyecto. La clave de Android se conserva fuera del repositorio y sus secretos se configuraron en GitHub. Las solicitudes de cambios desde forks pueden compilar en depuración sin publicar APK.


## Tarea 2
Se añadieron Card, CardPrice y PriceMetrics en lib/core/card.dart. Conservan identificadores, variantes y precios de Cardmarket, incluidos valores nulos. test/fixtures contiene respuestas reales de TCGdex con y sin precios. Se ejecutaron flutter analyze y flutter test en Windows con 3 pruebas correctas.

## Tarea 3
Se añadieron el cliente HTTP y PriceProvider en lib/core, con búsqueda por nombre y número, alternativa en inglés, caché y errores tipados. Se comprobó el filtro localId contra la API real. flutter analyze y flutter test pasaron con 6 pruebas, incluidas respuestas simuladas.

## Tarea 4
Se creó lib/core/scan_parser.dart con lectura por posición, números de colección, códigos de promoción y ordenación de candidatas. test/scan_parser_test.dart pasó 20 casos, incluidos ceros y confusiones OCR. flutter analyze pasó sin incidencias.

## Tarea 5
Se añadieron ScannerPage y ScanService en lib/features/scanner_page.dart, permisos y dependencias de cámara, galería y ML Kit. La búsqueda manual funciona como alternativa. Se incorporó el recurso latino de ML Kit para iOS desde la versión 9.0.3 indicada por el paquete. flutter analyze, 26 pruebas y flutter build apk --debug pasaron. La prueba integration_test/scanner_test.dart pasó en el emulador Android con una imagen real de TCGdex y devolvió la carta correcta. No se probó una foto tomada con un móvil físico.

## Tarea 6
Se añadió lib/features/confirmation_page.dart con imagen, nombre, expansión, número y selector de variante. La selección exige pulsar Confirmar carta. El detalle usa inglés si falta en español. flutter analyze y las pruebas de confirmación y cliente pasaron.
