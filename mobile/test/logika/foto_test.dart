import 'package:bioroute/logika/foto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('data URL gambar diubah menjadi isi gambar', () {
    expect(bytesDariDataUrl('data:image/jpeg;base64,AQID'), [1, 2, 3]);
    expect(bytesDariDataUrl('data:image/png;base64, AQID '), [1, 2, 3]);
  });

  test('yang bukan foto atau rusak menjadi null, bukan error', () {
    expect(bytesDariDataUrl(null), isNull);
    expect(bytesDariDataUrl(''), isNull);
    expect(bytesDariDataUrl('https://contoh.id/foto.jpg'), isNull);
    expect(bytesDariDataUrl('data:text/html;base64,AQID'), isNull);
    expect(bytesDariDataUrl('data:image/jpeg;base64'), isNull);
    expect(bytesDariDataUrl('data:image/jpeg;base64,'), isNull);
    expect(bytesDariDataUrl('data:image/jpeg;base64,@@@'), isNull);
  });
}
