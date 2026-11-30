# Revisión técnica de Manticora

Fecha: 30 de noviembre de 2026. Base revisada: `5e40214` (`feature:cambiar back`).
Revisión de arquitectura, flujos, dependencias, código de los subsistemas y
pruebas existentes. No es una certificación de todos los dispositivos ni una
prueba manual completa de cada pantalla.

## Dictamen

Hay una base aprovechable; conviene evolucionarla. La diferencia entre esta
base y el producto solicitado está principalmente en fidelidad documental,
conservación de originales, procesamiento de lotes, cámara y distribución.
Cambiar de lenguaje por sí solo no mejora el OCR ni la reconstrucción de Word.

## Funciones observadas

| Subsistema | Implementación encontrada | Límite relevante |
|---|---|---|
| Captura | `features/scan`, detector en isolate, recorte y filtros | Sin extensiones OEM ni control de calidad de captura completo |
| Importación | Galería; lectura textual de PDF, DOCX y PPTX | Office no se renderiza con su diseño original |
| OCR | ML Kit en móvil, Tesseract en escritorio | Texto y cajas de líneas; falta reconstrucción documental completa |
| Biblioteca | SQLite, FTS5 con alternativa LIKE, carpetas y papelera | Busca títulos/texto/etiquetas, no contenido visual semántico de fotos |
| Word | OOXML con imágenes, párrafos y tablas heurísticas | No conserva de forma general la maquetación de entrada |
| PDF | PDF buscable y operaciones con Syncfusion/printing | Varias operaciones toleran omisiones sin informarlas en el resultado |
| Multimedia | TTS y FFmpeg, M4A y MP4 | No existe Speech-to-Text; video de Office es una lámina de texto |
| PC | Runner Windows y Linux; layouts adaptables | Windows no se probó en este equipo; motores externos y empaquetado pendientes |

## Hallazgos prioritarios

**P1 — PDF a Word puede producir un documento vacío o incompleto.**
`lib/features/pdftools/pdf_tools_screen.dart::_pdfToWord` llama a
`PdfTools.extractText` y a `DocxBuilder` en `textOnly`. No invoca OCR ni incorpora
imágenes. Un PDF que solo contiene escaneos no tiene texto que extraer. El Word
con foto y OCR de la biblioteca es otro flujo y tampoco reconstruye el diseño.
Corrección propuesta: servicio único de conversión con análisis por página,
OCR, regiones y modos de salida explícitos.

**P1 — Los «originales» ya pueden estar reducidos y recomprimidos.**
`features/home/scan_flow.dart::_addFromFile` y el flujo de cámara pasan los bytes
por `ImagePipeline.normalizeWithSize` antes de `ScanSession.add`. Esta función
limita el lado y vuelve a codificar JPEG. Guardar ese resultado con nombre de
original no conserva los bytes originales. Además, `ResolutionPreset.veryHigh`
no equivale a solicitar toda la resolución del sensor. Separar archivo original
y derivado de trabajo antes de invertir en mejores filtros.

**P1 — La cámara puede no reabrirse al volver del segundo plano.**
Por inspección de `ScanScreen.didChangeAppLifecycleState`: la pausa llama a
`_teardownCamera`, que asigna `_controller = null`. Al reanudar, el guard inicial
retorna si el controlador es nulo, antes de llegar a `_setupCamera`. Hay que
reproducir y fijar el ciclo de vida, incluyendo apertura en curso y permisos,
en un dispositivo. No se validó físicamente en el A55 en esta sesión.

**P1 — Algunas exportaciones pueden perder páginas sin avisarlo al usuario.**
`PdfTools._copyPages`, `reorderPages`, `rasterize` y `compress` registran ciertos
errores y siguen devolviendo bytes/resultados parciales. Falta un resultado con
cantidad esperada, cantidad exportada y errores por página. El consumidor puede
interpretar ese archivo como completo. Priorizar no perder contenido en silencio.

