import 'package:flutter_test/flutter_test.dart';
import 'package:reread_seller/main.dart';

void main() {
  testWidgets('ReReadSellerApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ReReadSellerApp());
    expect(find.byType(ReReadSellerApp), findsOneWidget);
  });
}
