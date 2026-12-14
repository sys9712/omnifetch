import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/l10n/app_localizations.dart';
import 'package:omnifetch/state/debug_log_service.dart';
import 'package:omnifetch/state/providers.dart';
import 'package:omnifetch/ui/theme/app_tokens.dart';
import 'package:omnifetch/ui/widgets/ambient_backdrop.dart';
import 'package:omnifetch/ui/widgets/stream_table.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key, this.onNavigateToQueue});

  final VoidCallback? onNavigateToQueue;

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final _urlController = TextEditingController();
  final _batchController = TextEditingController();
  final _clipStartController = TextEditingController();
  final _clipEndController = TextEditingController();

  bool _isBatchMode = false;
  bool _isAnalyzing = false;
  MediaInfo? _mediaInfo;
  AppErrorCode? _errorCode;
  String? _errorDetail;

  DownloadMode _mode = DownloadMode.video;
  bool _h264Only = false;
  String? _selectedVideoFormatId;
  String? _selectedAudioFormatId;
  AudioDownloadStrategy _audioStrategy = AudioDownloadStrategy.transcode;
  int _selectedAudioBitrate = 192;
  VideoContainer? _videoContainer;
  AudioFormat? _audioFormat;
  FilenameTemplate? _filenameTemplate;
  bool _embedThumbnail = true;
  bool _embedMetadata = true;
  final Set<String> _selectedSubLangs = {};
  bool _embedSubtitles = false;
  final Set<String> _selectedPlaylistIds = {};

  @override
  void dispose() {
    _urlController.dispose();
    _batchController.dispose();
    _clipStartController.dispose();
    _clipEndController.dispose();
    super.dispose();
  }

  List<String> _extractBatchUrls() {
    final regex = RegExp(r'https?://[^\s]+', caseSensitive: false);
    final seen = <String>{};
    final urls = <String>[];
    for (final match in regex.allMatches(_batchController.text)) {
      final url = match.group(0)!.trim();
      if (seen.add(url)) {
        urls.add(url);
      }
    }
    return urls;
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) return;
    if (_isBatchMode) {
      final current = _batchController.text.trim();
      _batchController.text = current.isEmpty ? text : '$current\n$text';
    } else {
      _urlController.text = text;
    }
    setState(() {});
  }

  Future<void> _analyzeUrl([String? overrideUrl]) async {
    final raw = (overrideUrl ?? _urlController.text).trim();
    if (overrideUrl != null) {
      _isBatchMode = false;
      _urlController.text = raw;
    }

    final uri = Uri.tryParse(raw);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      setState(() {
        _errorCode = AppErrorCode.invalidUrl;
        _errorDetail = null;
        _mediaInfo = null;
      });
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _errorCode = null;
      _errorDetail = null;
      _mediaInfo = null;
    });

    try {
      final settings = ref.read(settingsProvider);
      final engine = ref.read(downloaderEngineProvider);
      final info = await engine.fetchMetadata(
        raw,
        cookiesFile: settings.effectiveCookiesFile,
        proxyUrl: settings.effectiveProxyUrl,
      );
      if (!mounted) return;
      setState(() {
        _mediaInfo = info;
        _selectedVideoFormatId = null;
        _selectedAudioFormatId =
            info.audioFormats.isNotEmpty ? info.audioFormats.first.formatId : null;
        _videoContainer ??= settings.defaultVideoContainer;
        _audioFormat ??= settings.defaultAudioFormat;
        _filenameTemplate ??= settings.filenameTemplate;
        _selectedSubLangs.clear();
        _clipStartController.clear();
        _clipEndController.clear();
        _selectedPlaylistIds
          ..clear()
          ..addAll(info.entries.map((e) => e.id));
      });
    } on EngineException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorCode = e.code;
        _errorDetail = e.rawMessage;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorCode = ErrorMapper.classify(e.toString());
        _errorDetail = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  Future<void> _enqueueQuickPreset(DownloadMode mode) async {
    final info = _mediaInfo;
    if (info == null) return;
    final settings = ref.read(settingsProvider);
    final tpl = _filenameTemplate ?? settings.filenameTemplate;
    final req = DownloadRequest(
      url: info.url,
      title: info.title,
      thumbnailUrl: info.thumbnailUrl,
      mode: mode,
      outputDir: settings.downloadDir,
      videoContainer: VideoContainer.mp4,
      audioStrategy: AudioDownloadStrategy.transcode,
      audioFormat: AudioFormat.mp3,
      audioBitrateKbps: 320,
      embedThumbnail: true,
      embedMetadata: true,
      filenameTemplate: tpl,
      cookiesFile: settings.effectiveCookiesFile,
      proxyUrl: settings.effectiveProxyUrl,
    );
    await _submitRequests([req]);
  }

  Future<void> _enqueueBatchUrls() async {
    final urls = _extractBatchUrls();
    if (urls.isEmpty) return;
    final settings = ref.read(settingsProvider);
    final container = _videoContainer ?? settings.defaultVideoContainer;
    final audioFmt = _audioFormat ?? settings.defaultAudioFormat;
    final tpl = _filenameTemplate ?? settings.filenameTemplate;

    final requests = urls
        .map(
          (u) => DownloadRequest(
            url: u,
            title: u,
            mode: _mode,
            outputDir: settings.downloadDir,
            videoContainer: container,
            audioStrategy: AudioDownloadStrategy.transcode,
            audioFormat: audioFmt,
            audioBitrateKbps: _selectedAudioBitrate,
            embedThumbnail: _embedThumbnail,
            embedMetadata: _embedMetadata,
            filenameTemplate: tpl,
            cookiesFile: settings.effectiveCookiesFile,
            proxyUrl: settings.effectiveProxyUrl,
          ),
        )
        .toList();

    await _submitRequests(requests);
    _batchController.clear();
    setState(() {});
  }

  Future<void> _enqueueCurrentSelection() async {
    final info = _mediaInfo;
    if (info == null) return;
    final settings = ref.read(settingsProvider);
    final container = _videoContainer ?? settings.defaultVideoContainer;
    final audioFmt = _audioFormat ?? settings.defaultAudioFormat;
    final tpl = _filenameTemplate ?? settings.filenameTemplate;
    final clipStart = _clipStartController.text.trim();
    final clipEnd = _clipEndController.text.trim();

    final requests = <DownloadRequest>[];
    if (info.isPlaylist && info.entries.isNotEmpty) {
      for (final entry in info.entries) {
        if (!_selectedPlaylistIds.contains(entry.id)) continue;
        requests.add(
          DownloadRequest(
            url: entry.url,
            title: entry.title,
            thumbnailUrl: entry.thumbnailUrl ?? info.thumbnailUrl,
            mode: _mode,
            outputDir: settings.downloadDir,
            videoContainer: container,
            audioStrategy: _audioStrategy,
            audioFormat: audioFmt,
            audioBitrateKbps: _selectedAudioBitrate,
            embedThumbnail: _embedThumbnail,
            embedMetadata: _embedMetadata,
            subtitleLangs: _selectedSubLangs.toList(),
            embedSubtitles: _embedSubtitles,
            filenameTemplate: tpl,
            cookiesFile: settings.effectiveCookiesFile,
            proxyUrl: settings.effectiveProxyUrl,
          ),
        );
      }
    } else {
      FormatOption? selectedVideo;
      if (_mode == DownloadMode.video && _selectedVideoFormatId != null) {
        for (final f in info.videoFormats) {
          if (f.formatId == _selectedVideoFormatId) {
            selectedVideo = f;
            break;
          }
        }
      }
      final hasDirectUrl =
          selectedVideo?.directUrl != null && selectedVideo!.directUrl!.isNotEmpty;
      final isDirectMedia =
          hasDirectUrl ||
          (info.videoFormats.isNotEmpty &&
              info.videoFormats.first.directUrl != null);

      requests.add(
        DownloadRequest(
          url: hasDirectUrl ? selectedVideo.directUrl! : info.url,
          title: info.title,
          thumbnailUrl: info.thumbnailUrl,
          mode: _mode,
          outputDir: settings.downloadDir,
          formatId:
              (_mode == DownloadMode.video && !isDirectMedia) ? _selectedVideoFormatId : null,
          audioFormatId: isDirectMedia ? null : _selectedAudioFormatId,
          audioStrategy: _audioStrategy,
          audioBitrateKbps: _selectedAudioBitrate,
          videoContainer: container,
          audioFormat: audioFmt,
          embedThumbnail: _embedThumbnail,
          embedMetadata: _embedMetadata,
          subtitleLangs: _selectedSubLangs.toList(),
          embedSubtitles: _embedSubtitles,
          clipStart: clipStart.isEmpty ? null : clipStart,
          clipEnd: clipEnd.isEmpty ? null : clipEnd,
          filenameTemplate: tpl,
          cookiesFile: settings.effectiveCookiesFile,
          proxyUrl: settings.effectiveProxyUrl,
        ),
      );
    }

    await _submitRequests(requests);
  }

  Future<void> _submitRequests(List<DownloadRequest> requests) async {
    if (requests.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    await ref.read(downloadQueueProvider.notifier).enqueueAll(requests);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          requests.length == 1
              ? l10n.taskAdded
              : l10n.tasksAdded(requests.length),
        ),
        action: widget.onNavigateToQueue != null
            ? SnackBarAction(
                label: l10n.navQueue,
                onPressed: widget.onNavigateToQueue!,
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    ref.listen<String?>(pendingAnalyzeUrlProvider, (_, next) {
      if (next != null && next.isNotEmpty) {
        ref.read(pendingAnalyzeUrlProvider.notifier).state = null;
        _analyzeUrl(next);
      }
    });

    final container = _videoContainer ?? settings.defaultVideoContainer;
    final audioFmt = _audioFormat ?? settings.defaultAudioFormat;
    final tpl = _filenameTemplate ?? settings.filenameTemplate;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppMaxWidths.workspace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildInputCard(context, l10n, theme, container, audioFmt),
              if (_errorCode != null) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: theme.colorScheme.onErrorContainer,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                ErrorMapper.localizedMessage(
                                  l10n,
                                  _errorCode!,
                                  detail: _errorDetail,
                                ),
                                style: TextStyle(
                                  color: theme.colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (settings.debugMode &&
                            _errorDetail != null &&
                            _errorDetail!.trim().isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface
                                  .withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: SelectableText(
                              _errorDetail!.trim(),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onErrorContainer,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor:
                                    theme.colorScheme.onErrorContainer,
                              ),
                              onPressed: () async {
                                final logs = await DebugLogService.instance
                                    .readRecentLogs();
                                final text = logs.trim().isNotEmpty
                                    ? logs
                                    : _errorDetail!.trim();
                                await Clipboard.setData(
                                  ClipboardData(text: text),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l10n.debugLogCopied)),
                                );
                              },
                              icon: const Icon(Icons.copy, size: 16),
                              label: Text(l10n.debugViewLog),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              if (!_isBatchMode && _mediaInfo != null) ...[
                const SizedBox(height: AppSpacing.lg),
                _buildMediaResultWorkspace(
                  context,
                  l10n,
                  _mediaInfo!,
                  container,
                  audioFmt,
                  tpl,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    VideoContainer container,
    AudioFormat audioFmt,
  ) {
    final batchUrls = _isBatchMode ? _extractBatchUrls() : const <String>[];
    return OmniCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: false,
                        icon: const Icon(Icons.link, size: 16),
                        label: Text(
                          l10n.singleMode,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ButtonSegment(
                        value: true,
                        icon: const Icon(Icons.playlist_add, size: 16),
                        label: Text(
                          l10n.batchMode,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    selected: {_isBatchMode},
                    onSelectionChanged: (s) =>
                        setState(() => _isBatchMode = s.first),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: l10n.paste,
                  icon: const Icon(Icons.content_paste),
                  onPressed: _pasteFromClipboard,
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (!_isBatchMode) ...[
              TextField(
                controller: _urlController,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _analyzeUrl(),
                decoration: InputDecoration(
                  hintText: l10n.urlHint,
                  prefixIcon: const Icon(Icons.link),
                  border: const OutlineInputBorder(),
                  isDense: true,
                  suffixIcon: _urlController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _urlController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _isAnalyzing ? null : () => _analyzeUrl(),
                icon: _isAnalyzing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
                label: Text(_isAnalyzing ? l10n.analyzing : l10n.analyze),
              ),
            ] else ...[
              TextField(
                controller: _batchController,
                maxLines: 5,
                minLines: 3,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  hintText: l10n.batchUrlHint,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<DownloadMode>(
                    segments: [
                      ButtonSegment(
                        value: DownloadMode.video,
                        icon: const Icon(Icons.videocam_outlined, size: 16),
                        label: Text(l10n.modeVideo),
                      ),
                      ButtonSegment(
                        value: DownloadMode.audio,
                        icon: const Icon(Icons.music_note_outlined, size: 16),
                        label: Text(l10n.modeAudio),
                      ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (s) => setState(() => _mode = s.first),
                  ),
                  FilledButton.icon(
                    onPressed: batchUrls.isEmpty ? null : _enqueueBatchUrls,
                    icon: const Icon(Icons.download),
                    label: Text(l10n.batchAddAll(batchUrls.length)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMediaResultWorkspace(
    BuildContext context,
    AppLocalizations l10n,
    MediaInfo info,
    VideoContainer container,
    AudioFormat audioFmt,
    FilenameTemplate tpl,
  ) {
    final theme = Theme.of(context);
    final isWide =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.twoColumnWorkspace;

    return OmniCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildMediaHeader(context, l10n, info, theme),
            const Divider(height: 24),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildLeftStreamColumn(
                      context,
                      l10n,
                      info,
                      audioFmt,
                      theme,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    flex: 2,
                    child: _buildRightOptionsColumn(
                      context,
                      l10n,
                      info,
                      container,
                      audioFmt,
                      tpl,
                      theme,
                    ),
                  ),
                ],
              )
            else ...[
              _buildLeftStreamColumn(context, l10n, info, audioFmt, theme),
              const SizedBox(height: 16),
              _buildRightOptionsColumn(
                context,
                l10n,
                info,
                container,
                audioFmt,
                tpl,
                theme,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMediaHeader(
    BuildContext context,
    AppLocalizations l10n,
    MediaInfo info,
    ThemeData theme,
  ) {
    return Wrap(
      spacing: 14,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Stack(
          children: [
            if (info.thumbnailUrl != null && info.thumbnailUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  info.thumbnailUrl!,
                  width: 160,
                  height: 90,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _placeholderThumb(theme),
                ),
              )
            else
              _placeholderThumb(theme),
            if (!info.isPlaylist && info.durationSeconds != null)
              Positioned(
                right: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    formatDuration(info.durationSeconds),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                info.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (info.uploader != null)
                    Text(
                      info.uploader!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  if (info.isPlaylist)
                    Chip(
                      label: Text(l10n.playlistDetected(info.entries.length)),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              if (!info.isPlaylist) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.bolt, size: 16),
                      label: Text(l10n.quickBestMp4),
                      onPressed: () => _enqueueQuickPreset(DownloadMode.video),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.music_note, size: 16),
                      label: Text(l10n.quickMp3320),
                      onPressed: () => _enqueueQuickPreset(DownloadMode.audio),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLeftStreamColumn(
    BuildContext context,
    AppLocalizations l10n,
    MediaInfo info,
    AudioFormat audioFmt,
    ThemeData theme,
  ) {
    final filteredVideo = _h264Only
        ? info.videoFormats.where((f) => f.isH264Compatible).toList()
        : info.videoFormats;

    final pairedAudioBytes = _resolvePairedAudioBytes(info);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<DownloadMode>(
          segments: [
            ButtonSegment(
              value: DownloadMode.video,
              icon: const Icon(Icons.videocam_outlined),
              label: Text(l10n.modeVideo),
            ),
            ButtonSegment(
              value: DownloadMode.audio,
              icon: const Icon(Icons.music_note_outlined),
              label: Text(l10n.modeAudio),
            ),
          ],
          selected: {_mode},
          onSelectionChanged: (set) => setState(() => _mode = set.first),
        ),
        const SizedBox(height: 12),

        if (info.isPlaylist && info.entries.isNotEmpty) ...[
          Row(
            children: [
              Text(
                l10n.playlistDetected(info.entries.length),
                style: theme.textTheme.titleSmall,
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() {
                  _selectedPlaylistIds
                    ..clear()
                    ..addAll(info.entries.map((e) => e.id));
                }),
                child: Text(l10n.selectAll),
              ),
              TextButton(
                onPressed: () => setState(() => _selectedPlaylistIds.clear()),
                child: Text(l10n.deselectAll),
              ),
            ],
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: info.entries.length,
              itemBuilder: (context, index) {
                final entry = info.entries[index];
                final checked = _selectedPlaylistIds.contains(entry.id);
                return CheckboxListTile(
                  dense: true,
                  value: checked,
                  title: Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: entry.durationSeconds != null
                      ? Text(formatDuration(entry.durationSeconds))
                      : null,
                  onChanged: (v) {
                    setState(() {
                      if (v == true) {
                        _selectedPlaylistIds.add(entry.id);
                      } else {
                        _selectedPlaylistIds.remove(entry.id);
                      }
                    });
                  },
                );
              },
            ),
          ),
        ] else if (_mode == DownloadMode.video) ...[
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilterChip(
                label: Text(l10n.filterAllCodecs),
                selected: !_h264Only,
                onSelected: (_) => setState(() => _h264Only = false),
              ),
              FilterChip(
                label: Text(l10n.filterH264Only),
                selected: _h264Only,
                onSelected: (_) => setState(() => _h264Only = true),
              ),
            ],
          ),
          const SizedBox(height: 10),
          StreamTable(
            formats: filteredVideo,
            selectedFormatId: _selectedVideoFormatId,
            onSelect: (id) => setState(() => _selectedVideoFormatId = id),
            durationSeconds: info.durationSeconds,
            pairedAudioBytes: pairedAudioBytes,
            showAutoBestRow: true,
          ),
        ] else ...[
          // Pure Audio Dual Mode: Original Stream vs Transcode
          SegmentedButton<AudioDownloadStrategy>(
            segments: [
              ButtonSegment(
                value: AudioDownloadStrategy.originalStream,
                icon: const Icon(Icons.flash_on, size: 16),
                label: Text(
                  l10n.audioStrategyOriginal,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ButtonSegment(
                value: AudioDownloadStrategy.transcode,
                icon: const Icon(Icons.tune, size: 16),
                label: Text(
                  l10n.audioStrategyTranscode,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            selected: {_audioStrategy},
            onSelectionChanged: (set) =>
                setState(() => _audioStrategy = set.first),
          ),
          const SizedBox(height: 12),
          if (_audioStrategy == AudioDownloadStrategy.originalStream)
            StreamTable(
              formats: info.audioFormats,
              selectedFormatId: _selectedAudioFormatId,
              onSelect: (id) => setState(() => _selectedAudioFormatId = id),
              durationSeconds: info.durationSeconds,
              showAutoBestRow: false,
            )
          else
            _buildAudioTranscodePicker(context, l10n, info, audioFmt, theme),
        ],
      ],
    );
  }

  Widget _buildAudioTranscodePicker(
    BuildContext context,
    AppLocalizations l10n,
    MediaInfo info,
    AudioFormat audioFmt,
    ThemeData theme,
  ) {
    final flacBytes = estimateAudioBytes(
      durationSeconds: info.durationSeconds,
      format: AudioFormat.flac,
      bitrateKbps: 850,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<AudioFormat>(
          initialValue: audioFmt,
          decoration: InputDecoration(
            labelText: l10n.audioFormat,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
          items: AudioFormat.values
              .map(
                (a) => DropdownMenuItem(
                  value: a,
                  child: Text(a.name.toUpperCase()),
                ),
              )
              .toList(),
          onChanged: (val) {
            if (val != null) setState(() => _audioFormat = val);
          },
        ),
        const SizedBox(height: 12),
        Text(l10n.audioBitrate, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        if (audioFmt == AudioFormat.flac)
          Chip(
            avatar: const Icon(Icons.high_quality, size: 18),
            label: Text(
              flacBytes != null
                  ? l10n.losslessEstimate(formatFileSize(flacBytes))
                  : 'FLAC Lossless',
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kAudioBitrateOptions.map((kbps) {
              final est = estimateAudioBytes(
                durationSeconds: info.durationSeconds,
                format: audioFmt,
                bitrateKbps: kbps,
              );
              final sizeText = est != null ? ' · ~${formatFileSize(est)}' : '';
              return ChoiceChip(
                label: Text('${kbps}k$sizeText'),
                selected: _selectedAudioBitrate == kbps,
                onSelected: (_) => setState(() => _selectedAudioBitrate = kbps),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildRightOptionsColumn(
    BuildContext context,
    AppLocalizations l10n,
    MediaInfo info,
    VideoContainer container,
    AudioFormat audioFmt,
    FilenameTemplate tpl,
    ThemeData theme,
  ) {
    final semantic = OmniSemanticColors.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: semantic.cardSurface,
        borderRadius: BorderRadius.circular(semantic.cardRadius),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: semantic.isDark ? 0.45 : 0.60),
        ),
        boxShadow: semantic.diffusedShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_mode == DownloadMode.video) ...[
            DropdownButtonFormField<VideoContainer>(
              initialValue: container,
              decoration: InputDecoration(
                labelText: l10n.containerFormat,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              items: VideoContainer.values
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text(c.name.toUpperCase()),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _videoContainer = val);
              },
            ),
            if (!info.isPlaylist && info.audioFormats.isNotEmpty) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                initialValue: _selectedAudioFormatId,
                decoration: InputDecoration(
                  labelText: l10n.pairedAudioTrack,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.autoBestAudio),
                  ),
                  ...info.audioFormats.map(
                    (a) => DropdownMenuItem<String?>(
                      value: a.formatId,
                      child: Text(
                        '${a.codecLabel} ${a.bitrateLabel} (${a.ext.toUpperCase()})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (val) => setState(() => _selectedAudioFormatId = val),
              ),
            ],
          ] else ...[
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.embedThumbnail),
              value: _embedThumbnail,
              onChanged: (v) => setState(() => _embedThumbnail = v),
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.embedMetadata),
              value: _embedMetadata,
              onChanged: (v) => setState(() => _embedMetadata = v),
            ),
          ],

          const SizedBox(height: 10),
          DropdownButtonFormField<FilenameTemplate>(
            initialValue: tpl,
            decoration: InputDecoration(
              labelText: l10n.filenameTemplate,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            items: [
              DropdownMenuItem(value: FilenameTemplate.title, child: Text(l10n.tplTitle)),
              DropdownMenuItem(
                value: FilenameTemplate.uploaderTitle,
                child: Text(l10n.tplUploaderTitle),
              ),
              DropdownMenuItem(
                value: FilenameTemplate.titleResolution,
                child: Text(l10n.tplTitleResolution),
              ),
              DropdownMenuItem(value: FilenameTemplate.titleId, child: Text(l10n.tplTitleId)),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _filenameTemplate = v);
            },
          ),

          // Subtitles section (Video mode)
          if (_mode == DownloadMode.video && !info.isPlaylist) ...[
            const SizedBox(height: 12),
            Text(l10n.subtitlesSection, style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            if (info.subtitles.isEmpty)
              Text(
                l10n.noSubtitlesAvailable,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else ...[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: info.subtitles.take(12).map((sub) {
                  final selected = _selectedSubLangs.contains(sub.langCode);
                  final label = sub.isAutoGenerated
                      ? '${sub.langCode} (${l10n.autoSubTag})'
                      : sub.langCode;
                  return FilterChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(label),
                    selected: selected,
                    onSelected: (v) {
                      setState(() {
                        if (v) {
                          _selectedSubLangs.add(sub.langCode);
                        } else {
                          _selectedSubLangs.remove(sub.langCode);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              if (_selectedSubLangs.isNotEmpty)
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.embedSubtitles),
                  value: _embedSubtitles,
                  onChanged: (v) => setState(() => _embedSubtitles = v),
                ),
            ],
          ],

          // Clip time trimming (single item)
          if (!info.isPlaylist) ...[
            const SizedBox(height: 12),
            Text(l10n.clipSection, style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _clipStartController,
                    decoration: InputDecoration(
                      labelText: l10n.clipStart,
                      hintText: '00:00',
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('–'),
                ),
                Expanded(
                  child: TextField(
                    controller: _clipEndController,
                    decoration: InputDecoration(
                      labelText: l10n.clipEnd,
                      hintText: '01:30',
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: (info.isPlaylist && _selectedPlaylistIds.isEmpty)
                ? null
                : _enqueueCurrentSelection,
            icon: const Icon(Icons.download),
            label: Text(
              info.isPlaylist
                  ? l10n.addSelectedToQueue(_selectedPlaylistIds.length)
                  : l10n.addToQueue,
            ),
          ),
        ],
      ),
    );
  }

  int? _resolvePairedAudioBytes(MediaInfo info) {
    if (_selectedAudioFormatId != null) {
      for (final a in info.audioFormats) {
        if (a.formatId == _selectedAudioFormatId) {
          return a.estimatedBytes(info.durationSeconds);
        }
      }
    }
    return info.bestAudioEstimatedBytes;
  }

  Widget _placeholderThumb(ThemeData theme) {
    return Container(
      width: 160,
      height: 90,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(Icons.movie_outlined, color: theme.colorScheme.onSurfaceVariant),
    );
  }
}
