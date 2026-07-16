import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:samhori_account_app/main.dart';

void main() {
  Get.testMode = true;

  testWidgets('Home screen shows customers and sellers', (tester) async {
    await tester.pumpWidget(const SamhoriApp());

    expect(find.text('العملاء'), findsOneWidget);
    expect(find.text('البائعين'), findsOneWidget);
  });
}
