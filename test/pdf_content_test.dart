import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manticora/export/pdf_tools.dart';
import 'package:manticora/export/pdf_word_service.dart';
import 'package:manticora/import/pdf_content.dart';
import 'package:manticora/imaging/ocr_service.dart';

void main() {
  final source = Uint8List(0);
  final jpeg = Uint8List.fromList([255, 216, 255, 217]);
  late Directory temp;
  setUp(() async {
    temp = await Directory.systemTemp.createTemp('pdf-content-test-');
  });
  tearDown(() async {
    await temp.delete(recursive: true);
  });

  PdfContentReader reader({
    required List<String> texts,
    required List<int> rendered,
    bool ocrFails = false,
  }) => PdfContentReader(
    extract: (_) => texts,
    render: (_, index) async {
      rendered.add(index);
      return RasterPage(jpeg, 100, 200);
    },
    recognize: (file) async {
      expect(await file.readAsBytes(), jpeg);
      if (ocrFails) throw StateError('OCR unavailable');
      return const OcrResult('Página escaneada con ñ y tildes.', []);
    },
    temporaryDirectory: () async => temp.createTemp('work-'),
  );

  test(
    'audio from mixed PDF recognizes each missing page without keeping images',
    () async {
      final rendered = <int>[];
      final pages = await reader(
        texts: ['Texto digital suficientemente largo.', '', 'Fin'],
        rendered: rendered,
      ).read(source, keepImages: false);
      expect(pages.map((p) => p.text), [
        'Texto digital suficientemente largo.',
        'Página escaneada con ñ y tildes.',
        'Fin',
      ]);
      expect(rendered, [1]);
      expect(pages.every((p) => p.image == null), isTrue);
      expect(temp.listSync(), isEmpty);
    },
  );
  test(
    'OCR failure is propagated and its temporary image is removed',
    () async {
      await expectLater(
        reader(
          texts: [''],
          rendered: [],
          ocrFails: true,
        ).read(source, keepImages: false),
        throwsA(isA<Exception>()),
      );
      expect(temp.listSync(), isEmpty);
    },
  );
  test(
    'PDF to Word includes all page images and editable digital and OCR text',
    () async {
      final bytes = await PdfWordService(
        reader: reader(texts: ['Digital conservado', ''], rendered: []),
      ).convert(source, title: 'Prueba');
      final archive = ZipDecoder().decodeBytes(bytes);
      expect(
        archive.files.where((f) => f.name.startsWith('word/media/')),
        hasLength(2),
      );
      final xml = String.fromCharCodes(
        archive.findFile('word/document.xml')!.content,
      );
      expect(xml, contains('Digital conservado'));
      expect(xml, contains('escaneada'));
      expect(temp.listSync(), isEmpty);
    },
  );
}
