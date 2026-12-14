import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:milempira/app.dart';

void main() {
  testWidgets('MiLempira inicia correctamente', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MiLempiraApp()));

    await tester.pumpAndSettle();

    expect(find.text('MiLempira'), findsOneWidget);
    expect(find.text('Tu dinero, bajo tu control.'), findsOneWidget);
  });
}
