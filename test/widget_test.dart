import 'package:flutter_test/flutter_test.dart';

import 'package:covoit_campus/main.dart';

void main() {
  testWidgets('App boots and shows the branded home header',
      (WidgetTester tester) async {
    // Build the real app root (theme + first screen).
    await tester.pumpWidget(const CovoitCampusApp());
    await tester.pumpAndSettle();

    // The header title proves HomeScreen was built successfully.
    expect(find.text('Covoit Campus'), findsOneWidget);
    expect(find.text('Rides from your campus'), findsOneWidget);
  });
}
