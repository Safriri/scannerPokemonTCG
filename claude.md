# Informe para Claude

## Estado
Hechas: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Pendientes: ninguna.

## Tarea 1
Se creó la base Flutter para Android e iOS, una pantalla vacía, permisos de cámara y fotos, configuración de firma y CI. Los archivos principales son lib/main.dart, android/, ios/ y .github/workflows/ci.yml. La versión de Flutter está fijada en .flutter-version y CI.

## Verificación
flutter analyze y 41 pruebas locales pasaron. La compilación Android release local terminó correctamente. La prueba de integración OCR pasó en el emulador Android con una imagen real de ejemplo. La ejecución de CI 51987912601 completó Android e iOS con éxito. La ejecución del último commit se consulta en GitHub Actions.

## Problemas
No hay un Android físico conectado ni un iPhone o Mac local para probar la cámara. La prueba del emulador verifica OCR sobre una imagen. Falta validar la consulta autenticada a PokemonPriceTracker con una clave personal y probar la firma e instalación en un iPhone. La calidad y graduación son heurísticas orientativas.

## Decisiones
Se usa Flutter 3.50.4, fijado en el repositorio y en CI. La clave de firma Android permanece fuera del repositorio y sus secretos están configurados en GitHub. Las solicitudes de cambios sin secretos pueden compilar en depuración.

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

## Tarea 7
Se añadieron la base SQLite y su código generado en lib/data/, la cuadrícula con búsqueda, ordenación y borrado en lib/features/library_page.dart y la navegación de confirmación a biblioteca. Las pruebas verifican duplicados, variantes y reapertura de un archivo SQLite. flutter analyze y 30 pruebas pasaron. Actions detectó errores de R8 por clases opcionales de ML Kit y un fallo de lint con Java 17. Se añadieron reglas específicas para los scripts no usados y CI pasó a Java 21. La compilación release se está comprobando.

## Tarea 8
Se añadieron cálculos en lib/core/pricing.dart, detalle con fecha y actualización en lib/features/card_detail_page.dart y valoración total en la biblioteca. Las comparaciones conservan el precio inicial y muestran Sin datos cuando falta información. En la respuesta real swsh3-136, TCGdex dio 0,11 EUR tanto para normal como para reverse. Se usa el precio por variante cuando está disponible y se advierte de esa limitación. Para ediciones múltiples se prefiere la impresión estándar sin sello. flutter analyze y 32 pruebas pasaron. El release Android local pasó tras corregir R8 en la tarea anterior.

## Tarea 9
Se añadieron la corrección de perspectiva, las comprobaciones heurísticas de calidad y las sugerencias de bordes en lib/core/photo_processing.dart. La pantalla guiada permite revisar ambas caras y sus defectos; lib/core/grading.dart calcula un rango orientativo con límites de centrado conservadores. La biblioteca migra a esquema 2 y guarda el resultado. Los umbrales de defectos y la comprobación de brillos son heurísticos. Se verificaron los estándares publicados por PSA, flutter analyze y 37 pruebas, incluida la migración SQLite. No se validó la captura física ni la correspondencia con una nota oficial.

## Tarea 10
Se implementaron GradedPriceProvider y PokemonPriceTracker en lib/core/graded_prices.dart. La consulta incluye eBay, compara nombre y número y presenta expansión y número para confirmar la coincidencia. La caché persiste 24 horas y se reserva un presupuesto local conservador de 100 créditos diarios; la respuesta del servidor puede imponer otros límites. Ajustes guarda la clave con flutter_secure_storage. El detalle muestra medianas, ventas, fecha y conversión aproximada con el tipo BCE publicado. Solo se muestran datos de la impresión principal si coincide con la variante. Se consultó la documentación oficial de PokemonPriceTracker y se comprobó el rechazo 401 sin clave y el XML real del BCE. flutter analyze y 40 pruebas pasaron. No se pudo verificar una respuesta autenticada sin una clave de usuario; las pruebas usan respuestas simuladas.

## Tarea 11
Se añadieron iconos originales para Android e iOS, regenerables con tool/generate_icons.dart. Se conservó el tema oscuro del sistema y los estados de carga y vacío. README.md explica el uso, la instalación de APK e iPhone, la firma y las limitaciones. Se aclaró la confirmación de expansiones con nombres distintos. flutter analyze y 41 pruebas pasaron, Android release compiló localmente y la prueba OCR pasó en el emulador. CI 51987912601 terminó con Android e iOS en verde antes de estos acabados. No había móvil Android físico ni Mac o iPhone disponibles para probar la cámara o la instalación física. El último commit se valida en GitHub Actions.

## Corrección C1
Se consultó la lista de expansiones de TCGdex una vez y se incorporó cardCount.official a los resúmenes antes de ordenar y limitar a 50. La lista se reutiliza en la caché HTTP local. Se comprobó el campo con respuestas reales y un test simulado verifica la prioridad y evita solicitudes por carta. flutter analyze y 42 pruebas pasaron. Si falla la consulta opcional de expansiones, el escaneo continúa sin esa señal.

## Corrección C2
ScanService intenta la búsqueda por número si fallan nombre y número y después el nombre solo. Se añadió test/scan_service_test.dart con un nombre OCR incorrecto y respuestas simuladas. flutter analyze y 43 pruebas pasaron.

## Corrección C3
ScanParser elimina los puntos de salud antes de validar el nombre, tanto delante como detrás de la cifra. Se añadieron seis casos para HP y PS, incluidas líneas sin nombre. flutter analyze y 49 pruebas pasaron.

## Corrección C4
Se actualizaron checkout a v7, setup-java a v6 y upload-artifact a v7 en .github/workflows/ci.yml. Se comprobó en los metadatos oficiales de esas versiones que usan Node 24. El resultado de la compilación y los avisos se comprueban en la ejecución de GitHub Actions asociada a este commit.
