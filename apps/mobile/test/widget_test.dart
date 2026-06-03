import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pethaven/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PetHavenApp()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ProviderScope), findsOneWidget);
  });
}
