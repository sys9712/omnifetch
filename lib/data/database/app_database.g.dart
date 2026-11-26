// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DownloadTaskRecordsTable extends DownloadTaskRecords
    with TableInfo<$DownloadTaskRecordsTable, DownloadTaskRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadTaskRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbnailUrlMeta = const VerificationMeta(
    'thumbnailUrl',
  );
  @override
  late final GeneratedColumn<String> thumbnailUrl = GeneratedColumn<String>(
    'thumbnail_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formatLabelMeta = const VerificationMeta(
    'formatLabel',
  );
  @override
  late final GeneratedColumn<String> formatLabel = GeneratedColumn<String>(
    'format_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formatIdMeta = const VerificationMeta(
    'formatId',
  );
  @override
  late final GeneratedColumn<String> formatId = GeneratedColumn<String>(
    'format_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _videoContainerMeta = const VerificationMeta(
    'videoContainer',
  );
  @override
  late final GeneratedColumn<String> videoContainer = GeneratedColumn<String>(
    'video_container',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('mp4'),
  );
  static const VerificationMeta _audioFormatMeta = const VerificationMeta(
    'audioFormat',
  );
  @override
  late final GeneratedColumn<String> audioFormat = GeneratedColumn<String>(
    'audio_format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('mp3'),
  );
  static const VerificationMeta _embedThumbnailMeta = const VerificationMeta(
    'embedThumbnail',
  );
  @override
  late final GeneratedColumn<bool> embedThumbnail = GeneratedColumn<bool>(
    'embed_thumbnail',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("embed_thumbnail" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _embedMetadataMeta = const VerificationMeta(
    'embedMetadata',
  );
  @override
  late final GeneratedColumn<bool> embedMetadata = GeneratedColumn<bool>(
    'embed_metadata',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("embed_metadata" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _outputDirMeta = const VerificationMeta(
    'outputDir',
  );
  @override
  late final GeneratedColumn<String> outputDir = GeneratedColumn<String>(
    'output_dir',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outputPathMeta = const VerificationMeta(
    'outputPath',
  );
  @override
  late final GeneratedColumn<String> outputPath = GeneratedColumn<String>(
    'output_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _totalBytesMeta = const VerificationMeta(
    'totalBytes',
  );
  @override
  late final GeneratedColumn<int> totalBytes = GeneratedColumn<int>(
    'total_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorCodeMeta = const VerificationMeta(
    'errorCode',
  );
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>(
    'error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorDetailMeta = const VerificationMeta(
    'errorDetail',
  );
  @override
  late final GeneratedColumn<String> errorDetail = GeneratedColumn<String>(
    'error_detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    url,
    title,
    thumbnailUrl,
    mode,
    formatLabel,
    formatId,
    videoContainer,
    audioFormat,
    embedThumbnail,
    embedMetadata,
    outputDir,
    outputPath,
    status,
    progress,
    totalBytes,
    errorCode,
    errorDetail,
    createdAt,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_task_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadTaskRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('thumbnail_url')) {
      context.handle(
        _thumbnailUrlMeta,
        thumbnailUrl.isAcceptableOrUnknown(
          data['thumbnail_url']!,
          _thumbnailUrlMeta,
        ),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('format_label')) {
      context.handle(
        _formatLabelMeta,
        formatLabel.isAcceptableOrUnknown(
          data['format_label']!,
          _formatLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formatLabelMeta);
    }
    if (data.containsKey('format_id')) {
      context.handle(
        _formatIdMeta,
        formatId.isAcceptableOrUnknown(data['format_id']!, _formatIdMeta),
      );
    }
    if (data.containsKey('video_container')) {
      context.handle(
        _videoContainerMeta,
        videoContainer.isAcceptableOrUnknown(
          data['video_container']!,
          _videoContainerMeta,
        ),
      );
    }
    if (data.containsKey('audio_format')) {
      context.handle(
        _audioFormatMeta,
        audioFormat.isAcceptableOrUnknown(
          data['audio_format']!,
          _audioFormatMeta,
        ),
      );
    }
    if (data.containsKey('embed_thumbnail')) {
      context.handle(
        _embedThumbnailMeta,
        embedThumbnail.isAcceptableOrUnknown(
          data['embed_thumbnail']!,
          _embedThumbnailMeta,
        ),
      );
    }
    if (data.containsKey('embed_metadata')) {
      context.handle(
        _embedMetadataMeta,
        embedMetadata.isAcceptableOrUnknown(
          data['embed_metadata']!,
          _embedMetadataMeta,
        ),
      );
    }
    if (data.containsKey('output_dir')) {
      context.handle(
        _outputDirMeta,
        outputDir.isAcceptableOrUnknown(data['output_dir']!, _outputDirMeta),
      );
    } else if (isInserting) {
      context.missing(_outputDirMeta);
    }
    if (data.containsKey('output_path')) {
      context.handle(
        _outputPathMeta,
        outputPath.isAcceptableOrUnknown(data['output_path']!, _outputPathMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('total_bytes')) {
      context.handle(
        _totalBytesMeta,
        totalBytes.isAcceptableOrUnknown(data['total_bytes']!, _totalBytesMeta),
      );
    }
    if (data.containsKey('error_code')) {
      context.handle(
        _errorCodeMeta,
        errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta),
      );
    }
    if (data.containsKey('error_detail')) {
      context.handle(
        _errorDetailMeta,
        errorDetail.isAcceptableOrUnknown(
          data['error_detail']!,
          _errorDetailMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DownloadTaskRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadTaskRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      thumbnailUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_url'],
      ),
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      formatLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format_label'],
      )!,
      formatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format_id'],
      ),
      videoContainer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_container'],
      )!,
      audioFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_format'],
      )!,
      embedThumbnail: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}embed_thumbnail'],
      )!,
      embedMetadata: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}embed_metadata'],
      )!,
      outputDir: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}output_dir'],
      )!,
      outputPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}output_path'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      totalBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_bytes'],
      ),
      errorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_code'],
      ),
      errorDetail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_detail'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $DownloadTaskRecordsTable createAlias(String alias) {
    return $DownloadTaskRecordsTable(attachedDatabase, alias);
  }
}

