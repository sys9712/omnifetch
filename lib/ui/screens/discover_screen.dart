import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/l10n/app_localizations.dart';
import 'package:omnifetch/state/providers.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key, this.onNavigateToQueue});

  final VoidCallback? onNavigateToQueue;

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final _urlController = TextEditingController();
  bool _isAnalyzing = false;
  MediaInfo? _mediaInfo;
  AppErrorCode? _errorCode;
  String? _errorDetail;

  DownloadMode _mode = DownloadMode.video;
  String? _selectedFormatId; // null == best available
  VideoContainer? _videoContainer;
  AudioFormat? _audioFormat;
  bool _embedThumbnail = true;
  bool _embedMetadata = true;
  final Set<String> _selectedPlaylistIds = {};

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isNotEmpty) {
      _urlController.text = text;
      setState(() {});
    }
  }

  Future<void> _analyzeUrl([String? overrideUrl]) async {
    final raw = (overrideUrl ?? _urlController.text).trim();
    if (overrideUrl != null) {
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
      final engine = ref.read(downloaderEngineProvider);
      final info = await engine.fetchMetadata(raw);
      if (!mounted) return;
      final settings = ref.read(settingsProvider);
      setState(() {
        _mediaInfo = info;
        _selectedFormatId = null;
        _videoContainer ??= settings.defaultVideoContainer;
        _audioFormat ??= settings.defaultAudioFormat;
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

  Future<void> _enqueueCurrentSelection() async {
    final info = _mediaInfo;
    if (info == null) return;
    final settings = ref.read(settingsProvider);
    final container = _videoContainer ?? settings.defaultVideoContainer;
    final audioFmt = _audioFormat ?? settings.defaultAudioFormat;
    final l10n = AppLocalizations.of(context)!;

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
            audioFormat: audioFmt,
            embedThumbnail: _embedThumbnail,
            embedMetadata: _embedMetadata,
          ),
        );
      }
    } else {
      requests.add(
        DownloadRequest(
          url: info.url,
          title: info.title,
          thumbnailUrl: info.thumbnailUrl,
          mode: _mode,
          outputDir: settings.downloadDir,
          formatId: _mode == DownloadMode.video ? _selectedFormatId : null,
          videoContainer: container,
          audioFormat: audioFmt,
          embedThumbnail: _embedThumbnail,
          embedMetadata: _embedMetadata,
        ),
      );
    }

    if (requests.isEmpty) return;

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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // URL Input Card
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _urlController,
                        keyboardType: TextInputType.url,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _analyzeUrl(),
                        decoration: InputDecoration(
                          hintText: l10n.urlHint,
                          prefixIcon: const Icon(Icons.link),
                          border: const OutlineInputBorder(),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_urlController.text.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _urlController.clear();
                                    setState(() {});
                                  },
                                ),
                              IconButton(
                                tooltip: l10n.paste,
                                icon: const Icon(Icons.content_paste),
                                onPressed: _pasteFromClipboard,
                              ),
                            ],
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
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
                    ],
                  ),
                ),
              ),

              if (_errorCode != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: theme.colorScheme.onErrorContainer),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            ErrorMapper.localizedMessage(
                              l10n,
                              _errorCode!,
                              detail: _errorDetail,
                            ),
                            style: TextStyle(color: theme.colorScheme.onErrorContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              if (_mediaInfo != null) ...[
                const SizedBox(height: 16),
                _buildMediaResultCard(context, l10n, _mediaInfo!, container, audioFmt),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaResultCard(
    BuildContext context,
    AppLocalizations l10n,
    MediaInfo info,
    VideoContainer container,
    AudioFormat audioFmt,
  ) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: thumbnail + title + uploader/duration
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (info.thumbnailUrl != null && info.thumbnailUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      info.thumbnailUrl!,
                      width: 128,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _placeholderThumb(theme),
                    ),
                  )
                else
                  _placeholderThumb(theme),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        info.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 12,
                        children: [
                          if (info.uploader != null)
                            Text(
                              info.uploader!,
                              style: theme.textTheme.bodySmall,
                            ),
                          if (!info.isPlaylist && info.durationSeconds != null)
                            Text(
                              formatDuration(info.durationSeconds),
                              style: theme.textTheme.bodySmall,
                            ),
                          if (info.isPlaylist)
                            Chip(
                              label: Text(l10n.playlistDetected(info.entries.length)),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            // Mode selector: Video vs Audio Only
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
              onSelectionChanged: (set) {
                setState(() => _mode = set.first);
              },
            ),

            const SizedBox(height: 16),

            if (_mode == DownloadMode.video) ...[
              if (!info.isPlaylist) ...[
                DropdownButtonFormField<String?>(
                  initialValue: _selectedFormatId,
                  decoration: InputDecoration(
                    labelText: l10n.selectQuality,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(l10n.bestQuality),
                    ),
                    ...info.videoFormats.map(
                      (f) => DropdownMenuItem<String?>(
                        value: f.formatId,
                        child: Text(f.displayLabel),
                      ),
                    ),
                  ],
                  onChanged: (val) => setState(() => _selectedFormatId = val),
                ),
                const SizedBox(height: 12),
              ],
              DropdownButtonFormField<VideoContainer>(
                initialValue: container,
                decoration: InputDecoration(
                  labelText: l10n.containerFormat,
                  border: const OutlineInputBorder(),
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
            ] else ...[
              DropdownButtonFormField<AudioFormat>(
                initialValue: audioFmt,
                decoration: InputDecoration(
                  labelText: l10n.audioFormat,
                  border: const OutlineInputBorder(),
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
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.embedThumbnail),
                value: _embedThumbnail,
                onChanged: (v) => setState(() => _embedThumbnail = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.embedMetadata),
                value: _embedMetadata,
                onChanged: (v) => setState(() => _embedMetadata = v),
              ),
            ],

            // Playlist multi-select list
            if (info.isPlaylist && info.entries.isNotEmpty) ...[
              const SizedBox(height: 12),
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
                constraints: const BoxConstraints(maxHeight: 260),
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
      ),
    );
  }

  Widget _placeholderThumb(ThemeData theme) {
    return Container(
      width: 128,
      height: 72,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(Icons.movie_outlined, color: theme.colorScheme.onSurfaceVariant),
    );
  }
}
