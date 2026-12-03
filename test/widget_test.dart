import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_takas/main.dart';

void main() {
  testWidgets('Kampüs Takas başlatma testi', (WidgetTester tester) async {
    await tester.pumpWidget(const KampusTakasApp());
  });
}
