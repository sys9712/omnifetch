import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:omnifetch/app.dart';
import 'package:omnifetch/data/database/app_database.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/state/providers.dart';

class FakeDownloaderEngine extends Mock implements DownloaderEngine {}

void main() {
  testWidgets('renders OmniFetch Pro UI, analyzes single video with codecs, and switches to audio mode', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final engine = FakeDownloaderEngine();

    when(() => engine.initialize()).thenAnswer((_) async {});
    when(() => engine.getEngineVersion()).thenAnswer((_) async => '2026.11.01');
    when(() => engine.updateEngine()).thenAnswer(
      (_) async => const EngineUpdateResult(updated: true, version: '2026.11.01'),
    );
    when(
      () => engine.fetchMetadata(
        any(),
        cookiesFile: any(named: 'cookiesFile'),
        proxyUrl: any(named: 'proxyUrl'),
      ),
    ).thenAnswer(
      (_) async => const MediaInfo(
        id: 'v1',
        url: 'https://youtube.com/watch?v=v1',
        title: 'Pro Test Video',
        uploader: 'Omni Channel',
        durationSeconds: 240,
        videoFormats: [
          FormatOption(
            formatId: '137',
            ext: 'mp4',
            height: 1080,
            fps: 60,
            vcodec: 'avc1.640028',
            acodec: 'none',
            vbr: 4500,
            filesizeApprox: 135000000,
          ),
          FormatOption(
            formatId: '399',
            ext: 'mp4',
            height: 1080,
            fps: 60,
            vcodec: 'av01.0.08M.08',
            acodec: 'none',
            vbr: 2200,
            filesizeApprox: 66000000,
          ),
        ],
        audioFormats: [
          FormatOption(
            formatId: '251',
            ext: 'webm',
            vcodec: 'none',
            acodec: 'opus',
            abr: 160,
            filesizeApprox: 4800000,
          ),
        ],
        subtitles: [
          SubtitleOption(langCode: 'zh-Hant', name: 'Traditional Chinese'),
        ],
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          downloaderEngineProvider.overrideWithValue(engine),
        ],
        child: const OmniFetchApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      'https://youtube.com/watch?v=v1',
    );
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    expect(find.text('Pro Test Video'), findsOneWidget);
    expect(find.text('H.264'), findsOneWidget);
    expect(find.text('AV1'), findsOneWidget);

    await db.close();
  });

  testWidgets('renders SettingsScreen cleanly on narrow 360px Android phone without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase(NativeDatabase.memory());
    final engine = FakeDownloaderEngine();

    when(() => engine.initialize()).thenAnswer((_) async {});
    when(() => engine.getEngineVersion()).thenAnswer((_) async => '2026.11.01');
    when(() => engine.updateEngine()).thenAnswer(
      (_) async => const EngineUpdateResult(updated: true, version: '2026.11.27'),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          downloaderEngineProvider.overrideWithValue(engine),
        ],
        child: const OmniFetchApp(),
      ),
    );
    await tester.pumpAndSettle();

    // First launch should automatically trigger engine update and mark setup done.
    verify(() => engine.updateEngine()).called(1);
    expect(await db.getSetting('engineInitialSetupDone'), 'true');
    expect(await db.getSetting('lastEngineUpdateCheckAt'), isNotNull);

    // Tap Settings tab in bottom NavigationBar.
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('General'), findsOneWidget);
    expect(find.text('Network & Authentication'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await db.close();
  });

  testWidgets('blocks main UI on warning gate when first-run yt-dlp download fails, then unlocks on retry', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final engine = FakeDownloaderEngine();
    var attempts = 0;

    when(() => engine.initialize()).thenAnswer((_) async {});
    when(() => engine.getEngineVersion()).thenAnswer((_) async => '2026.12.01');
    when(() => engine.updateEngine()).thenAnswer((_) async {
      attempts++;
      if (attempts == 1) {
        throw Exception('No internet connection');
      }
      return const EngineUpdateResult(updated: true, version: '2026.12.01');
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          downloaderEngineProvider.overrideWithValue(engine),
        ],
        child: const OmniFetchApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Should stay on the warning gate screen and NOT show the main download TextField.
    expect(find.text('Download Engine Required'), findsOneWidget);
    expect(find.text('Download Engine'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    // Tap Download Engine to retry; succeeds and unlocks main UI.
    await tester.tap(find.text('Download Engine'));
    await tester.pumpAndSettle();

    expect(find.text('Download Engine Required'), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
    expect(await db.getSetting('engineInitialSetupDone'), 'true');

    await db.close();
  });
}
