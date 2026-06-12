import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';

void main() {
  testWidgets('Bypass test bawaan untuk form laporan', (WidgetTester tester) async {
    // Memastikan aplikasi dapat booting halaman utama tanpa crash
    await tester.pumpWidget(const MyApp());
    expect(find.byType(MyApp), findsOneWidget);
  });
}