---
name: manticora-local-media
description: Desarrollar y evaluar PDF a audio/video y transcripción local de grabaciones en Manticora, con motores sustituibles y exportaciones verificables.
---

# Documentos y grabaciones locales

Leer `docs/PRODUCTO.md`, `docs/ARQUITECTURA.md` y los bloques 4 y 5 de
`docs/PLAN.md`. Distinguir OCR (imagen a texto), TTS (texto a voz) y STT
(grabación a texto). La existencia de TtsService no acredita transcripción.

## PDF a audio/video

Usar `PdfContentReader` como lectura común por página. El audio también necesita
rasterización para reconocer escaneos. No decidir OCR usando la suma del texto
de todo el documento. Preservar índices y páginas vacías; el texto de una página
no debe desplazarse a otra después de un fallo. Un render incompleto debe fallar
explícitamente. Para páginas mixtas con una cabecera digital y un escaneo, evaluar
regiones antes de afirmar cobertura OCR completa.

Separar composición de Word/PPTX de render fiel. Si una lámina trunca texto,
fragmentarla o presentar el límite; no narrar contenido omitido visualmente sin
indicarlo. Verificar con ffprobe duración, pistas, resolución y orden. Conservar
un archivo final anterior hasta que el nuevo esté validado. Al cancelar, terminar
procesos, cerrar motores y retirar únicamente el directorio temporal del trabajo.

## Transcripción

Evaluar whisper.cpp como candidato, sin introducir un segundo backend nativo
por seguir un ejemplo. Para Windows, comparar binario local/FFI; para Android,
una biblioteca empaquetada por ABI. No asumir que Process.run ejecuta un binario
arbitrario desde almacenamiento de usuario en Android.

Mantener una interfaz sustituible para motor, progreso, cancelación y segmentos
con inicio/fin. Conservar la grabación original. Preparar audio mono a 16 kHz
cuando el motor seleccionado lo requiera. Verificar el contrato de su versión,
no copiar flags de otra distribución de Whisper.

Modelos: registrar origen, revisión, licencia, bytes y SHA-256; descargar a un
temporal, verificar y renombrar al terminar. Un modelo descargado no demuestra
calidad. Medir WER contra una transcripción revisada, tiempo, memoria y falsos
positivos en silencio; incluir español, ruido, grabación larga y voces distintas.
No anunciar diarización sin motor y pruebas propios.

Las salidas TXT/DOCX/SRT/VTT deben conservar tildes y marcas de tiempo monótonas,
sin segmentos fuera de la duración. No enviar material a APIs externas como
alternativa automática a un motor local ausente.

Referencias: https://github.com/ggml-org/whisper.cpp y https://ffmpeg.org/documentation.html
