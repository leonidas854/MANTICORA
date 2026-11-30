# Manticora

Aplicación Flutter de documentos y multimedia para **Android, Windows y Linux**.
La base incluye escaneo, recorte, filtros, OCR, biblioteca, exportación PDF/DOCX
y generación de audio y video. El procesamiento es local; algunos motores,
idiomas y voces deben estar instalados para funcionar sin conexión.

El objetivo es una herramienta práctica para fotografiar documentos, convertir
PDF/fotos a Word con buena calidad y producir video sin grabar la pantalla.
También se incorporará transcripción de grabaciones. **Esa visión completa aún
no está implementada.**

## Empezar por aquí

- [Producto y alcance confirmado](docs/PRODUCTO.md): Windows, A55 y otros Android;
  documentos y grabaciones.
- [Revisión técnica](docs/REVISION.md): funciones reales, problemas y verificaciones.
- [Plan de trabajo](docs/PLAN.md): prioridades y criterios de aceptación.
- [Arquitectura propuesta](docs/ARQUITECTURA.md): evolución de la base e integración nativa.
- [Entorno y validación](docs/DESARROLLO.md): Linux, Windows, Android y CI.
- [Skills instaladas](docs/SKILLS.md): 20 skills completas dentro del proyecto, con hashes verificables.

## Estado comprobado el 30 de noviembre de 2026

| Comprobación local | Resultado |
|---|---|
| SDK | Flutter 3.47.2 / Dart 3.13.2 |
| Análisis estático | Sin incidencias |
| Suite Flutter con Tesseract y corpus local | 340 aprobadas, ninguna omitida |
| Pruebas del instalador | 3 aprobadas |
| Linux release | Compila |
| APK debug arm64 | Compila; no validado en teléfono |
| Windows | Runner existente y workflow preparado; falta ejecutar y probar |
| Android físico / extensiones de cámara | Pendiente |

`flutter doctor` avisa de algunas licencias Android pendientes. El APK debug
compiló con los componentes disponibles. El plugin FFmpeg deja un aviso de
migración futura a Built-in Kotlin. Los logs de esta revisión están en
`.setup-logs/review-*.log`, fuera del control de versiones.

## Qué hay y qué falta

| Función | Estado actual |
|---|---|
| Cámara y captura por lotes | Android y plugin Windows; sin cámara Linux integrada |
| Detección, recorte, perspectiva y filtros | Implementados; calidad por dispositivo pendiente de medir |
| OCR | ML Kit en Android; Tesseract con idiomas en escritorio |
| Biblioteca | Carpetas, favoritos, etiquetas, papelera, búsqueda textual |
| PDF buscable | Imagen y capa de texto; tamaños, calidad, cifrado y marca de agua |
| DOCX de escaneos | Foto, texto o ambos; tablas heurísticas; no reconstrucción fiel del diseño |
| PDF a Word en Herramientas PDF | Solo texto digital; falta OCR de páginas escaneadas e imágenes |
| Herramientas PDF | Unir, dividir, extraer, eliminar, ordenar, girar, comprimir y proteger |
| Audio y video | TTS y FFmpeg; PDF a MP4, Office a láminas de texto |
| Audio/video a texto | Todavía no implementado |
| Cámara mejorada por fabricante | Todavía no implementada; depende de capacidades expuestas |
| Instalador Windows completo | Todavía no implementado |

Hay problemas de conservación de originales, cámara al reanudar y comunicación
de resultados parciales registrados en la revisión. La relectura de un PDF o
DOCX exportado comprueba parte del contenido; no garantiza fidelidad visual.

## Desarrollo en Linux

```bash
flutter pub get --enforce-lockfile
flutter analyze
bash setup.sh test
python3 -m unittest discover -s test -p 'setup_workflow_test.py' -v
```

`setup.sh test` activa el Tesseract local instalado en
`~/.local/manticora-ocr`. Para ejecutar directamente:

```bash
source tool/local-env.sh
flutter run -d linux
```

