import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/download_task.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Persisted download tasks & history table.
class DownloadTaskRecords extends Table {
  TextColumn get id => text()();
  TextColumn get url => text()();
  TextColumn get title => text()();
  TextColumn get thumbnailUrl => text().nullable()();
  TextColumn get mode => text()();
  TextColumn get formatLabel => text()();
  TextColumn get formatId => text().nullable()();
  TextColumn get videoContainer => text().withDefault(const Constant('mp4'))();
  TextColumn get audioFormat => text().withDefault(const Constant('mp3'))();
  BoolColumn get embedThumbnail => boolean().withDefault(const Constant(true))();
  BoolColumn get embedMetadata => boolean().withDefault(const Constant(true))();
  TextColumn get outputDir => text()();
  TextColumn get outputPath => text().nullable()();
  TextColumn get status => text()();
  RealColumn get progress => real().withDefault(const Constant(0.0))();
  IntColumn get totalBytes => integer().nullable()();
  TextColumn get errorCode => text().nullable()();
  TextColumn get errorDetail => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Key-value table for user preferences.
class AppSettingsRecords extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [DownloadTaskRecords, AppSettingsRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  Future<List<DownloadTask>> getAllTasks() async {
    final rows = await (select(downloadTaskRecords)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    return rows.map(_rowToTask).toList();
  }

  Future<void> upsertTask(DownloadTask task) async {
    await into(downloadTaskRecords).insertOnConflictUpdate(
      DownloadTaskRecordsCompanion(
        id: Value(task.id),
        url: Value(task.url),
        title: Value(task.title),
        thumbnailUrl: Value(task.thumbnailUrl),
        mode: Value(task.mode.name),
        formatLabel: Value(task.formatLabel),
        formatId: Value(task.formatId),
        videoContainer: Value(task.videoContainer.name),
        audioFormat: Value(task.audioFormat.name),
        embedThumbnail: Value(task.embedThumbnail),
        embedMetadata: Value(task.embedMetadata),
        outputDir: Value(task.outputDir),
        outputPath: Value(task.outputPath),
        status: Value(task.status.name),
        progress: Value(task.progress),
        totalBytes: Value(task.totalBytes),
        errorCode: Value(task.errorCode?.name),
        errorDetail: Value(task.errorDetail),
        createdAt: Value(task.createdAt),
        completedAt: Value(task.completedAt),
      ),
    );
  }

  Future<void> deleteTask(String id) async {
    await (delete(downloadTaskRecords)..where((t) => t.id.equals(id))).go();
  }

  Future<String?> getSetting(String key) async {
    final row = await (select(appSettingsRecords)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) async {
    await into(appSettingsRecords).insertOnConflictUpdate(
      AppSettingsRecordsCompanion(
        key: Value(key),
        value: Value(value),
      ),
    );
  }

  DownloadTask _rowToTask(DownloadTaskRecord row) {
    final rawStatus = DownloadTaskStatus.values.firstWhere(
      (e) => e.name == row.status,
      orElse: () => DownloadTaskStatus.paused,
    );
    // Any task that was mid-download when the app closed is restored as paused so user can resume.
    final normalizedStatus = (rawStatus == DownloadTaskStatus.downloading ||
            rawStatus == DownloadTaskStatus.fetching ||
            rawStatus == DownloadTaskStatus.postProcessing ||
            rawStatus == DownloadTaskStatus.queued)
        ? DownloadTaskStatus.paused
        : rawStatus;

    return DownloadTask(
      id: row.id,
      url: row.url,
      title: row.title,
      thumbnailUrl: row.thumbnailUrl,
      mode: DownloadMode.values.firstWhere(
        (e) => e.name == row.mode,
        orElse: () => DownloadMode.video,
      ),
      formatLabel: row.formatLabel,
      formatId: row.formatId,
      videoContainer: VideoContainer.values.firstWhere(
        (e) => e.name == row.videoContainer,
        orElse: () => VideoContainer.mp4,
      ),
      audioFormat: AudioFormat.values.firstWhere(
        (e) => e.name == row.audioFormat,
        orElse: () => AudioFormat.mp3,
      ),
      embedThumbnail: row.embedThumbnail,
      embedMetadata: row.embedMetadata,
      outputDir: row.outputDir,
      outputPath: row.outputPath,
      status: normalizedStatus,
      progress: row.progress,
      totalBytes: row.totalBytes,
      errorCode: row.errorCode == null
          ? null
          : AppErrorCode.values.firstWhere(
              (e) => e.name == row.errorCode,
              orElse: () => AppErrorCode.unknown,
            ),
      errorDetail: row.errorDetail,
      createdAt: row.createdAt,
      completedAt: row.completedAt,
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'omnifetch.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
