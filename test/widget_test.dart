import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('InvestMate berhasil ditampilkan', (WidgetTester tester) async {
    await tester.pumpWidget(const InvestMateApp());

    expect(find.text('INVESTMATE'), findsOneWidget);
    expect(find.text('SIMULASI INVESTASI'), findsOneWidget);
    expect(find.text('HITUNG'), findsOneWidget);
    expect(find.text('RESET'), findsOneWidget);
  });
}