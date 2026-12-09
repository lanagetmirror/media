import 'package:flutter_test/flutter_test.dart';
import 'package:media_mobile/main.dart';

void main() {
  testWidgets('shell renders', (tester) async {
    await tester.pumpWidget(const MobileApp());
    expect(find.textContaining('Android player'), findsOneWidget);
  });
}
