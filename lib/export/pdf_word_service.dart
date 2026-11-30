import 'dart:typed_data';

import '../import/pdf_content.dart';
import 'docx_builder.dart';
import 'table_extractor.dart';

/// Conversión local reutilizable, independiente de la pantalla y con motores
/// sustituibles. El modo combinado conserva la página y añade texto editable;
/// no promete reconstruir exactamente el diseño del PDF.
class PdfWordService {
  final PdfContentReader reader;
  PdfWordService({PdfContentReader? reader})
    : reader = reader ?? PdfContentReader();

  Future<Uint8List> convert(
    Uint8List bytes, {
    String title = 'Documento',
    String? password,
    DocxMode mode = DocxMode.textAndImages,
    void Function(String)? onProgress,
  }) async {
    final pages = await reader.read(
      bytes,
      keepImages: mode != DocxMode.textOnly,
      recognizeMissing: mode != DocxMode.imagesOnly,
      password: password,
      onProgress: onProgress,
    );
    onProgress?.call('Creando documento Word…');
    return DocxBuilder.build(
      title: title,
      mode: mode,
      pages: [
        for (final page in pages)
          DocxPageInput(
            jpeg: page.image?.jpeg,
            imageWidth: page.image?.width ?? 0,
            imageHeight: page.image?.height ?? 0,
            text: page.text,
            blocks: page.image == null
                ? const []
                : TableExtractor.analyze(
                    page.lines,
                    pageWidth: page.image!.width.toDouble(),
                  ),
          ),
      ],
    );
  }
}
