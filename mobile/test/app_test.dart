import 'package:bioroute/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('aplikasi terbuka dan menampilkan nama BioRoute', (tester) async {
    await tester.pumpWidget(const BioRouteApp());

    expect(find.text('BioRoute'), findsOneWidget);
  });
}