class DownloadTaskRecord extends DataClass
    implements Insertable<DownloadTaskRecord> {
  final String id;
  final String url;
  final String title;
  final String? thumbnailUrl;
  final String mode;
  final String formatLabel;
  final String? formatId;
  final String videoContainer;
  final String audioFormat;
  final bool embedThumbnail;
  final bool embedMetadata;
  final String outputDir;
  final String? outputPath;
  final String status;
  final double progress;
  final int? totalBytes;
  final String? errorCode;
  final String? errorDetail;
  final DateTime createdAt;
  final DateTime? completedAt;
  const DownloadTaskRecord({
    required this.id,
    required this.url,
    required this.title,
    this.thumbnailUrl,
    required this.mode,
    required this.formatLabel,
    this.formatId,
    required this.videoContainer,
    required this.audioFormat,
    required this.embedThumbnail,
    required this.embedMetadata,
    required this.outputDir,
    this.outputPath,
    required this.status,
    required this.progress,
    this.totalBytes,
    this.errorCode,
    this.errorDetail,
    required this.createdAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['url'] = Variable<String>(url);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || thumbnailUrl != null) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl);
    }
    map['mode'] = Variable<String>(mode);
    map['format_label'] = Variable<String>(formatLabel);
    if (!nullToAbsent || formatId != null) {
      map['format_id'] = Variable<String>(formatId);
    }
    map['video_container'] = Variable<String>(videoContainer);
    map['audio_format'] = Variable<String>(audioFormat);
    map['embed_thumbnail'] = Variable<bool>(embedThumbnail);
    map['embed_metadata'] = Variable<bool>(embedMetadata);
    map['output_dir'] = Variable<String>(outputDir);
    if (!nullToAbsent || outputPath != null) {
      map['output_path'] = Variable<String>(outputPath);
    }
    map['status'] = Variable<String>(status);
    map['progress'] = Variable<double>(progress);
    if (!nullToAbsent || totalBytes != null) {
      map['total_bytes'] = Variable<int>(totalBytes);
    }
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    if (!nullToAbsent || errorDetail != null) {
      map['error_detail'] = Variable<String>(errorDetail);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  DownloadTaskRecordsCompanion toCompanion(bool nullToAbsent) {
    return DownloadTaskRecordsCompanion(
      id: Value(id),
      url: Value(url),
      title: Value(title),
      thumbnailUrl: thumbnailUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailUrl),
      mode: Value(mode),
      formatLabel: Value(formatLabel),
      formatId: formatId == null && nullToAbsent
          ? const Value.absent()
          : Value(formatId),
      videoContainer: Value(videoContainer),
      audioFormat: Value(audioFormat),
      embedThumbnail: Value(embedThumbnail),
      embedMetadata: Value(embedMetadata),
      outputDir: Value(outputDir),
      outputPath: outputPath == null && nullToAbsent
          ? const Value.absent()
          : Value(outputPath),
      status: Value(status),
      progress: Value(progress),
      totalBytes: totalBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(totalBytes),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
      errorDetail: errorDetail == null && nullToAbsent
          ? const Value.absent()
          : Value(errorDetail),
      createdAt: Value(createdAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory DownloadTaskRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadTaskRecord(
      id: serializer.fromJson<String>(json['id']),
      url: serializer.fromJson<String>(json['url']),
      title: serializer.fromJson<String>(json['title']),
      thumbnailUrl: serializer.fromJson<String?>(json['thumbnailUrl']),
      mode: serializer.fromJson<String>(json['mode']),
      formatLabel: serializer.fromJson<String>(json['formatLabel']),
      formatId: serializer.fromJson<String?>(json['formatId']),
      videoContainer: serializer.fromJson<String>(json['videoContainer']),
      audioFormat: serializer.fromJson<String>(json['audioFormat']),
      embedThumbnail: serializer.fromJson<bool>(json['embedThumbnail']),
      embedMetadata: serializer.fromJson<bool>(json['embedMetadata']),
      outputDir: serializer.fromJson<String>(json['outputDir']),
      outputPath: serializer.fromJson<String?>(json['outputPath']),
      status: serializer.fromJson<String>(json['status']),
      progress: serializer.fromJson<double>(json['progress']),
      totalBytes: serializer.fromJson<int?>(json['totalBytes']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
      errorDetail: serializer.fromJson<String?>(json['errorDetail']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'url': serializer.toJson<String>(url),
      'title': serializer.toJson<String>(title),
      'thumbnailUrl': serializer.toJson<String?>(thumbnailUrl),
      'mode': serializer.toJson<String>(mode),
      'formatLabel': serializer.toJson<String>(formatLabel),
      'formatId': serializer.toJson<String?>(formatId),
      'videoContainer': serializer.toJson<String>(videoContainer),
      'audioFormat': serializer.toJson<String>(audioFormat),
      'embedThumbnail': serializer.toJson<bool>(embedThumbnail),
      'embedMetadata': serializer.toJson<bool>(embedMetadata),
      'outputDir': serializer.toJson<String>(outputDir),
      'outputPath': serializer.toJson<String?>(outputPath),
      'status': serializer.toJson<String>(status),
      'progress': serializer.toJson<double>(progress),
      'totalBytes': serializer.toJson<int?>(totalBytes),
      'errorCode': serializer.toJson<String?>(errorCode),
      'errorDetail': serializer.toJson<String?>(errorDetail),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  DownloadTaskRecord copyWith({
    String? id,
    String? url,
    String? title,
    Value<String?> thumbnailUrl = const Value.absent(),
    String? mode,
    String? formatLabel,
    Value<String?> formatId = const Value.absent(),
    String? videoContainer,
    String? audioFormat,
    bool? embedThumbnail,
    bool? embedMetadata,
    String? outputDir,
    Value<String?> outputPath = const Value.absent(),
    String? status,
    double? progress,
    Value<int?> totalBytes = const Value.absent(),
    Value<String?> errorCode = const Value.absent(),
    Value<String?> errorDetail = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => DownloadTaskRecord(
    id: id ?? this.id,
    url: url ?? this.url,
    title: title ?? this.title,
    thumbnailUrl: thumbnailUrl.present ? thumbnailUrl.value : this.thumbnailUrl,
    mode: mode ?? this.mode,
    formatLabel: formatLabel ?? this.formatLabel,
    formatId: formatId.present ? formatId.value : this.formatId,
    videoContainer: videoContainer ?? this.videoContainer,
    audioFormat: audioFormat ?? this.audioFormat,
    embedThumbnail: embedThumbnail ?? this.embedThumbnail,
    embedMetadata: embedMetadata ?? this.embedMetadata,
    outputDir: outputDir ?? this.outputDir,
    outputPath: outputPath.present ? outputPath.value : this.outputPath,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    totalBytes: totalBytes.present ? totalBytes.value : this.totalBytes,
    errorCode: errorCode.present ? errorCode.value : this.errorCode,
    errorDetail: errorDetail.present ? errorDetail.value : this.errorDetail,
    createdAt: createdAt ?? this.createdAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  DownloadTaskRecord copyWithCompanion(DownloadTaskRecordsCompanion data) {
    return DownloadTaskRecord(
      id: data.id.present ? data.id.value : this.id,
      url: data.url.present ? data.url.value : this.url,
      title: data.title.present ? data.title.value : this.title,
      thumbnailUrl: data.thumbnailUrl.present
          ? data.thumbnailUrl.value
          : this.thumbnailUrl,
      mode: data.mode.present ? data.mode.value : this.mode,
      formatLabel: data.formatLabel.present
          ? data.formatLabel.value
          : this.formatLabel,
      formatId: data.formatId.present ? data.formatId.value : this.formatId,
      videoContainer: data.videoContainer.present
          ? data.videoContainer.value
          : this.videoContainer,
      audioFormat: data.audioFormat.present
          ? data.audioFormat.value
          : this.audioFormat,
      embedThumbnail: data.embedThumbnail.present
          ? data.embedThumbnail.value
          : this.embedThumbnail,
      embedMetadata: data.embedMetadata.present
          ? data.embedMetadata.value
          : this.embedMetadata,
      outputDir: data.outputDir.present ? data.outputDir.value : this.outputDir,
      outputPath: data.outputPath.present
          ? data.outputPath.value
          : this.outputPath,
      status: data.status.present ? data.status.value : this.status,
      progress: data.progress.present ? data.progress.value : this.progress,
      totalBytes: data.totalBytes.present
          ? data.totalBytes.value
          : this.totalBytes,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      errorDetail: data.errorDetail.present
          ? data.errorDetail.value
          : this.errorDetail,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadTaskRecord(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('mode: $mode, ')
          ..write('formatLabel: $formatLabel, ')
          ..write('formatId: $formatId, ')
          ..write('videoContainer: $videoContainer, ')
          ..write('audioFormat: $audioFormat, ')
          ..write('embedThumbnail: $embedThumbnail, ')
          ..write('embedMetadata: $embedMetadata, ')
          ..write('outputDir: $outputDir, ')
          ..write('outputPath: $outputPath, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('totalBytes: $totalBytes, ')
          ..write('errorCode: $errorCode, ')
          ..write('errorDetail: $errorDetail, ')
          ..write('createdAt: $createdAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    url,
    title,
    thumbnailUrl,
    mode,
    formatLabel,
    formatId,
    videoContainer,
    audioFormat,
    embedThumbnail,
    embedMetadata,
    outputDir,
    outputPath,
    status,
    progress,
    totalBytes,
    errorCode,
    errorDetail,
    createdAt,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadTaskRecord &&
          other.id == this.id &&
          other.url == this.url &&
          other.title == this.title &&
          other.thumbnailUrl == this.thumbnailUrl &&
          other.mode == this.mode &&
          other.formatLabel == this.formatLabel &&
          other.formatId == this.formatId &&
          other.videoContainer == this.videoContainer &&
          other.audioFormat == this.audioFormat &&
          other.embedThumbnail == this.embedThumbnail &&
          other.embedMetadata == this.embedMetadata &&
          other.outputDir == this.outputDir &&
          other.outputPath == this.outputPath &&
          other.status == this.status &&
          other.progress == this.progress &&
          other.totalBytes == this.totalBytes &&
          other.errorCode == this.errorCode &&
          other.errorDetail == this.errorDetail &&
          other.createdAt == this.createdAt &&
          other.completedAt == this.completedAt);
}

class DownloadTaskRecordsCompanion extends UpdateCompanion<DownloadTaskRecord> {
  final Value<String> id;
  final Value<String> url;
  final Value<String> title;
  final Value<String?> thumbnailUrl;
  final Value<String> mode;
  final Value<String> formatLabel;
  final Value<String?> formatId;
  final Value<String> videoContainer;
  final Value<String> audioFormat;
  final Value<bool> embedThumbnail;
  final Value<bool> embedMetadata;
  final Value<String> outputDir;
  final Value<String?> outputPath;
  final Value<String> status;
  final Value<double> progress;
  final Value<int?> totalBytes;
  final Value<String?> errorCode;
  final Value<String?> errorDetail;
  final Value<DateTime> createdAt;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const DownloadTaskRecordsCompanion({
    this.id = const Value.absent(),
    this.url = const Value.absent(),
    this.title = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.mode = const Value.absent(),
    this.formatLabel = const Value.absent(),
    this.formatId = const Value.absent(),
    this.videoContainer = const Value.absent(),
    this.audioFormat = const Value.absent(),
    this.embedThumbnail = const Value.absent(),
    this.embedMetadata = const Value.absent(),
    this.outputDir = const Value.absent(),
    this.outputPath = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.totalBytes = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.errorDetail = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadTaskRecordsCompanion.insert({
    required String id,
    required String url,
    required String title,
    this.thumbnailUrl = const Value.absent(),
    required String mode,
    required String formatLabel,
    this.formatId = const Value.absent(),
    this.videoContainer = const Value.absent(),
    this.audioFormat = const Value.absent(),
    this.embedThumbnail = const Value.absent(),
    this.embedMetadata = const Value.absent(),
    required String outputDir,
    this.outputPath = const Value.absent(),
    required String status,
    this.progress = const Value.absent(),
    this.totalBytes = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.errorDetail = const Value.absent(),
    required DateTime createdAt,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       url = Value(url),
       title = Value(title),
       mode = Value(mode),
       formatLabel = Value(formatLabel),
       outputDir = Value(outputDir),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<DownloadTaskRecord> custom({
    Expression<String>? id,
    Expression<String>? url,
    Expression<String>? title,
    Expression<String>? thumbnailUrl,
    Expression<String>? mode,
    Expression<String>? formatLabel,
    Expression<String>? formatId,
    Expression<String>? videoContainer,
    Expression<String>? audioFormat,
    Expression<bool>? embedThumbnail,
    Expression<bool>? embedMetadata,
    Expression<String>? outputDir,
    Expression<String>? outputPath,
    Expression<String>? status,
    Expression<double>? progress,
    Expression<int>? totalBytes,
    Expression<String>? errorCode,
    Expression<String>? errorDetail,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (url != null) 'url': url,
      if (title != null) 'title': title,
      if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
      if (mode != null) 'mode': mode,
      if (formatLabel != null) 'format_label': formatLabel,
      if (formatId != null) 'format_id': formatId,
      if (videoContainer != null) 'video_container': videoContainer,
      if (audioFormat != null) 'audio_format': audioFormat,
      if (embedThumbnail != null) 'embed_thumbnail': embedThumbnail,
      if (embedMetadata != null) 'embed_metadata': embedMetadata,
      if (outputDir != null) 'output_dir': outputDir,
      if (outputPath != null) 'output_path': outputPath,
      if (status != null) 'status': status,
      if (progress != null) 'progress': progress,
      if (totalBytes != null) 'total_bytes': totalBytes,
      if (errorCode != null) 'error_code': errorCode,
      if (errorDetail != null) 'error_detail': errorDetail,
      if (createdAt != null) 'created_at': createdAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadTaskRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? url,
    Value<String>? title,
    Value<String?>? thumbnailUrl,
    Value<String>? mode,
    Value<String>? formatLabel,
    Value<String?>? formatId,
    Value<String>? videoContainer,
    Value<String>? audioFormat,
    Value<bool>? embedThumbnail,
    Value<bool>? embedMetadata,
    Value<String>? outputDir,
    Value<String?>? outputPath,
    Value<String>? status,
    Value<double>? progress,
    Value<int?>? totalBytes,
    Value<String?>? errorCode,
    Value<String?>? errorDetail,
    Value<DateTime>? createdAt,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return DownloadTaskRecordsCompanion(
      id: id ?? this.id,
      url: url ?? this.url,
      title: title ?? this.title,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      mode: mode ?? this.mode,
      formatLabel: formatLabel ?? this.formatLabel,
      formatId: formatId ?? this.formatId,
      videoContainer: videoContainer ?? this.videoContainer,
      audioFormat: audioFormat ?? this.audioFormat,
      embedThumbnail: embedThumbnail ?? this.embedThumbnail,
      embedMetadata: embedMetadata ?? this.embedMetadata,
      outputDir: outputDir ?? this.outputDir,
      outputPath: outputPath ?? this.outputPath,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      totalBytes: totalBytes ?? this.totalBytes,
      errorCode: errorCode ?? this.errorCode,
      errorDetail: errorDetail ?? this.errorDetail,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (thumbnailUrl.present) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (formatLabel.present) {
      map['format_label'] = Variable<String>(formatLabel.value);
    }
    if (formatId.present) {
      map['format_id'] = Variable<String>(formatId.value);
    }
    if (videoContainer.present) {
      map['video_container'] = Variable<String>(videoContainer.value);
    }
    if (audioFormat.present) {
      map['audio_format'] = Variable<String>(audioFormat.value);
    }
    if (embedThumbnail.present) {
      map['embed_thumbnail'] = Variable<bool>(embedThumbnail.value);
    }
    if (embedMetadata.present) {
      map['embed_metadata'] = Variable<bool>(embedMetadata.value);
    }
    if (outputDir.present) {
      map['output_dir'] = Variable<String>(outputDir.value);
    }
    if (outputPath.present) {
      map['output_path'] = Variable<String>(outputPath.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (totalBytes.present) {
      map['total_bytes'] = Variable<int>(totalBytes.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    if (errorDetail.present) {
      map['error_detail'] = Variable<String>(errorDetail.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadTaskRecordsCompanion(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('mode: $mode, ')
          ..write('formatLabel: $formatLabel, ')
          ..write('formatId: $formatId, ')
          ..write('videoContainer: $videoContainer, ')
          ..write('audioFormat: $audioFormat, ')
          ..write('embedThumbnail: $embedThumbnail, ')
          ..write('embedMetadata: $embedMetadata, ')
          ..write('outputDir: $outputDir, ')
          ..write('outputPath: $outputPath, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('totalBytes: $totalBytes, ')
          ..write('errorCode: $errorCode, ')
          ..write('errorDetail: $errorDetail, ')
          ..write('createdAt: $createdAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsRecordsTable extends AppSettingsRecords
    with TableInfo<$AppSettingsRecordsTable, AppSettingsRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingsRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRecord(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsRecordsTable createAlias(String alias) {
    return $AppSettingsRecordsTable(attachedDatabase, alias);
  }
}

class AppSettingsRecord extends DataClass
    implements Insertable<AppSettingsRecord> {
  final String key;
  final String value;
  const AppSettingsRecord({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsRecordsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsRecordsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingsRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRecord(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSettingsRecord copyWith({String? key, String? value}) =>
      AppSettingsRecord(key: key ?? this.key, value: value ?? this.value);
  AppSettingsRecord copyWithCompanion(AppSettingsRecordsCompanion data) {
    return AppSettingsRecord(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRecord(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRecord &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsRecordsCompanion extends UpdateCompanion<AppSettingsRecord> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsRecordsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsRecordsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingsRecord> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsRecordsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsRecordsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRecordsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DownloadTaskRecordsTable downloadTaskRecords =
      $DownloadTaskRecordsTable(this);
  late final $AppSettingsRecordsTable appSettingsRecords =
      $AppSettingsRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    downloadTaskRecords,
    appSettingsRecords,
  ];
}

typedef $$DownloadTaskRecordsTableCreateCompanionBuilder =
    DownloadTaskRecordsCompanion Function({
      required String id,
      required String url,
      required String title,
      Value<String?> thumbnailUrl,
      required String mode,
      required String formatLabel,
      Value<String?> formatId,
      Value<String> videoContainer,
      Value<String> audioFormat,
      Value<bool> embedThumbnail,
      Value<bool> embedMetadata,
      required String outputDir,
      Value<String?> outputPath,
      required String status,
      Value<double> progress,
      Value<int?> totalBytes,
      Value<String?> errorCode,
      Value<String?> errorDetail,
      required DateTime createdAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$DownloadTaskRecordsTableUpdateCompanionBuilder =
    DownloadTaskRecordsCompanion Function({
      Value<String> id,
      Value<String> url,
      Value<String> title,
      Value<String?> thumbnailUrl,
      Value<String> mode,
      Value<String> formatLabel,
      Value<String?> formatId,
      Value<String> videoContainer,
      Value<String> audioFormat,
      Value<bool> embedThumbnail,
      Value<bool> embedMetadata,
      Value<String> outputDir,
      Value<String?> outputPath,
      Value<String> status,
      Value<double> progress,
      Value<int?> totalBytes,
      Value<String?> errorCode,
      Value<String?> errorDetail,
      Value<DateTime> createdAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

class $$DownloadTaskRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadTaskRecordsTable> {
  $$DownloadTaskRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formatLabel => $composableBuilder(
    column: $table.formatLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formatId => $composableBuilder(
    column: $table.formatId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoContainer => $composableBuilder(
    column: $table.videoContainer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioFormat => $composableBuilder(
    column: $table.audioFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get embedThumbnail => $composableBuilder(
    column: $table.embedThumbnail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get embedMetadata => $composableBuilder(
    column: $table.embedMetadata,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outputDir => $composableBuilder(
    column: $table.outputDir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outputPath => $composableBuilder(
    column: $table.outputPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorDetail => $composableBuilder(
    column: $table.errorDetail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadTaskRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadTaskRecordsTable> {
  $$DownloadTaskRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formatLabel => $composableBuilder(
    column: $table.formatLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formatId => $composableBuilder(
    column: $table.formatId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoContainer => $composableBuilder(
    column: $table.videoContainer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioFormat => $composableBuilder(
    column: $table.audioFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get embedThumbnail => $composableBuilder(
    column: $table.embedThumbnail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get embedMetadata => $composableBuilder(
    column: $table.embedMetadata,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outputDir => $composableBuilder(
    column: $table.outputDir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outputPath => $composableBuilder(
    column: $table.outputPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorDetail => $composableBuilder(
    column: $table.errorDetail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadTaskRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadTaskRecordsTable> {
  $$DownloadTaskRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get formatLabel => $composableBuilder(
    column: $table.formatLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formatId =>
      $composableBuilder(column: $table.formatId, builder: (column) => column);

  GeneratedColumn<String> get videoContainer => $composableBuilder(
    column: $table.videoContainer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioFormat => $composableBuilder(
    column: $table.audioFormat,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get embedThumbnail => $composableBuilder(
    column: $table.embedThumbnail,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get embedMetadata => $composableBuilder(
    column: $table.embedMetadata,
    builder: (column) => column,
  );

  GeneratedColumn<String> get outputDir =>
      $composableBuilder(column: $table.outputDir, builder: (column) => column);

  GeneratedColumn<String> get outputPath => $composableBuilder(
    column: $table.outputPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorCode =>
      $composableBuilder(column: $table.errorCode, builder: (column) => column);

  GeneratedColumn<String> get errorDetail => $composableBuilder(
    column: $table.errorDetail,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$DownloadTaskRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadTaskRecordsTable,
          DownloadTaskRecord,
          $$DownloadTaskRecordsTableFilterComposer,
          $$DownloadTaskRecordsTableOrderingComposer,
          $$DownloadTaskRecordsTableAnnotationComposer,
          $$DownloadTaskRecordsTableCreateCompanionBuilder,
          $$DownloadTaskRecordsTableUpdateCompanionBuilder,
          (
            DownloadTaskRecord,
            BaseReferences<
              _$AppDatabase,
              $DownloadTaskRecordsTable,
              DownloadTaskRecord
            >,
          ),
          DownloadTaskRecord,
          PrefetchHooks Function()
        > {
  $$DownloadTaskRecordsTableTableManager(
    _$AppDatabase db,
    $DownloadTaskRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadTaskRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadTaskRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DownloadTaskRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> thumbnailUrl = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> formatLabel = const Value.absent(),
                Value<String?> formatId = const Value.absent(),
                Value<String> videoContainer = const Value.absent(),
                Value<String> audioFormat = const Value.absent(),
                Value<bool> embedThumbnail = const Value.absent(),
                Value<bool> embedMetadata = const Value.absent(),
                Value<String> outputDir = const Value.absent(),
                Value<String?> outputPath = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int?> totalBytes = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<String?> errorDetail = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadTaskRecordsCompanion(
                id: id,
                url: url,
                title: title,
                thumbnailUrl: thumbnailUrl,
                mode: mode,
                formatLabel: formatLabel,
                formatId: formatId,
                videoContainer: videoContainer,
                audioFormat: audioFormat,
                embedThumbnail: embedThumbnail,
                embedMetadata: embedMetadata,
                outputDir: outputDir,
                outputPath: outputPath,
                status: status,
                progress: progress,
                totalBytes: totalBytes,
                errorCode: errorCode,
                errorDetail: errorDetail,
                createdAt: createdAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String url,
                required String title,
                Value<String?> thumbnailUrl = const Value.absent(),
                required String mode,
                required String formatLabel,
                Value<String?> formatId = const Value.absent(),
                Value<String> videoContainer = const Value.absent(),
                Value<String> audioFormat = const Value.absent(),
                Value<bool> embedThumbnail = const Value.absent(),
                Value<bool> embedMetadata = const Value.absent(),
                required String outputDir,
                Value<String?> outputPath = const Value.absent(),
                required String status,
                Value<double> progress = const Value.absent(),
                Value<int?> totalBytes = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<String?> errorDetail = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadTaskRecordsCompanion.insert(
                id: id,
                url: url,
                title: title,
                thumbnailUrl: thumbnailUrl,
                mode: mode,
                formatLabel: formatLabel,
                formatId: formatId,
                videoContainer: videoContainer,
                audioFormat: audioFormat,
                embedThumbnail: embedThumbnail,
                embedMetadata: embedMetadata,
                outputDir: outputDir,
                outputPath: outputPath,
                status: status,
                progress: progress,
                totalBytes: totalBytes,
                errorCode: errorCode,
                errorDetail: errorDetail,
                createdAt: createdAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadTaskRecordsTable, DownloadTaskRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $DownloadTaskRecordsTable,
                    DownloadTaskRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadTaskRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadTaskRecordsTable,
      DownloadTaskRecord,
      $$DownloadTaskRecordsTableFilterComposer,
      $$DownloadTaskRecordsTableOrderingComposer,
      $$DownloadTaskRecordsTableAnnotationComposer,
      $$DownloadTaskRecordsTableCreateCompanionBuilder,
      $$DownloadTaskRecordsTableUpdateCompanionBuilder,
      (
        DownloadTaskRecord,
        BaseReferences<
          _$AppDatabase,
          $DownloadTaskRecordsTable,
          DownloadTaskRecord
        >,
      ),
      DownloadTaskRecord,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsRecordsTableCreateCompanionBuilder =
    AppSettingsRecordsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsRecordsTableUpdateCompanionBuilder =
    AppSettingsRecordsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsRecordsTable> {
  $$AppSettingsRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsRecordsTable> {
  $$AppSettingsRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsRecordsTable> {
  $$AppSettingsRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsRecordsTable,
          AppSettingsRecord,
          $$AppSettingsRecordsTableFilterComposer,
          $$AppSettingsRecordsTableOrderingComposer,
          $$AppSettingsRecordsTableAnnotationComposer,
          $$AppSettingsRecordsTableCreateCompanionBuilder,
          $$AppSettingsRecordsTableUpdateCompanionBuilder,
          (
            AppSettingsRecord,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsRecordsTable,
              AppSettingsRecord
            >,
          ),
          AppSettingsRecord,
          PrefetchHooks Function()
        > {
  $$AppSettingsRecordsTableTableManager(
    _$AppDatabase db,
    $AppSettingsRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsRecordsCompanion(
                key: key,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsRecordsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsRecordsTable, AppSettingsRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsRecordsTable,
                    AppSettingsRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsRecordsTable,
      AppSettingsRecord,
      $$AppSettingsRecordsTableFilterComposer,
      $$AppSettingsRecordsTableOrderingComposer,
      $$AppSettingsRecordsTableAnnotationComposer,
      $$AppSettingsRecordsTableCreateCompanionBuilder,
      $$AppSettingsRecordsTableUpdateCompanionBuilder,
      (
        AppSettingsRecord,
        BaseReferences<
          _$AppDatabase,
          $AppSettingsRecordsTable,
          AppSettingsRecord
        >,
      ),
      AppSettingsRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DownloadTaskRecordsTableTableManager get downloadTaskRecords =>
      $$DownloadTaskRecordsTableTableManager(_db, _db.downloadTaskRecords);
  $$AppSettingsRecordsTableTableManager get appSettingsRecords =>
      $$AppSettingsRecordsTableTableManager(_db, _db.appSettingsRecords);
}
