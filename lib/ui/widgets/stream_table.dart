import 'package:flutter/material.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/l10n/app_localizations.dart';
import 'package:omnifetch/ui/theme/app_tokens.dart';

/// Colored compact badge for video/audio codecs (H.264, VP9, AV1, Opus, AAC).
class CodecBadge extends StatelessWidget {
  const CodecBadge({super.key, required this.codec});

  final String codec;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = OmniSemanticColors.of(context).codecColors(codec, scheme);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        codec,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

/// Adaptive Pro stream picker:
/// - Desktop (width >= AppBreakpoints.streamTable): dense aligned table
/// - Mobile (narrow): compact 2-line info cards with zero horizontal scrolling
class StreamTable extends StatelessWidget {
  const StreamTable({
    super.key,
    required this.formats,
    required this.selectedFormatId,
    required this.onSelect,
    this.durationSeconds,
    this.pairedAudioBytes,
    this.showAutoBestRow = false,
  });

  final List<FormatOption> formats;
  final String? selectedFormatId;
  final ValueChanged<String?> onSelect;
  final int? durationSeconds;
  final int? pairedAudioBytes;
  final bool showAutoBestRow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final useTable = constraints.maxWidth >= AppBreakpoints.streamTable;
        if (useTable) {
          return _buildDesktopTable(context, l10n, theme);
        }
        return _buildMobileCards(context, l10n, theme);
      },
    );
  }

  String _formatTotalSize(FormatOption opt) {
    final base = opt.estimatedBytes(durationSeconds);
    if (base == null) return '—';
    final total = (!opt.isAudioOnly && !opt.hasAudio && pairedAudioBytes != null)
        ? base + pairedAudioBytes!
        : base;
    return '~${formatFileSize(total)}';
  }

  Widget _buildDesktopTable(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final headerStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );

    final semantic = OmniSemanticColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: semantic.cardSurface,
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: semantic.isDark ? 0.45 : 0.60),
        ),
        borderRadius: BorderRadius.circular(semantic.cardRadius),
        boxShadow: semantic.diffusedShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                SizedBox(width: 56, child: Text(l10n.colId, style: headerStyle)),
                Expanded(flex: 3, child: Text(l10n.colQuality, style: headerStyle)),
                SizedBox(width: 72, child: Text(l10n.colCodec, style: headerStyle)),
                Expanded(flex: 2, child: Text(l10n.colBitrate, style: headerStyle)),
                SizedBox(
                  width: 84,
                  child: Text(
                    l10n.colSize,
                    style: headerStyle,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280),
            child: ListView(
              shrinkWrap: true,
              children: [
                if (showAutoBestRow)
                  _DesktopRow(
                    selected: selectedFormatId == null,
                    onTap: () => onSelect(null),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 56,
                          child: Icon(
                            Icons.auto_awesome,
                            size: 16,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            l10n.bestQuality,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 72, child: CodecBadge(codec: 'AUTO')),
                        const Expanded(flex: 2, child: Text('—')),
                        const SizedBox(
                          width: 84,
                          child: Text('—', textAlign: TextAlign.right),
                        ),
                      ],
                    ),
                  ),
                for (final opt in formats)
                  _DesktopRow(
                    selected: selectedFormatId == opt.formatId,
                    onTap: () => onSelect(opt.formatId),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 56,
                          child: Text(
                            opt.formatId,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            '${opt.qualityLabel} · ${opt.ext.toUpperCase()}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(
                          width: 72,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: CodecBadge(codec: opt.codecLabel),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            opt.bitrateLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(
                          width: 84,
                          child: Text(
                            _formatTotalSize(opt),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontFamily: 'monospace',
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileCards(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 280),
      child: ListView(
        shrinkWrap: true,
        children: [
          if (showAutoBestRow)
            _MobileStreamTile(
              selected: selectedFormatId == null,
              onTap: () => onSelect(null),
              title: l10n.bestQuality,
              sizeText: '',
              codec: 'AUTO',
              subtitle: l10n.selectQuality,
            ),
          for (final opt in formats)
            _MobileStreamTile(
              selected: selectedFormatId == opt.formatId,
              onTap: () => onSelect(opt.formatId),
              title: '${opt.qualityLabel} · ${opt.ext.toUpperCase()}',
              sizeText: _formatTotalSize(opt),
              codec: opt.codecLabel,
              subtitle: '#${opt.formatId} · ${opt.bitrateLabel}',
            ),
        ],
      ),
    );
  }
}

class _DesktopRow extends StatelessWidget {
  const _DesktopRow({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        color: selected
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.55)
            : null,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: child,
      ),
    );
  }
}

class _MobileStreamTile extends StatelessWidget {
  const _MobileStreamTile({
    required this.selected,
    required this.onTap,
    required this.title,
    required this.sizeText,
    required this.codec,
    required this.subtitle,
  });

  final bool selected;
  final VoidCallback onTap;
  final String title;
  final String sizeText;
  final String codec;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 6),
      color: selected
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.6)
          : theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (sizeText.isNotEmpty)
                    Text(
                      sizeText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  CodecBadge(codec: codec),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (selected)
                    Icon(
                      Icons.check_circle,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
