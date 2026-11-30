# Arquitectura de evolución

Propuesta del 30 de noviembre de 2026; la cola persistente y el modelo por regiones
siguen propuestos. Ya existen `PdfContentReader`, `PdfWordService` y originales
separados de la copia de trabajo (SQLite v2). Conservar las pruebas actuales durante cada
migración y evitar una reorganización masiva sin cambios funcionales.

## Límites de los componentes

```mermaid
flowchart TD
  UI[Flutter: biblioteca y editores] --> JOB[Cola local de trabajos]
  JOB --> IMPORT[Importadores: imagen, PDF, Office, grabaciones]
  IMPORT --> MODEL[Documento estructurado y archivos originales]
  JOB --> CAP[Capacidades del dispositivo]
  JOB --> ENGINE[Motores con interfaces sustituibles]
  ENGINE --> CAM[Kotlin: cámara Android]
  ENGINE --> OCR[ML Kit o Tesseract]
  ENGINE --> STT[Motor de transcripción por evaluar]
  ENGINE --> IMG[Dart; Rust o C++ tras medir]
  MODEL --> EXPORT[PDF, DOCX, imágenes, audio, MP4, subtítulos]
  EXPORT --> STORE[Guardado atómico y resultado por página]
```

Mantener `lib/features/` para pantallas, `lib/data/` para repositorios y
almacenamiento, y los servicios existentes en `lib/export/` y `lib/imaging/`.
Extraer lógica de las pantallas a servicios cuando se modifique ese flujo. Usar
inyección con Riverpod para nuevos motores; evitar nuevos singletons que impidan
probar errores, cancelación y cambios de capacidades.

## Modelo de documento compartido

Un documento debe conservar origen y transformaciones. Por página: archivo
original, imagen de trabajo, tamaño físico y en píxeles, rotación/homografía y
una colección ordenada de regiones. Cada región tendrá tipo (párrafo, tabla,
imagen), geometría, texto, procedencia y confianza cuando el motor la ofrezca.

Los exportadores deben consumir ese modelo. Los actuales `OcrLine` y
`ParagraphBlock`/`TableBlock` son puntos de partida; no tienen aún toda la
estructura necesaria para reconstruir columnas e imágenes intercaladas.

PDF digital: extraer texto y coordenadas antes de rasterizar. PDF escaneado:
OCR por página. PDF mixto: decidir por página/región, no con un umbral global
del documento. No hacer pasar una página vacía por una conversión satisfactoria.

## Originales y trabajos

Guardar bytes de origen antes de normalizar. El recorte/filtro produce derivados
con versión de parámetros. Para documentos grandes, trabajar desde archivos y
por páginas, con un presupuesto de RAM; evitar listas de todas las imágenes
descomprimidas. Definir trabajos persistentes con estados pendiente, activo,
completado, parcial, fallido y cancelado, más progreso y resultados por página.

Cancelar implica detener procesos nativos y limpiar temporales. Un timeout de
`Future` por sí solo no termina un proceso del sistema. Reanudar exige comprobar
el origen y los derivados ya escritos. Toda exportación debe finalizar en un
temporal y renombrarse solamente cuando sea válida.

## Integración nativa

Separar tres necesidades: APIs del sistema (canales Kotlin/Windows), algoritmos
propios (Rust si mejora el perfil) y motores existentes (FFI C/C++). Una interfaz
nativa deberá definir propiedad y liberación de buffers, errores sin `panic`
a través del ABI, cancelación, progreso y versiones compatibles.

Para una primera prueba nativa, elegir una única operación de imagen y comparar
salida, tiempo, RAM y tamaño de distribución contra Dart en Windows x64 y Android
arm64. Solo sustituir el camino actual si la mejora compensa el mantenimiento.
La skill de FFI instalada no convierte automáticamente código Rust ni compila
Windows desde Linux.

## Capacidades y distribución

Consultar disponibilidad en ejecución: cámara/lentes/extensiones, motor OCR e
idiomas, codecs, voz local, motor de transcripción y modelos. Una capacidad
ausente debe producir una explicación y una alternativa concreta.

Windows debe acabar instalando motores y recursos necesarios junto a la app,
resueltos por rutas propias, sin exigir al usuario editar `PATH`. Android debe
validar cada ABI distribuida y las bibliotecas nativas en los sistemas objetivo.
Los límites de memoria importan más que la marca del teléfono.

El bloqueo biométrico actual protege la entrada a la interfaz; no equivale a
cifrado de documentos en disco. No describirlo como una bóveda cifrada.

## Criterios de elección

Comparar motores sobre el mismo corpus: CER/WER para OCR y transcripción,
estructura y orden para DOCX, legibilidad y sincronización para video. Medir
latencia, consumo máximo de memoria y tamaño con compilaciones release.
Conservar el backend actual como referencia mientras se valida otro.
