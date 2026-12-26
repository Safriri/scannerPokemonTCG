# Scanner Pokémon TCG

Aplicación Flutter para identificar cartas Pokémon con la cámara y organizar una biblioteca local en Android e iOS. Consulta precios sin gradear de Cardmarket mediante TCGdex y ventas graduadas mediante PokemonPriceTracker.

## Cómo usarla

1. Pulsa **Escanear** y encuadra la carta. Puedes fotografiarla, elegir una imagen de la galería o buscarla manualmente por nombre y número.
2. Revisa las candidatas y confirma la expansión, el número y la variante. La carta se guarda únicamente al confirmar.
3. En **Mi biblioteca** puedes buscar, ordenar, abrir y eliminar entradas. Las copias de una misma carta y variante suman cantidad.
4. Abre una carta para actualizar sus precios de Cardmarket en euros y comparar el precio actual con el guardado y la media de 30 días.
5. Pulsa **Estimar estado** para fotografiar frente y dorso sin funda, sobre un fondo oscuro y uniforme. Ajusta las esquinas y las líneas de centrado, revisa los recortes y señala los defectos visibles. Guarda el rango orientativo si estás conforme.
6. Para consultar ventas graduadas, configura tu clave personal en **Ajustes** y pulsa **Consultar ventas** en el detalle. Confirma la coincidencia de expansión y número.

La estimación PSA es orientativa y utiliza criterios de centrado y defectos indicados por el usuario. La calidad de la foto se comprueba mediante heurísticas que pueden rechazar imágenes válidas. Las cartas sin bordes medibles permiten omitir el centrado. Solo PSA puede emitir una nota oficial.

## Precios y privacidad

- TCGdex proporciona los datos de las cartas y los precios de Cardmarket cuando están disponibles. Algunas variantes, especialmente reverse, carecen de precios independientes. La app muestra **Sin datos** cuando no dispone de un valor aplicable.
- PokemonPriceTracker requiere una clave personal, almacenada con `flutter_secure_storage`. El plan gratuito está destinado al uso personal y ofrece 100 créditos diarios según su documentación. Las consultas con datos de ventas graduadas cuestan hasta dos créditos por carta solicitada. La app conserva los resultados durante 24 horas y limita conservadoramente el gasto local. El servidor aplica sus propios límites.
- Las ventas graduadas se muestran en USD, con mediana, número de ventas y fecha de la última venta cuando existen. La API puede incluir ventas de eBay y Fanatics Collect. Se muestran PSA 8, 9 y 10 para la impresión principal si coincide con la variante. Menos de tres ventas se señala como muestra pequeña.
- La conversión a EUR es aproximada y usa el último tipo de referencia publicado por el BCE, con su fecha. Si el tipo no está disponible se mantiene el importe en USD.
- La biblioteca se guarda en SQLite en el dispositivo. El reconocimiento de texto se ejecuta en el dispositivo. Las consultas de catálogo y precios requieren conexión. No hay servidor propio.

Fuentes y condiciones vigentes

- [TCGdex](https://tcgdex.dev/)
- [Estándares PSA](https://www.psacard.com/gradingstandards)
- [API y planes de PokemonPriceTracker](https://www.pokemonpricetracker.com/psa-pokemon-card-api)
- [Tipos de referencia del BCE](https://www.ecb.europa.eu/stats/policy_and_exchange_rates/euro_reference_exchange_rates/html/index.es.html)

## Instalar en Android

1. Abre [GitHub Actions](https://github.com/Safriri/scannerPokemonTCG/actions/workflows/ci.yml) y selecciona una ejecución correcta de la rama `main`.
2. Descarga el artefacto **android-apk** y descomprime el ZIP.
3. Abre el APK en el teléfono y autoriza la instalación desde esa aplicación de origen si Android lo solicita.
4. Concede permiso de cámara al escanear. También puedes usar la galería o la búsqueda manual.

El APK de `main` se firma con la clave configurada en GitHub. Para actualizar una instalación conserva el identificador de aplicación y la misma firma. Desinstalar puede borrar la biblioteca local. Los artefactos de solicitudes de cambios pueden ser de depuración y tener otra firma.

## Instalar en iPhone desde un Mac

1. Instala Xcode, sus herramientas de línea de comandos y Flutter 3.50.4. Abre Xcode y acepta su configuración inicial.
2. Clona el repositorio y ejecuta `flutter pub get` desde la raíz.
3. Abre `ios/Runner.xcworkspace` en Xcode. En el target **Runner**, selecciona tu equipo en **Signing & Capabilities** y configura un identificador de paquete propio si tu equipo lo necesita. Revisa también la capacidad de acceso al llavero.
4. Conecta el iPhone, acepta la confianza y activa el modo de desarrollador si se solicita. Selecciona el dispositivo y ejecuta **Run** en Xcode, o usa `flutter run -d <id-del-dispositivo>`.
5. Concede los permisos de cámara y fotos. El proyecto requiere iOS 15 o posterior. El reconocimiento ML Kit utiliza el modelo latino incluido y puede tener limitaciones en simuladores.

La compilación de CI para iOS usa `--no-codesign`. Para instalar en un iPhone se necesita una firma válida de Apple.

## Desarrollo y pruebas

La versión de Flutter está fijada en `.flutter-version` y en CI.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Para regenerar el código de Drift después de cambiar el esquema

```sh
dart run build_runner build
```

Para ejecutar la prueba de reconocimiento en un dispositivo o emulador compatible

```sh
flutter test integration_test/scanner_test.dart -d <id-del-dispositivo>
```

La prueba de integración necesita acceso a la imagen de ejemplo por red. El script `dart run tool/generate_icons.dart` regenera los iconos de ambas plataformas.

## Firma de Android en CI

El repositorio utiliza los secretos `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD` y `ANDROID_KEY_ALIAS` de GitHub Actions. La rama principal requiere la firma de release.

Si ya distribuyes APK, conserva y reutiliza su clave de firma. Para un proyecto nuevo sin instalaciones previas, puedes crear una con

```sh
keytool -genkeypair -v -keystore upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
```

Guarda una copia segura del archivo y las contraseñas fuera del repositorio. En **Settings → Secrets and variables → Actions** configura los cuatro secretos. El primero contiene el archivo codificado en base64, el último contiene el alias. Nunca confirmes el archivo de claves ni las contraseñas en Git. Sin la clave original no podrás actualizar directamente las instalaciones existentes con esa firma.

## Estructura

- `lib/core/` contiene modelos, cliente TCGdex, parser OCR, cálculos de precios y graduación.
- `lib/data/` contiene SQLite y la configuración segura.
- `lib/features/` contiene las pantallas de escaneo, confirmación, biblioteca, detalle y graduación.
- `test/` e `integration_test/` contienen las pruebas.
- `AGENTS.md` y `claude.md` registran las tareas y su verificación.

Este proyecto es independiente de The Pokémon Company. Los nombres y marcas pertenecen a sus respectivos titulares.
