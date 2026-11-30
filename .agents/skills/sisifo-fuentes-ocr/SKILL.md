---
name: sisifo-fuentes-ocr
description: Extraer libros y PDF escaneados con trazabilidad por página, comparar OCR y preparar una transcripción cotejable antes de usarla como fuente.
---

# Fuentes y OCR

Lee `AGENTS.md` y `docs/CALIDAD_Y_SKILLS.md` del motor. Identifica archivo, edición, número de páginas y SHA-256; conserva los originales.

1. Ejecuta `sisifo extraer` desde el trabajo. Lee `fuentes/textos/extraccion-informe.json` y los `.pages.json`. No ocultes errores ni cambies texto manualmente sin registrar una versión.
2. Si hay imagen o texto digital corrupto, usa el motor OCR configurado en el equipo. Registra motor, modelo, DPI y páginas; procesa la totalidad para una entrega completa. Para comparar motores basta una muestra rotulada como diagnóstico.
3. Compara digital y OCR, luego abre las imágenes: ñ, tildes, I/l/1, O/0, II/III, cifras, negaciones y guiones. No elijas automáticamente el candidato por confianza o longitud.
4. Transcribe por página, registra diff, imagen y motivo. Encabezados, sellos y firmas no son contenido de preguntas. Una tabla necesita preservar filas y columnas.
5. Busca una edición pública mejor si el original es ilegible; compara artículos y anexos antes de sustituirla. Nunca trasladar números de página entre ediciones.

Entrega: original inmutable, candidatos, transcripción cotejada, incidencias pendientes y correspondencia de páginas. La skill no instala motores ni certifica páginas por sí sola.
