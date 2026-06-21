import 'package:flutter_test/flutter_test.dart';
import 'package:e_commerce/main.dart';

void main() {
  testWidgets('ShopVault app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ShopVaultApp());
    expect(find.text('ShopVault'), findsOneWidget);
  });
}
