import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// Flutter test configuration, picked up automatically by `flutter test` for
/// every test file of this folder.
///
/// `testWidgets` defaults to a **10-minute** timeout (see
/// `AutomatedTestWidgetsFlutterBinding.defaultTestTimeout`). That turns any
/// deadlock — typically a platform-channel reply that never arrives inside the
/// fake clock — into a 10-minute wait. Failing after 45 s keeps the suite fast
/// while staying far above the real duration of these tests, which all run on
/// the fake clock and finish in milliseconds.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final TestWidgetsFlutterBinding binding =
      TestWidgetsFlutterBinding.ensureInitialized();
  if (binding is AutomatedTestWidgetsFlutterBinding) {
    binding.defaultTestTimeout = const Timeout(Duration(seconds: 45));
  }
  await testMain();
}
