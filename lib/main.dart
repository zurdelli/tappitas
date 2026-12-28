import 'package:country_picker/country_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tappitas/l10n/app_localizations.dart';
import 'package:tappitas/provider/collection_provider.dart';
import 'package:tappitas/provider/settings_provider.dart';
import 'package:tappitas/screens/home/home.dart';
import 'package:tappitas/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Aladin', 'Inter', 'InterTight']) {
      yield LicenseEntryWithLineBreaks(
          [font], await rootBundle.loadString('fonts/$font-OFL.txt'));
    }
  });
  final settings = SettingsProvider(await SharedPreferences.getInstance());
  final collection = CollectionProvider(settings)..load();
  runApp(TappitasApp(settings: settings, collection: collection));
}

class TappitasApp extends StatelessWidget {
  const TappitasApp(
      {super.key, required this.settings, required this.collection});

  final SettingsProvider settings;
  final CollectionProvider collection;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: collection),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
          title: 'Tappitas',
          debugShowCheckedModeBanner: false,
          localizationsDelegates: const [
            CountryLocalizations.delegate,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: settings.themeMode,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
