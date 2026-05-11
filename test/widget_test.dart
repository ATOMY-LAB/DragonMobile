import 'package:flutter_test/flutter_test.dart';

import 'package:dragonmobile/app.dart';

void main() {
  testWidgets('App boots', (tester) async {
    await tester.pumpWidget(const EpaddleApp());
    expect(find.text('ePaddle'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });
}
