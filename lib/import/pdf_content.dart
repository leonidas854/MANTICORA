import 'dart:io';
import 'dart:typed_data';

import '../core/failure.dart';
import '../core/device_profile.dart';
import '../data/repositories/storage_service.dart';
import '../export/pdf_tools.dart';
import '../imaging/ocr_service.dart';

/// Una página conserva su posición aunque esté vacía. OCR y texto digital no
/// se deciden a partir del total de caracteres de las otras páginas.
class PdfContentPage {
  final int index;
  final String text;
  final RasterPage? image;
  final List<OcrLine> lines;
  final bool usedOcr;
  const PdfContentPage({
    required this.index,
    required this.text,
    this.image,
    this.lines = const [],
    this.usedOcr = false,
  });
}

class PdfContentReader {
  final List<String> Function(Uint8List) extract;
  final Future<RasterPage> Function(Uint8List, int) render;
  final Future<OcrResult> Function(File) recognize;
  final Future<Directory> Function() temporaryDirectory;

  PdfContentReader({
    List<String> Function(Uint8List)? extract,
    Future<RasterPage> Function(Uint8List, int)? render,
    Future<OcrResult> Function(File)? recognize,
    Future<Directory> Function()? temporaryDirectory,
  }) : extract = extract ?? PdfTools.extractText,
       render = render ?? _render,
       recognize =
           recognize ??
           ((file) => OcrService.instance.recognizeFile(file.path)),
       temporaryDirectory = temporaryDirectory ?? _temporaryDirectory;

  static Future<RasterPage> _render(Uint8List bytes, int index) async =>
      (await PdfTools.rasterize(bytes, pages: [index])).single;

  static Future<Directory> _temporaryDirectory() async =>
      (await StorageService.instance.tmpDir).createTemp('pdf-ocr-');

  Future<List<PdfContentPage>> read(
    Uint8List bytes, {
    required bool keepImages,
    bool recognizeMissing = true,
    String? password,
    void Function(String)? onProgress,
  }) async {
    final source = password == null
        ? bytes
        : await PdfTools.removeProtection(bytes, password);
    final texts = extract(source).map(PdfTools.normalizeExtractedText).toList();
    if (texts.isEmpty ||
        texts.length > DeviceProfile.current.maxPagesPerExport) {
      throw const AppFailure.validation(
        'El PDF está vacío o supera el límite de páginas del dispositivo.',
      );
    }
    final result = <PdfContentPage>[];
    for (var i = 0; i < texts.length; i++) {
      onProgress?.call('Leyendo página ${i + 1} de ${texts.length}…');
      final needsOcr = recognizeMissing && texts[i].trim().isEmpty;
      final image = keepImages || needsOcr ? await render(source, i) : null;
      var text = texts[i];
      var lines = const <OcrLine>[];
      if (needsOcr) {
        final dir = await temporaryDirectory();
        try {
          final file = File('${dir.path}/page.jpg');
          await file.writeAsBytes(image!.jpeg, flush: true);
          onProgress?.call('Reconociendo página ${i + 1} de ${texts.length}…');
          final ocr = await recognize(file);
          text = ocr.text;
          lines = ocr.lines;
        } catch (e, st) {
          throw AppFailure.from(e, st, 'Reconociendo la página ${i + 1}');
        } finally {
          if (await dir.exists()) await dir.delete(recursive: true);
        }
      }
      result.add(
        PdfContentPage(
          index: i,
          text: text,
          image: keepImages ? image : null,
          lines: lines,
          usedOcr: needsOcr,
        ),
      );
    }
    return result;
  }
}
