# Entorno de desarrollo y validación

Base comprobada: Flutter 3.47.2, Dart 3.13.2; dependencias fijadas en
`pubspec.lock`. No ejecutar `pub upgrade` como parte de una preparación rutinaria.
La app es Flutter; las skills son ayudas para desarrollo, no sus dependencias.

## En este equipo Linux

Flutter, SDK Android, Java, compilador C++, Rust/Cargo y Go ya estaban instalados.
También FFmpeg, ffprobe, eSpeak y Tesseract con `spa`/`eng`; faltaba activar las
rutas de Tesseract para la app y las pruebas. `setup.sh` lo hace ahora.

```bash
flutter pub get --enforce-lockfile
flutter analyze
bash setup.sh test
python3 -m unittest discover -s test -p 'setup_workflow_test.py' -v
flutter build linux --release
flutter build apk --debug --target-platform android-arm64
```

Para ejecutar Flutter directamente con OCR:

```bash
source tool/local-env.sh
flutter run -d linux
```

El script no modifica archivos de configuración del shell al activar OCR. Si se
usa otra instalación, definir `MANTICORA_OCR_ROOT` antes de cargarlo. En este
equipo `build/` enlaza a `~/.cache/manticora/build`, por lo que compilar necesita
permiso de escritura allí además de las cachés de Flutter/Gradle.

`flutter doctor -v` avisó de algunas licencias Android pendientes, aunque el APK
debug arm64 compiló con los componentes ya instalados. Revisarlas con
`flutter doctor --android-licenses` antes de añadir componentes del SDK.
La primera descarga de dependencias sí requiere conexión.

El build Android avisó que `ffmpeg_kit_flutter_new_min` aún aplica Kotlin Gradle
Plugin y deberá adaptarse a Built-in Kotlin para futuras versiones de Flutter.
Mantener el SDK fijado hasta validar esa actualización.

## Windows: preparación en la máquina de destino

La VM autorizada está en preparación: ver [evidencia Windows](VALIDACION-WINDOWS.md). Estos pasos no se
declaran ejecutados ni se afirma que el PC del usuario esté configurado.

1. Instalar Flutter 3.47.2 y Git; añadir Flutter a PATH.
2. Instalar Visual Studio con **Desktop development with C++**, MSVC y Windows SDK.
3. Habilitar el modo desarrollador de Windows si Flutter necesita crear symlinks.
4. Instalar Tesseract con español e inglés y hacer accesible `tesseract.exe`.
   Este requisito es de la versión actual; el instalador final deberá resolverlo.
5. Tener una voz española local disponible para `System.Speech` y comprobarla.

Desde PowerShell, en la carpeta del proyecto:

```powershell
flutter doctor -v
flutter pub get --enforce-lockfile
tesseract --list-langs
flutter analyze
flutter test --reporter expanded
flutter run -d windows
flutter build windows --release
```

Revisar expresamente pruebas omitidas: algunos tests multimedia dependen de
FFmpeg/ffprobe/eSpeak del host y no prueban el backend TTS de Windows por sí solos.
Hacer la validación manual del motor de voz y del FFmpeg empaquetado.

El resultado está en `build/windows/x64/runner/Release/`. Conservar carpeta
`data`, DLL y demás recursos junto al ejecutable, además de los redistribuibles
C++ que necesite la distribución. El workflow manual prepara ese bundle; no
incluye todavía un instalador con Tesseract, voces o modelos.
[Guía Flutter Windows](https://docs.flutter.dev/platform-integration/windows/building).

## Automatización preparada

`.github/workflows/quality.yml` ejecuta análisis y tests en Linux en PR/push a
`main`/`master`. En ejecución manual, `build_windows=true` añade la compilación
Windows y conserva el bundle como artefacto de desarrollo durante siete días.
No publica releases ni instala nada en dispositivos. Falta ejecutarlo en GitHub.

El corpus fotográfico local está excluido de Git. En CI sus pruebas se omiten
con razón visible; ese job no sustituye la aceptación de calidad. Antes de una
entrega, disponer del corpus completo y comprobar los skips del registro. El
descargador heredado `setup.sh corpus` todavía necesita endurecer validación de
HTTP, contenido y hashes antes de emplearlo como fuente reproducible de CI.

## Validación funcional pendiente

- Windows limpio: importar foto/PDF, OCR español, guardar/abrir DOCX en Word,
  exportar MP4 narrado, cerrar/reabrir y comprobar rutas con espacios y tildes.
- A55: permisos, enfoque, flash, rotación, segundo plano y lotes; probar sin red.
- Otro fabricante y dispositivo con menos RAM: verificar alternativa básica.
- PDF digital, escaneado y mixto: contar páginas y cotejar contenido exportado.
- Grabaciones: el flujo de transcripción todavía no existe; no confundirlo con TTS.

No usar archivos privados del usuario como fixtures del repositorio. El corpus
de aceptación debe tener permisos de uso y transcripciones de referencia.

### Preparación reproducible de Windows

En PowerShell (como administrador si se instala el compilador):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tool\setup-windows.ps1 -InstallBuildTools
```

El script usa `tool/windows-toolchain.json`, verifica los hashes y comprueba la
firma de Microsoft del instalador. Acepta `-CacheDirectory` con los tres archivos
indicados en el manifiesto para reutilizar las descargas. No instala OCR, FFmpeg
ni modelos; su disponibilidad debe verificarse aparte antes de probar cada flujo.

### Skills incluidas

`python3 tool/verify_skills.py` verifica 20 skills locales completas (228 archivos).
No ejecuta los scripts incluidos ni requiere acceso a Internet.
