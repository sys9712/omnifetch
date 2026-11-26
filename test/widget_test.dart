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
  testWidgets('renders OmniFetch shell and analyzes a playlist URL', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final engine = FakeDownloaderEngine();

    when(() => engine.initialize()).thenAnswer((_) async {});
    when(() => engine.getEngineVersion()).thenAnswer((_) async => '2026.11.01');
    when(() => engine.fetchMetadata(any())).thenAnswer(
      (_) async => const MediaInfo(
        id: 'pl-1',
        url: 'https://youtube.com/playlist?list=PL123',
        title: 'Demo Playlist',
        isPlaylist: true,
        entries: [
          PlaylistEntry(
            id: 'v1',
            url: 'https://youtube.com/watch?v=v1',
            title: 'Track One',
            durationSeconds: 185,
          ),
          PlaylistEntry(
            id: 'v2',
            url: 'https://youtube.com/watch?v=v2',
            title: 'Track Two',
            durationSeconds: 240,
          ),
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

    expect(find.byType(TextField), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'https://youtube.com/playlist?list=PL123',
    );
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    expect(find.text('Demo Playlist'), findsOneWidget);
    expect(find.text('Track One'), findsOneWidget);
    expect(find.text('Track Two'), findsOneWidget);

    await db.close();
  });
}
