import 'package:material_ui/material_ui.dart';

import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';

class MiLempiraApp extends StatelessWidget {
  const MiLempiraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MiLempira',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
