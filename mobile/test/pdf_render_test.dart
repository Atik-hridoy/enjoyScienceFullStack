import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('local textbook PDF opens and renders through PDFium', () async {
    final document = await PdfDocument.openFile('test/fixtures/physics_force.pdf');
    try {
      expect(document.pages.length, 2);
      final page = document.pages.first;
      final image = await page.render(fullWidth: 320, fullHeight: 320 * page.height / page.width);
      expect(image, isNotNull);
      expect(image!.pixels.length, greaterThan(10000));
      image.dispose();
    } finally {
      await document.dispose();
    }
  });
}
