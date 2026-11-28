import 'package:flutter_test/flutter_test.dart';
import 'package:munjiz_app/app/app.dart';

void main() {
  testWidgets('App initialization test', (WidgetTester tester) async {
    // Tests that MunjizApp widget instantiates successfully
    expect(const MunjizApp(), isNotNull);
  });
}
