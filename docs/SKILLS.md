# Skills para continuar Manticora

Las **20 skills completas** están incluidas en [`.agents/skills/`](../.agents/skills/)
dentro del proyecto: instrucciones, referencias, plantillas y scripts auxiliares.
No son enlaces a la instalación personal del desarrollador. Se excluyen únicamente
cachés de Python y archivos del sistema. Copiadas el 30 de noviembre de 2026.

Una skill guía el trabajo del agente; no incorpora por sí sola una función en la
app ni instala dependencias de sus scripts. Se utilizan solo las pertinentes a
cada tarea, manteniendo Flutter, Riverpod, SQLite y procesamiento local.

| Skill nueva | Uso |
|---|---|
| `flutter-apply-architecture-best-practices` | Separar pantallas, estado, servicios y repositorios |
| `flutter-build-responsive-layout` | Ventanas de PC, móvil y tablet |
| `flutter-add-integration-test` | Flujos reales de la app en dispositivos |
| `flutter-add-widget-test` | Estados y comportamiento de pantallas |
| `flutter-setup-localization` | Centralizar textos y traducciones |
| `dart-setup-ffi-assets` | Empaquetar motores C/C++ con Flutter |
| `dart-use-ffigen` | Generar bindings para interfaces nativas |
| `rust-best-practices` | Calidad, errores, memoria y pruebas de Rust |

Las cinco primeras proceden de [Flutter](https://github.com/flutter/agent-plugins),
las dos siguientes de [Dart](https://github.com/dart-lang/skills) y la última de
[Apollo](https://github.com/apollographql/skills). Se revisaron los archivos antes
de instalarlos y se fijaron revisiones, sin ejecutar scripts de las skills.

## Reproducibilidad

[`skills-lock.json`](skills-lock.json) registra nombre, repositorio, commit, ruta
y SHA-256 de cada archivo instalado. Revisiones:

```text
flutter/agent-plugins  ff6d472ee66dbed566c4500edee460c94fde0a02
dart-lang/skills      f84b16872b5d186f4e877511b49b93c204a1c4ef
apollographql/skills  f2cb3f798b42e63b17e0c97be3b70f83a2a46e0d
```

El repositorio incluye las copias necesarias para trabajar sin descargar las
skills de nuevo. Las ocho anteriores tienen repositorio y revisión fijados; nueve son snapshots de las skills locales, identificados por sus hashes.
Para comprobar integridad:

```bash
python3 tool/verify_skills.py
```

No ejecutar automáticamente los scripts incluidos: revisar primero sus requisitos
y si sirven para la tarea. No sustituir las dependencias de `pubspec.lock` por las
de un ejemplo. Las licencias de origen disponibles se conservan junto a cada skill.

## Skills adicionales incluidas en el proyecto

- `pdf`, `docx`, `pptx`: formatos, estructura y comprobación de documentos.
- `impeccable`, `emil-design-eng`: revisión y mejora de interfaz cuando corresponda.
- `systematic-debugging`, `test-driven-development`: reproducir errores y probar correcciones.
- `sisifo-fuentes-ocr`, `sisifo-calidad-espanol`: cotejo de OCR y corpus en español
  cuando se trabaje con documentos de referencia.

Las guías nuevas deben adaptarse al repositorio: conservar Riverpod; no sustituir
el gestor de estado por el ejemplo de una skill. Para pruebas nuevas usar
`integration_test` según la documentación vigente; no activar extensiones de
`flutter_driver` en el entrypoint de producción. Para FFI, revisar las APIs de
las versiones realmente seleccionadas y usar SHA-256 para binarios descargados.

No se instaló un servidor, un servicio OCR en la nube ni modelos de transcripción.
La elección del motor y del modelo debe venir de las mediciones del plan.

## Guías propias de Manticora

- `manticora-camera-quality`: captura por capacidades, originales y pruebas físicas.
- `manticora-local-media`: PDF a audio/video, STT local, modelos y mediciones.
- `manticora-windows-validation`: VM autorizada, compilación y distribución Windows.

Estas tres skills se escribieron para el proyecto y pasaron el validador de
`skill-creator`. Sus instrucciones no certifican funcionalidades pendientes.
