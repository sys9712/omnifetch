import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/download_task.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/l10n/app_localizations.dart';
import 'package:omnifetch/state/providers.dart';

class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final allTasks = ref.watch(downloadQueueProvider);
    final queueTasks = allTasks
        .where((t) => t.status != DownloadTaskStatus.completed)
        .toList();

    if (queueTasks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.download_done_rounded,
                size: 56,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.queueEmpty,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                l10n.queueEmptyHint,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final hasFinished = queueTasks.any(
      (t) =>
          t.status == DownloadTaskStatus.failed ||
          t.status == DownloadTaskStatus.canceled,
    );

    return Column(
      children: [
        if (hasFinished)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () =>
                      ref.read(downloadQueueProvider.notifier).clearFinished(),
                  icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                  label: Text(l10n.clearCompleted),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: queueTasks.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _QueueTaskCard(task: queueTasks[index]),
          ),
        ),
      ],
    );
  }
}

class _QueueTaskCard extends ConsumerWidget {
  const _QueueTaskCard({required this.task});

  final DownloadTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final controller = ref.read(downloadQueueProvider.notifier);

    final statusLabel = _statusLabel(l10n, task.status);
    final pct = (task.progress * 100).round().clamp(0, 100);
    final metrics = [
      statusLabel,
      if (task.status == DownloadTaskStatus.downloading) '$pct%',
      if (task.speedText != null && task.speedText!.isNotEmpty) task.speedText!,
      if (task.etaText != null && task.etaText!.isNotEmpty) 'ETA ${task.etaText!}',
      if (task.totalBytes != null) formatFileSize(task.totalBytes),
    ].where((s) => s.isNotEmpty).join(' · ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  task.mode == DownloadMode.audio
                      ? Icons.music_note
                      : Icons.movie_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(task.formatLabel),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: (task.status == DownloadTaskStatus.fetching ||
                      task.status == DownloadTaskStatus.postProcessing)
                  ? null
                  : task.progress,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    metrics,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                if (task.isActive)
                  IconButton(
                    tooltip: l10n.actionPause,
                    icon: const Icon(Icons.pause_circle_outline),
                    onPressed: () => controller.pauseTask(task.id),
                  ),
                if (task.status == DownloadTaskStatus.paused)
                  IconButton(
                    tooltip: l10n.actionResume,
                    icon: const Icon(Icons.play_circle_outline),
                    onPressed: () => controller.resumeTask(task.id),
                  ),
                if (task.status == DownloadTaskStatus.failed ||
                    task.status == DownloadTaskStatus.canceled)
                  IconButton(
                    tooltip: l10n.actionRetry,
                    icon: const Icon(Icons.refresh),
                    onPressed: () => controller.retryTask(task.id),
                  ),
                if (task.isActive || task.status == DownloadTaskStatus.paused)
                  IconButton(
                    tooltip: l10n.actionCancel,
                    icon: const Icon(Icons.cancel_outlined),
                    onPressed: () => controller.cancelTask(task.id),
                  )
                else
                  IconButton(
                    tooltip: l10n.actionDelete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => controller.deleteTask(task.id),
                  ),
              ],
            ),
            if (task.status == DownloadTaskStatus.failed && task.errorCode != null) ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  ErrorMapper.localizedMessage(
                    l10n,
                    task.errorCode!,
                    detail: task.errorDetail,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, DownloadTaskStatus status) {
    switch (status) {
      case DownloadTaskStatus.queued:
        return l10n.statusQueued;
      case DownloadTaskStatus.fetching:
        return l10n.statusFetching;
      case DownloadTaskStatus.downloading:
        return l10n.statusDownloading;
      case DownloadTaskStatus.postProcessing:
        return l10n.statusPostProcessing;
      case DownloadTaskStatus.paused:
        return l10n.statusPaused;
      case DownloadTaskStatus.completed:
        return l10n.statusCompleted;
      case DownloadTaskStatus.failed:
        return l10n.statusFailed;
      case DownloadTaskStatus.canceled:
        return l10n.statusCanceled;
    }
  }
}
