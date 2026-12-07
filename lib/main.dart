import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'utils/app_strings.dart';

/// Entry point of the app: one line, it only starts Flutter.
void main() => runApp(const CovoitCampusApp());

/// Root widget of Covoit Campus.
///
/// StatelessWidget because it is purely presentational: it configures the
/// [MaterialApp] (theme, first screen) once and never needs to rebuild itself.
class CovoitCampusApp extends StatelessWidget {
  const CovoitCampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      // Light + dark themes are both defined centrally in theme/app_theme.dart.
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system, // follow the phone's system setting
      home: const HomeScreen(),
    );
  }
}
