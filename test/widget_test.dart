import 'package:flutter_test/flutter_test.dart';
import 'package:shop_and_earn/main.dart';

void main() {
  testWidgets('Shop and Earn home screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ShopAndEarnApp());
    expect(find.text('SHOP AND EARN'), findsOneWidget);
  });
}