**P1 — La recuperación de la base se activa para cualquier fallo de apertura.**
`AppDatabase._open` llama a `_recover` ante cualquier excepción, no solo corrupción;
`_recover` reemplaza el respaldo `.corrupta` previo y retira WAL/SHM. Distinguir
errores de espacio, permisos y migración antes de tocar datos; conservar respaldos
versionados y probar recuperación sin perder documentos. No se provocó un fallo
sobre una biblioteca real del usuario.

**P1 — PDF escaneado a audio no obtiene OCR en el camino actual.**
`MediaSourceLoader._fromPdf` solo rasteriza cuando `needImages` es verdadero.
El OCR posterior depende de que existan esas imágenes, por lo que el flujo de
solo audio no reconoce un PDF sin texto. En PDF mixtos, el umbral global de 16
caracteres puede impedir reconocer páginas escaneadas si otras ya tienen texto.
La decisión debe ser por página, independientemente de la salida final.

**P2 — La gestión de trabajos grandes necesita evolucionar.**
`PdfTools.rasterize` reúne todas las páginas JPEG en memoria; los servicios de
multimedia preparan lotes completos. No existe una cola persistente común con
cancelación y reanudación. Algunas operaciones síncronas de PDF/OOXML siguen en
el isolate de la interfaz: el README anterior exageraba al decir que todo el
trabajo pesado se hace fuera de ella. Perfilar con archivos grandes y trabajar
por páginas antes de aumentar límites.

**P2 — Calidad documental y de video todavía básica.**
`DocxBuilder.build` coloca imagen completa seguida de texto/tablas. No modela
figuras intercaladas ni columnas. `SlideImage.render` trunca el texto que no cabe
en la lámina, mientras la narración puede leerlo completo. Para video de PDF,
conservar páginas renderizadas y permitir zoom/recorrido y vistas previas; para
Office, explicitar que es una composición de texto hasta incorporar un renderer.

**P2 — La promesa de funcionar sin conexión debe probarse por motor.**
El código procesa localmente, pero depende de motores, idiomas y voces instalados.
El adaptador TTS Android elige idioma; no comprueba que la voz elegida sea local.
La instalación inicial de dependencias/modelos puede necesitar red. Validar los
flujos sin red y mostrar qué recurso falta.

**P2 — Compatibilidad y distribución no están cerradas.**
El proyecto declara Android mínimo API 24; eso no garantiza todas las funciones
en cualquier dispositivo. `DeviceProfile` consulta `/proc/meminfo`: en Windows
estima el perfil por núcleos. Falta instalador Windows con OCR/idiomas y prueba
en máquina limpia. Android release usa firma de depuración. El bloqueo biométrico
no cifra los archivos locales.

## Dependencias y mantenimiento

- Flutter 3.47.2 / Dart 3.13.2: conservar esta base para reproducir; actualizar
  en un cambio separado con pruebas y builds, no durante la revisión.
