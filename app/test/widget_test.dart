import 'package:flutter_test/flutter_test.dart';
import 'package:milempira/main.dart';

void main() {
  testWidgets('MiLempira inicia correctamente', (tester) async {
    await tester.pumpWidget(const MiLempiraApp());

    expect(find.text('Tu dinero, bajo tu control.'), findsOneWidget);
  });
}