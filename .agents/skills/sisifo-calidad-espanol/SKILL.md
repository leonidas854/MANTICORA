---
name: sisifo-calidad-espanol
description: Revisar español, puntuación, ñ, tildes y errores OCR en fuentes y guiones sin reescribir citas literales.
---

# Español y legibilidad

Distingue tres tipos de texto: prosa editorial, pregunta y fragmento literal. Esa decisión determina qué corrección es admisible.

- Prosa: revisar concordancia, referentes claros, oraciones completas y signos finales. Evitar párrafos artificiales y relleno.
- Preguntas: apertura ¿ y cierre ?, una sola tarea, sujeto inequívoco. No añadir un punto después de ?.
- Fragmentos y citas: conservar exactamente grafía, mayúsculas, cifras y puntuación de la fuente. Una opción nominal puede no tener punto. Si se necesita una oración completa, elegir otra cita completa; no inventar la terminación.

Ejecuta `sisifo calidad --salida revision-espanol.json`. Lee cada incidencia en contexto. NLTK segmenta y spaCy aporta análisis gramatical; no son autoridad ortográfica ni jurídica. «ano» puede ser una palabra válida: no reemplazar todas sus apariciones por «año».

Ante «ninos», «Sifiani», «educaciÃ³n» o un numeral dudoso, volver a la imagen. Registrar candidato → corrección y motivo. Una coincidencia aproximada solo ayuda a encontrar el pasaje: no aprueba la cita. Al cerrar, señalar qué archivos se revisaron realmente y cuáles siguen pendientes.
