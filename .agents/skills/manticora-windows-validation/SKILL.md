---
name: manticora-windows-validation
description: Preparar, compilar y validar Manticora en Windows o en su VM autorizada, distinguiendo bundle, instalador y pruebas reales de motores.
---

# Windows de Manticora

Leer `docs/DESARROLLO.md` y el estado fechado de `docs/VALIDACION-WINDOWS.md`
cuando exista. El usuario autorizó usar e instalar herramientas en
`forense-nhs-win10`. `forense-nhs-win10-base` pertenece a otro entorno; no modificarla.

## Preparación

Inspeccionar sistema, disco, red y herramientas antes de reinstalar nada. El
nombre de una VM no prueba que tenga Windows instalado. Mantener cambios de
VirtualBox en la VM autorizada y montar solo una copia del proyecto o una carpeta
acotada de intercambio. No compartir el home completo ni bibliotecas privadas.

Conservar Flutter 3.47.2 y Dart 3.13.2. Verificar el SHA-256 del SDK contra el
manifiesto oficial de Flutter y conservar pubspec.lock. Instalar el toolchain de
C++ de Visual Studio con CMake y SDK de Windows; comprobar los requisitos del
sistema de la versión elegida. Ejecutar `flutter doctor -v` antes del build.

## Validación

Ejecutar `flutter analyze`, las pruebas compatibles con Windows y
`flutter build windows --release` **dentro de Windows**. Archivar logs locales,
versiones y códigos de salida. Las pruebas que requieran herramientas del host
Linux deben omitirse explícitamente o instalar equivalentes; no marcarlas como
aprobadas por usar mocks.

Abrir el bundle y probar con documentos sintéticos: importar foto y PDF,
OCR español, Word, PDF buscable, PDF a video, TTS Windows y reabrir biblioteca.
Comprobar todos los archivos del bundle, no solo el exe. Incluir DLL, idiomas y
motores en el ensayo de distribución y repetir sin PATH del desarrollador.

Si se entrega un instalador, probar actualización y desinstalación conservando
biblioteca. Firma de distribución y activación de Windows requieren los recursos
legítimos del titular; no sustituirlos con claves o certificados inventados.
Documentar por separado compilación, apertura UI, motores reales y pruebas sin red.

Referencias: https://docs.flutter.dev/platform-integration/windows/setup y
https://docs.flutter.dev/platform-integration/windows/building
