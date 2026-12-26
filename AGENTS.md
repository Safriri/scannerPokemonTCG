# App iOS y Android: escáner y biblioteca de cartas Pokémon TCG

## Instrucciones para Codex

- Haz las tareas **en orden**. No empieces una hasta que la anterior cumpla su criterio de "Hecho".
- Un commit (o PR) por tarea, con el formato `Tarea N: descripción`.
- Al terminar cada tarea, márcala con `[x]` en la tabla de progreso.
- No inventes campos ni endpoints: compruébalos en la documentación (https://tcgdex.dev) y con una respuesta real.
- Si no puedes compilar o probar algo en tu entorno, dilo en el PR y revisa el resultado de GitHub Actions.
- Textos de la interfaz en español.

## Informe para Claude: `claude.md`

En la tarea 1, crea `claude.md` en la raíz del repositorio. Claude lo leerá para revisar tu trabajo, así que actualízalo en el mismo commit o PR de cada tarea. Debe incluir:

- **Estado:** tareas hechas, en curso y pendientes.
- **Por tarea:** qué has creado o cambiado, en qué archivos y por qué.
- **Verificación:** qué has compilado o probado, con el resultado, y qué no has podido comprobar.
- **Problemas:** errores conocidos, con el mensaje completo, y dudas abiertas.
- **Decisiones:** cualquier desviación de este documento.

No incluyas claves ni datos privados. No des por probado algo que no hayas ejecutado.

## Qué hace la app

1. Escanea una carta con la cámara.
2. La identifica (nombre y número de colección).
3. El usuario confirma la carta correcta.
4. La guarda en "Mi biblioteca".
5. Muestra y compara sus precios de Cardmarket (en EUR).
6. Estima en qué rango de nota PSA podría estar.
7. Muestra cuánto se paga por esa carta con esa nota PSA.

## Fuente de precios

Cardmarket **no admite nuevas solicitudes de acceso a su API** (https://help.cardmarket.com/en/cardmarket-api). Por eso se usa **TCGdex** (https://api.tcgdex.net/v2), que incluye precios de Cardmarket en cada carta, en `pricing.cardmarket`, sin clave.

- No hagas scraping de Cardmarket.
- Define un protocolo `PriceProvider` para poder cambiar de fuente más adelante.
- `pricing` o cualquiera de sus campos puede faltar o ser `null`.

## Stack

- Flutter (última versión estable, fijada en el repositorio) y Dart
- Un solo código para iOS y Android
- `camera` e `image_picker` para la cámara y la galería
- `google_mlkit_text_recognition` para leer la carta en el propio móvil
- `drift` (SQLite) para la biblioteca
- `http` para TCGdex
- Sin backend. Comprueba las versiones y los requisitos mínimos de cada paquete antes de fijarlos (ML Kit exige mínimos propios en iOS y Android y puede no funcionar en algunos simuladores de iOS)

## Estructura

```
lib/core/        Modelos, parser, cliente API y cálculos (Dart puro, sin Flutter)
lib/data/        Base de datos
lib/features/    Escáner, confirmación, biblioteca, detalle
test/            Tests y JSON de ejemplo
android/  ios/
AGENTS.md
claude.md
.github/workflows/ci.yml
```

## Progreso

| Hecho | Tarea | Peso | Acumulado |
|---|---|---|---|
| [x] | 1. Proyecto base y CI | 10 % | 10 % |
| [x] | 2. Modelos de datos | 5 % | 15 % |
| [x] | 3. Cliente TCGdex | 10 % | 25 % |
| [x] | 4. Parser del texto escaneado | 15 % | 40 % |
| [x] | 5. Escáner con cámara | 15 % | 55 % |
| [x] | 6. Confirmación de la carta | 5 % | 60 % |
| [x] | 7. Biblioteca | 10 % | 70 % |
| [x] | 8. Comparación de precios | 5 % | 75 % |
| [x] | 9. Estimación de nota PSA | 10 % | 85 % |
| [x] | 10. Precio según nota PSA | 10 % | 95 % |
| [x] | 11. Acabados y documentación | 5 % | 100 % |

## Tareas

### 1. Proyecto base y CI (10 %)
- Crear el proyecto Flutter para iOS y Android, `.gitignore` y `claude.md`.
- Añadir los permisos de cámara y fotos en ambas plataformas.
- GitHub Actions: `flutter analyze`, `flutter test`, APK de Android como artefacto descargable y compilación de iOS en macOS con `--no-codesign`.
- Firmar el APK siempre con la misma clave, guardada en GitHub Secrets, para poder actualizar sin desinstalar ni perder la biblioteca. Documentar cómo crearla. Nunca subirla al repositorio.

**Hecho:** el workflow pasa en verde y el APK abre una pantalla vacía.

### 2. Modelos de datos (5 %)
- `Card`: id, nombre, número (`localId`), expansión, total oficial de la expansión, rareza, imagen, variantes.
- `CardPrice`: moneda, fecha de actualización, `avg`, `low`, `trend`, `avg1`, `avg7`, `avg30` y sus versiones `-holo`.

**Hecho:** hay tests que decodifican JSON reales, incluido uno sin precios.

### 3. Cliente TCGdex (10 %)
- Buscar cartas por nombre y número, y obtener el detalle por id.
- Idiomas `es` y `en`, con `en` como alternativa si no hay resultados.
- Errores claros: sin conexión, no encontrada, respuesta inválida.
- Caché simple en memoria.

**Hecho:** tests con respuestas simuladas, sin red.

### 4. Parser del texto escaneado (15 %)
- Entrada: líneas de texto reconocidas con su posición.
- Salida: nombre probable, número de carta y total (p. ej. `136/189`).
- Contemplar ceros a la izquierda, códigos como `TG12/TG30`, promos sin total y confusiones del OCR (`O`/`0`, `I`/`1`).
- Ordenar candidatas usando número, total de la expansión y nombre.

**Hecho:** tests con al menos 15 casos.

### 5. Escáner con cámara (15 %)
- Vista con marco guía para encajar la carta.
- Reconocer texto en vivo, o con foto si el modo en vivo no está disponible.
- Gestionar permiso denegado y dispositivos sin cámara.
- Permitir elegir una foto de la galería (útil para probar en emulador).
- Búsqueda manual por nombre y número si el escaneo falla.

**Hecho:** una foto de una carta devuelve candidatas.

### 6. Confirmación de la carta (5 %)
- Mostrar las candidatas con imagen, nombre, expansión y número.
- Elegir variante: normal, holo o reverse.
- **Nunca guardar sin confirmación del usuario.**

**Hecho:** flujo completo de escanear a confirmar.

### 7. Biblioteca (10 %)
- Guardar con `drift`, con migraciones de esquema: carta, variante, cantidad, fecha y precio al guardarla.
- Cuadrícula con imagen y precio, búsqueda, ordenación y borrado.
- Si ya existe la misma carta y variante, sumar cantidad.

**Hecho:** los datos siguen ahí al cerrar y abrir la app.

### 8. Comparación de precios (5 %)
- Detalle de carta: `trend`, `low`, `avg1`, `avg7`, `avg30`.
- Comparar el precio actual con el de cuando se guardó y con la media de 30 días (diferencia en € y %).
- Botón para actualizar y fecha del dato.
- Valor total de la biblioteca.
- Usar los campos `-holo` cuando corresponda. Comprobar en datos reales cómo se valora la variante reverse.
- Si no hay precio, mostrar "Sin datos", nunca 0 €.

**Hecho:** tests de los cálculos en `lib/core`.

### 9. Estimación de nota PSA (10 %)
La app da una **estimación orientativa**, nunca una nota oficial.
- Pedir foto de frente y dorso, sin funda, sobre fondo liso y oscuro, sin reflejos.
- Corregir la perspectiva y rechazar fotos borrosas o con brillos.
- Centrado: proponer las líneas de borde, permitir ajustarlas a mano y calcular izquierda/derecha y arriba/abajo de cada cara.
- Referencia: PSA 10 admite 55/45 en el frente y 75/25 en el dorso; PSA 9, 60/40 y 90/10. Verificar la tabla completa en https://www.psacard.com/gradingstandards.
- En cartas sin borde (full art), no inventar el centrado: marcarlo como "no medible".
- Esquinas, bordes y superficie: mostrar recortes ampliados y que el usuario indique los defectos con ejemplos guiados. No detectarlos automáticamente en esta versión.
- Resultado: un rango (p. ej. "PSA 8-9"), qué lo limita y el aviso de que es una estimación.
- Guardar la estimación junto a la carta en la biblioteca.
- El cálculo va en `lib/core`, con tests en los límites de cada nota.

**Hecho:** con frente y dorso se obtiene un rango explicado.

### 10. Precio según nota PSA (10 %)
- Fuente: PokemonPriceTracker (`/api/v2/cards` con `includeEbay=true`), con ventas de eBay de cartas gradeadas. Revisar antes su documentación, límites y condiciones: https://www.pokemonpricetracker.com/psa-pokemon-card-api
- El plan gratuito es para uso personal, con 100 créditos al día (una carta con datos de eBay gasta 2). Guardar resultados 24 h y avisar si se agota el límite.
- El usuario escribe su clave de API en Ajustes; se guarda con `flutter_secure_storage`. Nunca en el código ni en el repositorio.
- Definir un protocolo `GradedPriceProvider` para poder cambiar de fuente.
- Emparejar la carta de TCGdex con la de esta API por expansión y número, no solo por nombre. Si hay dudas, preguntar al usuario.
- Mostrar PSA 8, 9 y 10 junto al precio sin gradear, destacando el rango estimado: precio mediano, número de ventas y fecha de la última.
- Son precios en USD de eBay, no de Cardmarket: indicarlo. Mostrar la conversión aproximada a EUR con el tipo del día y su fecha.
- Avisar si hay pocas ventas. Sin datos o nota inferior a 8: "Sin datos", nunca inventar ni extrapolar.

**Hecho:** tests con respuestas simuladas y un rango estimado muestra sus precios.

### 11. Acabados y documentación (5 %)
- Icono, modo oscuro, estados de carga y vacíos.
- `README.md` con los pasos para instalar el APK en Android y la app en un iPhone desde un Mac con Xcode.
- Probar el escáner en un móvil real Android y, si hay Mac, en un iPhone.

**Hecho:** CI en verde y README completo.

## Correcciones tras la revisión (pendientes)

Las tareas 1 a 11 están hechas: no las repitas. Haz estas correcciones en orden, con un commit por cada una.

| Hecho | Corrección | Peso | Acumulado |
|---|---|---|---|
| [x] | C1. Usar el total de la expansión al ordenar | 40 % | 40 % |
| [x] | C2. Búsqueda solo por número | 25 % | 65 % |
| [ ] | C3. Nombre con PS/HP en la misma línea | 25 % | 90 % |
| [ ] | C4. Actualizar las actions de CI | 10 % | 100 % |

### C1. Usar el total de la expansión al ordenar (40 %)
`ScanParser.rank` recibe los resultados resumidos de la búsqueda de TCGdex, que no traen la expansión ni su total oficial, así que el `189` de `136/189` no se usa. Obtén ese dato antes de ordenar y antes de `take(50)`, sin lanzar peticiones innecesarias.

**Hecho:** un test con respuestas resumidas simuladas deja primera la carta cuyo total coincide.

### C2. Búsqueda solo por número (25 %)
En `ScanService.identify`, si el OCR lee mal el nombre, no hay resultados aunque el número sea correcto. Añade como último intento una búsqueda solo por número.

**Hecho:** un test con un nombre erróneo devuelve candidatas.

### C3. Nombre con PS/HP en la misma línea (25 %)
En `ScanParser.parse`, una línea como `Furret HP110` se descarta como nombre por llevar dígitos. Quita los PS/HP antes de validarla.

**Hecho:** tests con `HP` y `PS`, antes y después del número.

### C4. Actualizar las actions de CI (10 %)
Actualiza `checkout`, `setup-java` y `upload-artifact` a versiones no obsoletas.

**Hecho:** CI en verde y sin avisos de obsolescencia de esas actions.

Actualiza `claude.md` con cada corrección.
