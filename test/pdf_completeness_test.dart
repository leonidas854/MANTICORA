import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:manticora/core/failure.dart';
import 'package:manticora/export/pdf_tools.dart';
import 'package:printing/printing.dart';
import 'package:printing/src/interface.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

class _Renderer extends PrintingPlatform {
  bool fail = false;
  @override
  Stream<PdfRaster> raster(
    Uint8List document,
    List<int>? pages,
    double dpi,
  ) async* {
    yield PdfRaster(2, 2, Uint8List.fromList(List.filled(16, 255)));
    if (fail) throw StateError('renderer failed on page 2');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Uint8List pdf;
  late PrintingPlatform original;
  late _Renderer renderer;
  setUp(() async {
    final doc = sf.PdfDocument();
    doc.pages.add();
    doc.pages.add();
    pdf = Uint8List.fromList(await doc.save());
    doc.dispose();
    original = PrintingPlatform.instance;
    PrintingPlatform.instance = renderer = _Renderer();
  });
  tearDown(() {
    PrintingPlatform.instance = original;
  });
  test(
    'a renderer that stops early must not return a successful partial PDF',
    () async {
      await expectLater(PdfTools.rasterize(pdf), throwsA(isA<AppFailure>()));
    },
  );
  test('a renderer failure after page one is surfaced', () async {
    renderer.fail = true;
    await expectLater(PdfTools.rasterize(pdf), throwsA(isA<AppFailure>()));
  });
  test('compression cannot silently drop the final page', () async {
    await expectLater(PdfTools.compress(pdf), throwsA(isA<AppFailure>()));
  });
  test('reordering refuses nonexistent pages', () async {
    await expectLater(
      PdfTools.reorderPages(pdf, [0, 5]),
      throwsA(isA<AppFailure>()),
    );
  });
  test('valid page selection can render just one page', () async {
    expect(await PdfTools.rasterize(pdf, pages: [1]), hasLength(1));
  });
}
