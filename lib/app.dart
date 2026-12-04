import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnifetch/l10n/app_localizations.dart';
import 'package:omnifetch/state/providers.dart';
import 'package:omnifetch/ui/screens/home_shell.dart';

class OmniFetchApp extends ConsumerWidget {
  const OmniFetchApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'OmniFetch',
      onGenerateTitle: (context) =>
          AppLocalizations.of(context)?.appTitle ?? 'OmniFetch',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      locale: settings.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2563EB),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF3B82F6),
        brightness: Brightness.dark,
      ),
      home: const HomeShell(),
    );
  }
}
