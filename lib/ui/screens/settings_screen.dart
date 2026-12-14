import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnifetch/app.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/l10n/app_localizations.dart';
import 'package:omnifetch/state/debug_log_service.dart';
import 'package:omnifetch/state/providers.dart';
import 'package:omnifetch/state/settings_controller.dart';
import 'package:omnifetch/ui/theme/app_tokens.dart';
import 'package:omnifetch/ui/widgets/ambient_backdrop.dart';
import 'package:open_filex/open_filex.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _proxyController = TextEditingController();
  String _engineVersion = '...';
  String _appVersion = '...';
  String _debugLogPath = '';
  bool _updatingEngine = false;
  bool _proxySynced = false;

  @override
  void initState() {
    super.initState();
    _loadVersions();
  }

  @override
  void dispose() {
    _proxyController.dispose();
    super.dispose();
  }

  Future<void> _loadVersions() async {
    final engineVer = await ref.read(downloaderEngineProvider).getEngineVersion();
    final appVer = await ref.read(appUpdateServiceProvider).getCurrentVersion();
    final logPath = await DebugLogService.instance.getLogFilePath();
    if (!mounted) return;
    setState(() {
      _engineVersion = engineVer;
      _appVersion = appVer;
      _debugLogPath = logPath;
    });
  }

  Future<void> _viewDebugLog() async {
    final l10n = AppLocalizations.of(context)!;
    final content = await DebugLogService.instance.readRecentLogs();
    if (!mounted) return;
    final display = content.trim().isEmpty ? l10n.debugLogEmpty : content;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.bug_report_outlined, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.settingsDebug)),
          ],
        ),
        content: SizedBox(
          width: 680,
          height: 420,
          child: SingleChildScrollView(
            child: SelectableText(
              display,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          if (content.trim().isNotEmpty)
            FilledButton.tonalIcon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: content));
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.debugLogCopied)),
                );
              },
              icon: const Icon(Icons.copy, size: 16),
              label: Text(l10n.debugViewLog),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(MaterialLocalizations.of(ctx).closeButtonLabel),
          ),
        ],
      ),
    );
  }

  Future<void> _exportDebugLog() async {
    final l10n = AppLocalizations.of(context)!;
    final downloadDir = ref.read(settingsProvider).downloadDir;
    final outPath =
        await DebugLogService.instance.exportLogToDirectory(downloadDir);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          outPath != null
              ? l10n.debugLogExported(outPath)
              : l10n.debugLogEmpty,
        ),
      ),
    );
  }

  Future<void> _openDebugLogFile() async {
    final l10n = AppLocalizations.of(context)!;
    final path = await DebugLogService.instance.getLogFilePath();
    final content = await DebugLogService.instance.readRecentLogs();
    if (!mounted) return;
    if (content.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.debugLogEmpty)),
      );
      return;
    }
    await OpenFilex.open(path);
  }

  Future<void> _clearDebugLog() async {
    final l10n = AppLocalizations.of(context)!;
    await DebugLogService.instance.clearLogs();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.debugLogCleared)),
    );
  }

  Future<void> _pickDownloadFolder() async {
    final selected = await FilePicker.platform.getDirectoryPath();
    if (selected != null && selected.isNotEmpty) {
      await ref.read(settingsProvider.notifier).setDownloadDir(selected);
    }
  }

  Future<void> _pickCookiesFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
    );
    final path = result?.files.single.path;
    if (path != null && path.isNotEmpty) {
      await ref.read(settingsProvider.notifier).setCookiesFilePath(path);
    }
  }

  Future<void> _updateEngine() async {
    setState(() => _updatingEngine = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      final result = await ref.read(downloaderEngineProvider).updateEngine();
      if (!mounted) return;
      ref.read(engineVersionProvider.notifier).state = result.version;
      setState(() => _engineVersion = result.version);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.updated
                ? '${l10n.engineVersion}: ${result.version}'
                : l10n.upToDate,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorUnknown(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _updatingEngine = false);
    }
  }

  DropdownMenuItem<GuiStyle> _styleMenuItem(
    GuiStyle style,
    String label,
    Color dotColor,
  ) {
    return DropdownMenuItem<GuiStyle>(
      value: style,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(label, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

    if (!_proxySynced && settings.proxyUrl.isNotEmpty) {
      _proxyController.text = settings.proxyUrl;
      _proxySynced = true;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < AppBreakpoints.compactSettings;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppMaxWidths.settings),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. General Settings
                  _SettingsSectionCard(
                    title: l10n.settingsGeneral,
                    icon: Icons.tune_outlined,
                    children: [
                      // Download Folder
                      InkWell(
                        onTap: _pickDownloadFolder,
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.folder_outlined,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.settingsDownloadDir,
                                      style: theme.textTheme.bodyLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      settings.downloadDir.isEmpty
                                          ? l10n.settingsDefaultDir
                                          : settings.downloadDir,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),

                      // Max Concurrent Downloads
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.speed_outlined,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    l10n.settingsMaxConcurrent,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${settings.maxConcurrentDownloads}',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: theme.colorScheme.onPrimaryContainer,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Slider(
                              value: settings.maxConcurrentDownloads.toDouble(),
                              min: 1,
                              max: 5,
                              divisions: 4,
                              label: '${settings.maxConcurrentDownloads}',
                              onChanged: (v) =>
                                  controller.setMaxConcurrent(v.round()),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),

                      // Default Video Container
                      _ResponsiveDropdownTile<VideoContainer>(
                        isCompact: isCompact,
                        icon: Icons.videocam_outlined,
                        title: l10n.settingsDefaultVideoContainer,
                        value: settings.defaultVideoContainer,
                        items: VideoContainer.values
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(c.name.toUpperCase()),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) controller.setDefaultVideoContainer(v);
                        },
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),

                      // Default Audio Format
                      _ResponsiveDropdownTile<AudioFormat>(
                        isCompact: isCompact,
                        icon: Icons.audiotrack_outlined,
                        title: l10n.settingsDefaultAudioFormat,
                        value: settings.defaultAudioFormat,
                        items: AudioFormat.values
                            .map(
                              (a) => DropdownMenuItem(
                                value: a,
                                child: Text(a.name.toUpperCase()),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) controller.setDefaultAudioFormat(v);
                        },
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),

                      // Filename Template
                      _ResponsiveDropdownTile<FilenameTemplate>(
                        isCompact: isCompact,
                        icon: Icons.drive_file_rename_outline,
                        title: l10n.filenameTemplate,
                        value: settings.filenameTemplate,
                        items: [
                          DropdownMenuItem(
                            value: FilenameTemplate.title,
                            child: Text(l10n.tplTitle),
                          ),
                          DropdownMenuItem(
                            value: FilenameTemplate.uploaderTitle,
                            child: Text(l10n.tplUploaderTitle),
                          ),
                          DropdownMenuItem(
                            value: FilenameTemplate.titleResolution,
                            child: Text(l10n.tplTitleResolution),
                          ),
                          DropdownMenuItem(
                            value: FilenameTemplate.titleId,
                            child: Text(l10n.tplTitleId),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) controller.setFilenameTemplate(v);
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 2. Network & Authentication
                  _SettingsSectionCard(
                    title: l10n.settingsNetworkAuth,
                    icon: Icons.shield_outlined,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.cookie_outlined,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.settingsCookiesFile,
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        settings.cookiesFilePath.isEmpty
                                            ? l10n.settingsCookiesNotSet
                                            : settings.cookiesFilePath,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: _pickCookiesFile,
                                  icon: const Icon(
                                    Icons.upload_file_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('cookies.txt'),
                                ),
                                if (settings.cookiesFilePath.isNotEmpty)
                                  OutlinedButton(
                                    onPressed: () =>
                                        controller.setCookiesFilePath(''),
                                    child: Text(l10n.settingsClear),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextField(
                          controller: _proxyController,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.vpn_lock_outlined),
                            labelText: l10n.settingsProxy,
                            hintText: l10n.settingsProxyHint,
                            border: const OutlineInputBorder(),
                            isDense: true,
                            suffixIcon: _proxyController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _proxyController.clear();
                                      controller.setProxyUrl('');
                                      setState(() {});
                                    },
                                  )
                                : null,
                          ),
                          onChanged: (v) {
                            controller.setProxyUrl(v.trim());
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 3. Appearance & Language
                  _SettingsSectionCard(
                    title: l10n.settingsAppearance,
                    icon: Icons.palette_outlined,
                    children: [
                      _ResponsiveDropdownTile<GuiStyle>(
                        isCompact: isCompact,
                        icon: Icons.style_outlined,
                        title: l10n.settingsGuiStyle,
                        value: settings.guiStyle,
                        items: [
                          _styleMenuItem(
                            GuiStyle.proBlue,
                            l10n.styleProBlue,
                            OmniFetchApp.seedColorFor(GuiStyle.proBlue),
                          ),
                          _styleMenuItem(
                            GuiStyle.emerald,
                            l10n.styleEmerald,
                            OmniFetchApp.seedColorFor(GuiStyle.emerald),
                          ),
                          _styleMenuItem(
                            GuiStyle.amberStudio,
                            l10n.styleAmberStudio,
                            OmniFetchApp.seedColorFor(GuiStyle.amberStudio),
                          ),
                          _styleMenuItem(
                            GuiStyle.auroraViolet,
                            l10n.styleAuroraViolet,
                            OmniFetchApp.seedColorFor(GuiStyle.auroraViolet),
                          ),
                          _styleMenuItem(
                            GuiStyle.monochrome,
                            l10n.styleMonochrome,
                            OmniFetchApp.seedColorFor(GuiStyle.monochrome),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) controller.setGuiStyle(v);
                        },
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _ResponsiveDropdownTile<ThemeMode>(
                        isCompact: isCompact,
                        icon: Icons.dark_mode_outlined,
                        title: l10n.settingsTheme,
                        value: settings.themeMode,
                        items: [
                          DropdownMenuItem(
                            value: ThemeMode.system,
                            child: Text(l10n.themeSystem),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.light,
                            child: Text(l10n.themeLight),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.dark,
                            child: Text(l10n.themeDark),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) controller.setThemeMode(v);
                        },
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _ResponsiveDropdownTile<String?>(
                        isCompact: isCompact,
                        icon: Icons.language,
                        title: l10n.settingsLanguage,
                        value: settings.localeCode,
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text(l10n.langSystem),
                          ),
                          const DropdownMenuItem(
                            value: 'zh_TW',
                            child: Text('繁體中文'),
                          ),
                          const DropdownMenuItem(
                            value: 'en',
                            child: Text('English'),
                          ),
                        ],
                        onChanged: (v) => controller.setLocaleCode(v),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      SwitchListTile(
                        secondary: const Icon(Icons.notifications_outlined),
                        title: Text(l10n.settingsNotifications),
                        value: settings.enableNotifications,
                        onChanged: controller.setEnableNotifications,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 4. Engine
                  _SettingsSectionCard(
                    title: l10n.settingsEngine,
                    icon: Icons.memory_outlined,
                    children: [
                      _ResponsiveActionTile(
                        isCompact: isCompact,
                        icon: Icons.terminal_outlined,
                        title: l10n.engineVersion,
                        subtitle:
                            ref.watch(engineVersionProvider) ?? _engineVersion,
                        action: FilledButton.tonalIcon(
                          onPressed: _updatingEngine ? null : _updateEngine,
                          icon: _updatingEngine
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.system_update_alt, size: 18),
                          label: Text(
                            _updatingEngine
                                ? l10n.engineUpdating
                                : l10n.engineUpdateNow,
                          ),
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      SwitchListTile(
                        secondary: const Icon(Icons.autorenew),
                        title: Text(l10n.engineAutoUpdate),
                        value: settings.autoCheckEngineUpdate,
                        onChanged: controller.setAutoCheckEngineUpdate,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 5. Diagnostics & Debug
                  _SettingsSectionCard(
                    title: l10n.settingsDebug,
                    icon: Icons.bug_report_outlined,
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.developer_mode_outlined),
                        title: Text(l10n.debugModeTitle),
                        subtitle: Text(
                          l10n.debugModeSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        value: settings.debugMode,
                        onChanged: controller.setDebugMode,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.description_outlined,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.debugLogFile,
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _debugLogPath.isEmpty
                                            ? 'omnifetch_debug.log'
                                            : _debugLogPath,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color:
                                              theme.colorScheme.onSurfaceVariant,
                                          fontFamily: 'monospace',
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: _viewDebugLog,
                                  icon: const Icon(
                                    Icons.article_outlined,
                                    size: 18,
                                  ),
                                  label: Text(l10n.debugViewLog),
                                ),
                                OutlinedButton.icon(
                                  onPressed: _exportDebugLog,
                                  icon: const Icon(
                                    Icons.save_alt_outlined,
                                    size: 18,
                                  ),
                                  label: Text(l10n.debugExportLog),
                                ),
                                OutlinedButton.icon(
                                  onPressed: _openDebugLogFile,
                                  icon: const Icon(
                                    Icons.open_in_new,
                                    size: 18,
                                  ),
                                  label: Text(l10n.debugOpenLog),
                                ),
                                OutlinedButton.icon(
                                  onPressed: _clearDebugLog,
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                  ),
                                  label: Text(l10n.debugClearLog),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 6. About
                  _SettingsSectionCard(
                    title: l10n.settingsAbout,
                    icon: Icons.info_outline,
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.verified_outlined,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        title: Text(l10n.appVersion),
                        subtitle: Text(
                          '$_appVersion · GNU GPLv3',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Row(
            children: [
              Icon(icon, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        OmniCard(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}

class _ResponsiveDropdownTile<T> extends StatelessWidget {
  const _ResponsiveDropdownTile({
    required this.isCompact,
    required this.icon,
    required this.title,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final bool isCompact;
  final IconData icon;
  final String title;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (isCompact) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(title, style: theme.textTheme.bodyLarge),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<T>(
              initialValue: value,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              items: items,
              onChanged: onChanged,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 14),
          Expanded(
            child: Text(title, style: theme.textTheme.bodyLarge),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 220,
            child: DropdownButtonFormField<T>(
              initialValue: value,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResponsiveActionTile extends StatelessWidget {
  const _ResponsiveActionTile({
    required this.isCompact,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.action,
  });

  final bool isCompact;
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final info = Row(
      children: [
        Icon(icon, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (isCompact) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            info,
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerLeft, child: action),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(child: info),
          const SizedBox(width: 12),
          action,
        ],
      ),
    );
  }
}
