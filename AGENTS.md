# Manticora

Aplicación Flutter local para documentos y multimedia. Leer `docs/PRODUCTO.md`,
`docs/REVISION.md` y el bloque correspondiente de `docs/PLAN.md` antes de cambios
grandes. Prioridad de usuario: Windows y Android (Samsung A55 como referencia,
compatibilidad con otras marcas), PDF/fotos a Word de calidad y grabaciones a texto.

- Conservar Flutter, Riverpod y SQLite; no añadir otro framework por seguir un
  ejemplo de una skill. La integración nativa se decide con evidencia de calidad
  o rendimiento, sin introducir Rust y Go simultáneamente por defecto.
- Funciones por dispositivo deben comprobar capacidades, no inferirlas solo por
  marca. No prometer todas las funciones de la cámara original del fabricante.
- Conservar originales y comunicar exportaciones parciales. Las deficiencias
  actuales están registradas en la revisión; no tratarlas como comportamiento deseado.
- Trabajar localmente; no enviar documentos o grabaciones a servicios externos
  como solución implícita. Diferenciar OCR, TTS y Speech-to-Text.
- Separar lógica de conversión y widgets al modificar un flujo. Los nuevos motores
  deben poder sustituirse en pruebas mediante inyección.
- Leer `docs/SKILLS.md` para skills y límites de sus ejemplos. No activar drivers
  de test en el entrypoint de producción. No actualizar dependencias en bloque.
- Baseline Flutter 3.47.2 / Dart 3.13.2. Comprobar con `flutter analyze` y
  `bash setup.sh test`; el script activa Tesseract local. Cambios en preparación:
  `python3 -m unittest discover -s test -p 'setup_workflow_test.py' -v`.
- Reportar pruebas omitidas y plataforma probada. Un build Linux no acredita
  Windows; mocks/widgets no acreditan cámara real. Windows debe compilarse en Windows.
- Mantener `pubspec.lock`. No editar registrantes generados de plugins, subir
  binarios/modelos/documentos privados ni tocar bibliotecas reales durante pruebas.
- Los logs locales están en `.setup-logs/`; `build/` puede ser un enlace fuera
  del repositorio. No borrar bibliotecas o cachés para resolver un fallo sin
  entender su causa.
