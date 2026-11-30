# Manticora: alcance y decisiones

Fecha: 30 de noviembre de 2026. Este documento recoge la petición del usuario y
las decisiones propuestas para continuar el proyecto. No acredita funciones
que todavía no están implementadas.

## El producto

Una aplicación personal de documentos y multimedia que permita fotografiar o
importar material, corregirlo, reconocer su contenido y convertirlo a formatos
útiles sin depender de una cuenta ni enviar los documentos a un servidor.

Referencias de uso confirmadas: **Windows y Samsung Galaxy A55**. La aplicación
debe funcionar también en otros Android, incluidos Xiaomi. Linux se mantiene
como plataforma de desarrollo y de uso. No se promete compatibilidad con todos
los modelos sin comprobar versión de Android, arquitectura y capacidades.

## Flujos prioritarios

1. Foto o lote de fotos → recorte y corrección → OCR revisable → Word con texto
   editable e imágenes relevantes, o PDF buscable.
2. PDF digital, escaneado o mixto → Word: aprovechar el texto original y aplicar
   OCR solo donde haga falta. Conservar orden, figuras y tablas cuando sea viable.
3. PDF → video MP4 directamente, con duración por página, vista previa y narración
   opcional; reemplazar la grabación manual con OBS.
4. Audio o video grabado → transcripción editable, con marcas de tiempo → TXT,
   DOCX y subtítulos SRT/VTT. El usuario confirmó que necesita este flujo.
5. Biblioteca local: buscar contenido reconocido, organizar y reutilizar páginas
   entre documentos; importación cómoda con ratón y teclado en PC.

## Qué significa buena calidad

- Conservar el archivo original sin reducirlo ni recomprimirlo; generar copias
  de trabajo, vistas previas y exportaciones por separado.
- Poder cotejar imagen y texto, corregir errores del OCR y saber qué páginas
  fallaron. No entregar resultados incompletos como si estuvieran completos.
- Separar dos salidas Word: **editable** (estructura reconstruida) y **visual**
  (página como imagen). La combinación actual de foto y texto no equivale a una
  reconstrucción de la maquetación.
- Soportar español con tildes, ñ, tablas, columnas, sellos y fotos insertadas.
  Manuscritos, fórmulas y documentos muy deteriorados requieren evaluación aparte.
- Medir calidad con material representativo y transcripciones cotejadas. Los
  porcentajes de calidad son objetivos de prueba, nunca garantías del producto.

## Decisión de arquitectura

Mantener Flutter, Riverpod y SQLite. Ya existen captura, filtros, OCR, biblioteca,
PDF, DOCX, voz y video; una reescritura completa no tiene evidencia que la justifique.

Usar Kotlin para cámara y servicios Android. Reservar Rust para algoritmos
propios costosos cuando un perfil de rendimiento demuestre su utilidad. Integrar
bibliotecas C/C++ existentes por FFI cuando resuelvan mejor el problema, sin
reescribirlas en Rust. No introducir Go y Rust a la vez sin una necesidad concreta.
Flutter admite integración nativa mediante `dart:ffi` y paquetes con build hooks.
[Documentación oficial](https://docs.flutter.dev/interop/bind-native-code).

Para el usuario habrá una aplicación; internamente puede contener Dart, Kotlin,
Rust y C/C++. Un APK empaqueta bibliotecas por ABI. En Windows, el `.exe` de Flutter
se distribuye con DLL y recursos; se puede entregar todo mediante un instalador.
Copiar únicamente el `.exe` no basta.
[Distribución Windows](https://docs.flutter.dev/platform-integration/windows/building).

## Cámaras de distintos fabricantes

Mantener un modo básico con captura, enfoque, exposición, flash y selección de
lente según las capacidades reales. Añadir un adaptador CameraX/Camera2 que
consulte las extensiones del fabricante. HDR y Night pueden estar disponibles,
pero dependen del modelo, lente y sistema; no equivalen a acceder a todas las
funciones privadas de la aplicación Cámara. Evaluar si mejoran el texto antes
de activarlas automáticamente. Las extensiones documentadas se limitan a vista
previa y fotografía, no a video.
[Android Camera Extensions](https://developer.android.com/media/camera/camera-extensions).

Ofrecer también importación de fotos tomadas con la cámara del fabricante, y
evaluar una captura delegada a esa app. Samsung A55 será el primer dispositivo
de aceptación; Xiaomi y Android de gama baja deben tener pruebas propias.

## Transcripción local propuesta

Evaluar `whisper.cpp` como motor inicial, compatible con Windows y Android. Es
un candidato técnico, no una integración existente. Separar Speech-to-Text de
Text-to-Speech: el código actual solo implementa el segundo.
[Repositorio del motor](https://github.com/ggml-org/whisper.cpp).

Flujo: importar → extraer audio → segmentar → transcribir → conservar tiempos →
corregir → exportar. Los modelos deben poder descargarse o importarse con
versión, hash, licencia, tamaño y borrado explícitos. Una vez instalado el modelo,
la inferencia debe funcionar sin conexión. No prometer diarización, exactitud
perfecta ni velocidad de tiempo real antes de medirlas en A55 y Windows.

## Estado de implementación

Se revisó la base, se incluyeron 20 skills completas y se corrigieron preparación,
conservación de originales, reapertura de cámara, recuperación SQLite y lectura
PDF común para Word/audio/video. El Word combinado conserva la página como
imagen y añade texto; todavía no reconstruye el diseño original.

Siguen pendientes reconstrucción avanzada de Word, extensiones de cámara,
transcripción local y distribución final. El [plan de trabajo](PLAN.md) y la
[revisión técnica](REVISION.md) separan esas tareas de lo comprobado.
