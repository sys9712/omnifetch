import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnifetch/data/models/download_task.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/l10n/app_localizations.dart';
import 'package:omnifetch/state/providers.dart';
import 'package:omnifetch/ui/widgets/ambient_backdrop.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _query = '';
  DownloadMode? _modeFilter; // null == all

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allTasks = ref.watch(downloadQueueProvider);
    final completed = allTasks.where((t) {
      if (t.status != DownloadTaskStatus.completed) return false;
      if (_modeFilter != null && t.mode != _modeFilter) return false;
      if (_query.isEmpty) return true;
      return t.title.toLowerCase().contains(_query.toLowerCase()) ||
          t.formatLabel.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: l10n.searchHistory,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(l10n.filterAll),
                    selected: _modeFilter == null,
                    onSelected: (_) => setState(() => _modeFilter = null),
                  ),
                  ChoiceChip(
                    label: Text(l10n.filterVideo),
                    selected: _modeFilter == DownloadMode.video,
                    onSelected: (_) =>
                        setState(() => _modeFilter = DownloadMode.video),
                  ),
                  ChoiceChip(
                    label: Text(l10n.filterAudio),
                    selected: _modeFilter == DownloadMode.audio,
                    onSelected: (_) =>
                        setState(() => _modeFilter = DownloadMode.audio),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: completed.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.history,
                        size: 56,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.historyEmpty,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: completed.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) => _HistoryCard(task: completed[index]),
                ),
        ),
      ],
    );
  }
}

class _HistoryCard extends ConsumerWidget {
  const _HistoryCard({required this.task});

  final DownloadTask task;

  Future<void> _openFile() async {
    final path = task.outputPath;
    if (path != null && path.isNotEmpty) {
      await OpenFilex.open(path);
    }
  }

  Future<void> _openFolder() async {
    final dirPath = (task.outputPath != null && task.outputPath!.isNotEmpty)
        ? p.dirname(task.outputPath!)
        : task.outputDir;
    await OpenFilex.open(dirPath);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final sizeLabel = formatFileSize(task.totalBytes);
    final isDesktop = !Platform.isAndroid && !Platform.isIOS;

    return OmniCard(
      child: ListTile(
        leading: (task.thumbnailUrl != null && task.thumbnailUrl!.isNotEmpty)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  task.thumbnailUrl!,
                  width: 56,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Icon(
                    task.mode == DownloadMode.audio
                        ? Icons.music_note
                        : Icons.movie_outlined,
                  ),
                ),
              )
            : Icon(
                task.mode == DownloadMode.audio
                    ? Icons.music_note
                    : Icons.movie_outlined,
              ),
        title: Text(
          task.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          [
            task.formatLabel,
            if (sizeLabel.isNotEmpty) sizeLabel,
          ].join(' · '),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (task.outputPath != null && task.outputPath!.isNotEmpty)
              IconButton(
                tooltip: l10n.actionOpenFile,
                icon: const Icon(Icons.play_arrow_rounded),
                onPressed: _openFile,
              ),
            if (isDesktop)
              IconButton(
                tooltip: l10n.actionOpenFolder,
                icon: const Icon(Icons.folder_open),
                onPressed: _openFolder,
              ),
            IconButton(
              tooltip: l10n.actionDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () =>
                  ref.read(downloadQueueProvider.notifier).deleteTask(task.id),
            ),
          ],
        ),
        onTap: task.outputPath != null ? _openFile : null,
      ),
    );
  }
}
