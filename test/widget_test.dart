import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasir_app/app.dart';

void main() {
  testWidgets('App starts without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: KasirApp()));
    expect(find.byType(KasirApp), findsOneWidget);
  });
}
