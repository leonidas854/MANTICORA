# Preparación y evidencia Windows

Fecha: 30 de noviembre de 2026. VM autorizada por el usuario:
`forense-nhs-win10`. No se modificó `forense-nhs-win10-base`.

## Estado encontrado

VirtualBox 7.2.22, 4 GB RAM, 2 CPU, disco de 64 GB sin particiones y tarjetas de
red desactivadas. La VM abría el instalador de Windows, no un escritorio ya
instalado. Se comprobó con diskpart antes de instalar. La ISO existente contiene
Windows 10 de 2019; se seleccionó Pro x64 para el entorno de pruebas, sin clave
ni activación proporcionadas por el usuario.

## Preparación realizada

- Instalación de Windows en el disco vacío de esta VM.
- Cuenta local dedicada `ManticoraTest`; no se necesita cuenta Microsoft.
- Guest Additions 7.2.22 descargadas del distribuidor oficial; SHA-256 cotejado
  con `SHA256SUMS` de VirtualBox.
- Flutter 3.47.2 Windows y MinGit 2.56.1.windows.2 descargados; hashes cotejados
  con sus manifiestos oficiales. Build Tools 2022 descargado para instalación.
- `tool/setup-windows.ps1` y `tool/windows-toolchain.json` preparan SDK/Git,
  verifican hashes y firma Microsoft antes de instalar Build Tools opcionalmente.
- Intercambio acotado a `/tmp/manticora-win-share`; contiene copias de herramientas
  y proyecto. No se comparte el home del usuario ni su biblioteca documental.

## Comprobaciones pendientes

Este registro no acredita aún compilación ni ejecución de Manticora en Windows.
Faltan terminar toolchain, `flutter doctor`, build, apertura de UI y motores reales.
La ISO antigua puede requerir actualización para las herramientas actuales;
comprobar el diagnóstico del instalador y no forzar requisitos ignorados.

Las descargas y la carpeta compartida son temporales del host, fuera de Git.
El script verifica versiones y no actualiza dependencias de Dart en bloque.
El manifiesto fija el hash de Build Tools obtenido en esta revisión: si Microsoft
cambia el archivo en su URL de canal, actualizar el hash solo después de verificar
la nueva firma/origen, nunca desactivar la comprobación.
