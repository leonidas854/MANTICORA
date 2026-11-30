# Plan de trabajo y criterios de aceptación

Orden propuesto para Windows y Android; A55 como primer móvil de prueba. La
transcripción de grabaciones forma parte del alcance confirmado. Cada bloque
es una entrega comprobable; no se asignan plazos sin medir el trabajo.

## 0. Base reproducible — preparación de esta revisión

- [x] Revisar flujos, pruebas, toolchain y dependencias.
- [x] Instalar skills y registrar repositorios, revisiones y hashes.
- [x] Corregir activación de Tesseract y propagación de errores del instalador.
- [x] Ejecutar las 326 pruebas con OCR, las 3 regresiones de preparación y build Linux.
- [x] Preparar workflow de análisis/pruebas y build Windows manual.
- [ ] Ejecutar el workflow en GitHub y verificar Windows real.
- [ ] Completar validación Android física y de distribución.

## 1. No perder contenido — prioridad inmediata

- [x] Guardar originales intactos y copia de trabajo separada, con SHA-256 y geometría (esquema v2; archivos anteriores sin procedencia inventada).
- [x] Corregir pausa/reanudación y descartar aperturas obsoletas con pruebas de controlador.
- [ ] Validar permisos y ciclo de vida en Android físico.
- [x] Rechazar copia/reordenación/rasterización/compresión incompletas en lugar de devolver éxito parcial.
- [ ] Extender el control de resultados a todos los flujos de guardado y lotes de imágenes.
- [x] Recuperar bases solo ante códigos de corrupción, conservando respaldos únicos; rechazar downgrade.
- [x] Unificar lectura PDF por página para Word, OCR, audio y video; motores inyectables.

Aceptación: pruebas que reproduzcan cada fallo; foto original recuperable byte a
byte; PDF mixto sin páginas omitidas; exportación fallida no sustituye una buena;
pausa/reanudación sin pantalla de cámara bloqueada en el A55.

## 2. Foto/PDF a Word de calidad

- [ ] Modelo compartido de regiones, orden de lectura, imágenes y tablas.
- [ ] Editor para comparar fuente y OCR y corregir antes de exportar.
- [ ] OCR solo donde no haya texto digital utilizable; mantener coordenadas.
- [ ] Modos Word editable y visual con nombres claros y vista previa.
- [ ] Importar HEIC/HEIF según decodificadores disponibles y probar orientación EXIF.
- [ ] Incorporar corpus en español: documentos limpios, columnas, tablas, imágenes,
  reflejos, sombras, perspectiva y fotos de Samsung/Xiaomi.

Aceptación: abrir resultados en Word Windows y LibreOffice; cotejar todas las
páginas, tablas, figuras, tildes y orden. Medir CER/WER y omisiones contra texto
revisado; registrar fallos sin convertir el umbral en una garantía universal.

## 3. Experiencia de escáner y de PC

- [ ] Enfoque al tocar, zoom, exposición y selección de lente donde se soporten.
- [ ] Detectar desenfoque, reflejos y bordes cortados antes de guardar.
- [ ] Comprobar CameraX Extensions por cámara; captura básica como alternativa.
- [ ] Importar fácilmente lo tomado con la cámara original del fabricante.
- [ ] Ratón/teclado, arrastrar archivos, selección por rangos y panel doble en PC.
- [ ] Pruebas de accesibilidad, escalado y ventanas estrechas con las pantallas reales.

Aceptación: A55 más otro fabricante y un Android de menos memoria; ninguna
función opcional impide el flujo básico. Conservar resultados y mediciones por
modelo/sistema, sin deducir soporte de toda una marca a partir de un teléfono.

## 4. Audio y video sin grabar la pantalla

- [ ] Cola persistente con progreso, cancelación, limpieza y reanudación.
- [ ] PDF a MP4 con orden, rangos, orientación, duración y vista previa.
- [ ] Narración local verificable; editor del guion y subtítulos sincronizados.
- [ ] Evitar texto truncado en las composiciones de Office; separar render fiel
  de composición editorial cuando se ofrezcan ambos.

Aceptación: `ffprobe` confirma duración, resolución y pistas; lectura visual de
texto pequeño; PDF escaneado y mixto narrados; cancelar no deja procesos activos
ni reemplaza archivos anteriores. Probar archivos largos con memoria acotada.

## 5. Transcripción de grabaciones

- [ ] Comparar whisper.cpp con alternativas locales sobre español real.
- [ ] Gestión de modelos con tamaño, licencia, hash y disponibilidad sin red.
- [ ] Importar audio/video, segmentar y transcribir con marcas de tiempo.
- [ ] Editor y exportación TXT, DOCX, SRT/VTT; no inventar texto en silencios.
- [ ] Evaluar tamaño/velocidad/calidad por dispositivo; GPU de Windows opcional.

Aceptación: clips con silencio, ruido, voces distintas y grabación larga;
medición de WER, memoria y tiempo en Windows y A55; resultados cotejables.
Diarización de hablantes requiere evaluación aparte.

## 6. Distribución como una aplicación

- [ ] Instalador Windows con DLL, OCR, idiomas y recursos, sin PATH manual.
- [ ] Firma Android propia para distribución y verificación de ABIs objetivo.
- [ ] Inventario de licencias de motores, codecs, fuentes y modelos.
- [ ] Copia/restauración de biblioteca y migraciones comprobadas.
- [ ] Pruebas en máquina limpia, sin red y con poco espacio.

Aceptación: instalar, escanear/importar, convertir, cerrar/reabrir, actualizar y
desinstalar sin perder documentos. Un `.exe` suelto y un APK compilado no bastan
para declarar terminada la distribución.

## Validación de la continuación

- 340 pruebas Flutter aprobadas, con Tesseract local (0 omitidas).
- 3 regresiones de preparación aprobadas; análisis sin incidencias.
- 20 skills completas en `.agents/skills`, 228 archivos verificados por SHA-256.
- Windows: ver `VALIDACION-WINDOWS.md`; la VM autorizada se encontró sin sistema
  instalado. Su preparación no equivale a que la app esté probada en Windows.

La salida Word combinada conserva cada página como imagen y añade texto editable;
no reconstruye la maquetación original. El OCR se aplica a páginas sin texto
digital; detectar regiones escaneadas dentro de una página con texto sigue pendiente.