- `ffmpeg_kit_flutter_new_min` 3.6.2: el proyecto usa un fork. El FFmpegKit original
  está retirado y su autor enlaza una continuación; evaluar mantenimiento,
  binarios y codecs antes de cambiarlo.
  [Proyecto original](https://github.com/arthenica/ffmpeg-kit),
  [paquete usado](https://pub.dev/packages/ffmpeg_kit_flutter_new_min).
- No es correcto afirmar que todo el árbol restante es MIT/BSD/Apache:
  FFmpeg tiene obligaciones LGPL/GPL según su configuración. Revisar las
  bibliotecas efectivamente distribuidas y conservar avisos de licencia.
  [Licencias FFmpeg](https://ffmpeg.org/legal.html).
- Syncfusion requiere licencia aplicable. No inferir elegibilidad solo por el
  número de desarrolladores; comprobar las condiciones vigentes para el titular.
  [Condiciones publicadas](https://www.syncfusion.com/products/communitylicense).

## Verificación realizada

| Comprobación | Resultado local |
|---|---|
| `flutter --version` | Flutter 3.47.2, Dart 3.13.2 |
| `flutter pub get --enforce-lockfile` | Dependencias restauradas sin modificar el lockfile |
| `flutter analyze` | Sin incidencias |
| Primera suite, sin OCR en PATH | 321 aprobadas, 5 omitidas |
| `bash setup.sh test`, con entorno corregido | **326 aprobadas, 0 omitidas** |
| Regresiones del instalador | **3 aprobadas**; dos fallaban antes del arreglo |
| `bash -n setup.sh tool/local-env.sh` | Correcto |
| `flutter build linux --release` | Compilación correcta |
| `flutter build apk --debug --target-platform android-arm64` | APK de desarrollo compilado; no probado en teléfono |
| `flutter doctor -v` | Toolchain Linux correcto; avisa de licencias Android pendientes |
| Windows / Samsung A55 / Xiaomi físicos | No disponibles para validar en esta sesión |
| Workflow de GitHub Actions | Preparado localmente; no ejecutado en GitHub |

Los logs están en `.setup-logs/review-*.log` (ignorados por Git). Las pruebas
incluyeron el corpus local existente y motores reales de Tesseract, FFmpeg y
eSpeak. Eso valida esos casos; no acredita fidelidad de cualquier documento.
La suite aún emite avisos de Helvetica sin soporte Unicode en algunos fixtures;
deben distinguirse de las pruebas específicas de conservación de texto español.

## Correcciones hechas durante la preparación

1. `setup.sh` activa Tesseract instalado en `~/.local/manticora-ocr` a través de
   `tool/local-env.sh`. Se puede usar `MANTICORA_OCR_ROOT` para otra ubicación.
2. El script devuelve el código de error de la fase en lugar de imprimir «Listo»
   y devolver éxito después de una prueba fallida.
3. Se añadieron pruebas que ejecutan el script real y sustituyen solo el comando
   externo Flutter; verifican códigos de salida y acceso al motor OCR.
4. Se preparó CI para análisis/pruebas y una compilación manual de Windows. El
   artefacto de Windows es un bundle de desarrollo, todavía no un instalador.

El resto de hallazgos permanece en el [plan de trabajo](PLAN.md). No se presenta
esta preparación como la implementación de todas las funciones solicitadas.

## Correcciones posteriores a la revisión inicial

Los hallazgos anteriores describen la base auditada, no todos el estado actual.
En esta continuación se corrigieron:

- Ciclo de vida: reapertura al volver, operaciones serializadas y descarte de
  inicializaciones que terminaron después de pausar. Pruebas con controlador
  real y plataforma simulada; falta cámara física.
- SQLite: códigos CORRUPT/NOTADB como único disparador de recuperación, copias
  versionadas, protección de versiones futuras y migración v1 → v2 probada.
- Originales: sesión, repositorio y editor separan archivo recibido y JPEG de
  trabajo; SHA-256 y dimensiones de trabajo persistidas. Se verificó conservación
  byte a byte después de guardar, cerrar, reabrir y reeditar. No se pueden
  recuperar bytes ya descartados por versiones anteriores.
- PDF: errores de copia y rasterización abortan la exportación; se verifica
  cantidad esperada de páginas y se rechazan índices inexistentes.
- `PdfContentReader` y `PdfWordService`: OCR por página sin texto digital, con
  motores inyectables y limpieza de temporales. El modo audio ya reconoce
  escaneos; Word ofrece imagen+texto, texto y modo visual.

Validación: 340 pruebas Flutter, 3 de preparación, `flutter analyze` limpio.
Los nuevos casos de renderizado/OCR usan adaptadores inyectados para reproducir
fallos determinísticamente; la suite completa también incluye el corpus y OCR real.
Se mantiene pendiente OCR por regiones mixtas, reconstrucción de diseño Word,
STT, cola persistente, empaquetado final y pruebas físicas.
