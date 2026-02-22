// test/widget_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:hala_build/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
  });
}
