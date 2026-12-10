import 'package:bioroute/layar/akun/layar_login.dart';
import 'package:bioroute/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('aplikasi terbuka di layar masuk', (tester) async {
    await tester.pumpWidget(const BioRouteApp());

    expect(find.byType(LayarLogin), findsOneWidget);
  });
}
