import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/constants/app_constants.dart';
import 'core/l10n/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/providers/settings_provider.dart';
import 'injection.dart';

/// Root MaterialApp configured with themes, locales, providers, and central router.
class SpendWiseApp extends StatefulWidget {
  const SpendWiseApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<SpendWiseApp> createState() => _SpendWiseAppState();
}

class _SpendWiseAppState extends State<SpendWiseApp> {
  late final List<SingleChildWidget> _providers;

  @override
  void initState() {
    super.initState();
    _providers = widget.dependencies.createProviders();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: _providers,
      child: Selector<SettingsProvider, ({ThemeMode themeMode, Locale locale})>(
        selector: (_, settings) =>
            (themeMode: settings.flutterThemeMode, locale: settings.locale),
        builder: (context, viewPrefs, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: viewPrefs.themeMode,
            locale: viewPrefs.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            initialRoute: AppRoutes.home,
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}
