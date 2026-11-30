import 'package:flutter_test/flutter_test.dart';
import 'package:aihc/main.dart';

void main() {
  testWidgets('Shows safe prototype entry and navigation', (tester) async {
    await tester.pumpWidget(const AIHealthCareApp());
    await tester.tap(find.text('Explore prototype'));
    await tester.pumpAndSettle();
    expect(find.text('Every drop counts'), findsOneWidget);
    expect(find.text('Prototype mode'), findsOneWidget);
    await tester.tap(find.text('Donors').last);
    await tester.pumpAndSettle();
    expect(find.text('Live donors not connected'), findsOneWidget);
  });
}