El instalador heredado permite preparar el entorno y ejecutar fases:

| Comando | Función |
|---|---|
| `bash setup.sh toolchain` | Prepara Flutter/Android y modifica el entorno del shell |
| `bash setup.sh project` | Resuelve dependencias y configura build |
| `bash setup.sh doctor` | Diagnóstico Flutter |
| `bash setup.sh test` | Suite con OCR local; devuelve error si falla |
| `bash setup.sh corpus` | Descarga fotos de prueba; verificar contenido antes de usarlas |
| `bash setup.sh ocr` | Instalador local de Tesseract para Linux basado en paquetes Arch |
| `bash setup.sh run linux` | Ejecuta escritorio |
| `bash setup.sh run` | Ejecuta en Android conectado o emulador |
| `bash setup.sh build` | Compila APK release por ABI y universal en dist |
| `bash setup.sh install` | Instala el APK universal en el dispositivo conectado |

El instalador OCR de paquetes Arch no es una solución portátil para cualquier
Linux. En otras distribuciones usar su gestor de paquetes y comprobar los idiomas
`spa` y `eng`. En este equipo los motores ya estaban instalados. No es necesario
reinstalar todo para ejecutar las pruebas.

Sobre NTFS/FUSE, `build/` puede enlazar a `~/.cache/manticora/build` para evitar
problemas de Gradle. El destino del enlace y las cachés necesitan permisos de
escritura. Los comandos de limpieza del instalador borran artefactos de build.

## Compilar

```bash
flutter build linux --release
flutter build apk --debug --target-platform android-arm64
```

La versión Android release actual usa clave de depuración; falta firma propia
para distribución. No confundir el APK debug con una entrega final optimizada.

En **Windows**, con Visual Studio y la carga de trabajo C++:

```powershell
flutter pub get --enforce-lockfile
flutter analyze
flutter test --reporter expanded
flutter build windows --release
```

Distribuir el contenido completo de `build/windows/x64/runner/Release/`, no solo
el `.exe`. El OCR actual requiere Tesseract accesible y los idiomas instalados;
el objetivo del instalador final es incluir los recursos necesarios. Ver
[preparación Windows y pruebas pendientes](docs/DESARROLLO.md).

## Estructura

```text
lib/
  core/         perfiles, ajustes, proveedores y errores
  data/         modelos, SQLite, repositorio y archivos
  imaging/      detección, geometría, filtros y OCR
  import/       lector de texto PDF/Office
  export/       PDF, DOCX, herramientas PDF, voz y multimedia
  features/     pantallas y flujos
  widgets/      componentes compartidos
test/           pruebas Flutter y regresiones de preparación
tool/           entorno local de desarrollo
docs/           alcance, revisión, arquitectura y plan
```

La base usa Riverpod y SQLite con FTS5 y alternativa LIKE. Parte del procesamiento
de imagen usa isolates. Los motores nativos futuros se introducirán tras medir
calidad, memoria y rendimiento, conservando la aplicación Flutter.

## Pruebas y automatización

Las pruebas incluyen geometría, filtros, OOXML, búsqueda, errores, pantallas y
conversiones reales con Tesseract/FFmpeg/eSpeak. Algunos tests se omiten cuando
faltan motores o `test/corpus/`; siempre revisar los skips del registro.

El workflow `.github/workflows/quality.yml` prepara análisis/pruebas en Linux y
una compilación Windows opcional por ejecución manual. No se ejecutó en GitHub
durante esta revisión y su job habitual no contiene el corpus fotográfico local.
Las pruebas de cámara, voces y plugins Windows requieren sus plataformas reales.

## Licencias

Antes de distribuir, revisar la licencia aplicable de Syncfusion y las de FFmpeg,
codecs, fuentes y motores/modelos incluidos. No todo el árbol de dependencias
es MIT/BSD/Apache. Las referencias y tareas están en
[revisión técnica](docs/REVISION.md#dependencias-y-mantenimiento).
