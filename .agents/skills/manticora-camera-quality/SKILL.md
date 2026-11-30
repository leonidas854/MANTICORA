---
name: manticora-camera-quality
description: Implementar o validar captura, importación fotográfica y conservación de originales en Manticora para Android de distintas marcas.
---

# Captura de Manticora

Consultar `docs/PRODUCTO.md`, el bloque 3 de `docs/PLAN.md` y los cambios ya
resueltos en `docs/REVISION.md`. La referencia física es Samsung A55; el usuario
pide también otras marcas. Una prueba con un modelo no acredita la marca entera.

## Decisiones del flujo

- `ScanSession.add` recibe una copia normalizada para editar y `originalBytes`
  para archivo. `readWorking` usa el espacio de coordenadas de `width/height`;
  `readOriginal` devuelve los bytes recibidos. No aplicar un Quad de la copia
  normalizada directamente sobre una imagen original con EXIF o dimensiones distintas.
- `ScanPage.editingFile` conserva compatibilidad con bibliotecas antiguas.
  `originalSha256 == null` no permite afirmar que un archivo antiguo sea intacto.
- La pausa invalida aperturas en curso. Serializar apertura/cierre y liberar el
  controlador también cuando initialize falla. Comprobar permisos denegados,
  volver de ajustes y cerrar la pantalla mientras se abre la cámara.
- Usar capacidades de la lente para flash, foco, exposición y zoom. CameraX
  Extensions requiere consulta por cámara; no sustituirla por una lista Samsung/Xiaomi.
  Registrar cuando una extensión no está disponible y conservar captura básica.

## Evidencia necesaria

Usar `test/camera_lifecycle_test.dart` para regresiones del controlador y
`test/repository_integration_test.dart` para conservación byte a byte. Para
calidad óptica, ejecutar una matriz física: hoja plana, inclinada, reflejo,
poca luz, texto pequeño, giro EXIF y diez capturas consecutivas. Comparar la
misma hoja importada desde la cámara original y capturada en Manticora.

Anotar modelo, Android, lente, tamaño de salida, modo, tiempos y fallos. Revisar
bordes cortados, foco, tildes/ñ y orden del OCR. No convertir resultados sintéticos
en mediciones de sensor. Mantener fotos privadas fuera de Git y usar un corpus
consentido cuando se comparta evidencia.

Referencia de capacidades: https://developer.android.com/media/camera/camera-extensions
