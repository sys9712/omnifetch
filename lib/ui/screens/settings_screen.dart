import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/l10n/app_localizations.dart';
import 'package:omnifetch/state/providers.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _proxyController = TextEditingController();
  String _engineVersion = '...';
  String _appVersion = '...';
  bool _updatingEngine = false;
  bool _checkingAppUpdate = false;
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
    if (!mounted) return;
    setState(() {
      _engineVersion = engineVer;
      _appVersion = appVer;
    });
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

  Future<void> _checkAppUpdate() async {
    setState(() => _checkingAppUpdate = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      final info = await ref.read(appUpdateServiceProvider).checkForUpdates();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            info.hasUpdate
                ? l10n.updateAvailable(info.latestVersion)
                : l10n.upToDate,
          ),
          action: (info.hasUpdate && info.releaseUrl != null)
              ? SnackBarAction(
                  label: 'GitHub',
                  onPressed: () {
                    final uri = Uri.tryParse(info.releaseUrl!);
                    if (uri != null) {
                      launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                )
              : null,
        ),
      );
    } finally {
      if (mounted) setState(() => _checkingAppUpdate = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);

    if (!_proxySynced && settings.proxyUrl.isNotEmpty) {
      _proxyController.text = settings.proxyUrl;
      _proxySynced = true;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionHeader(title: l10n.settingsGeneral),
        ListTile(
          leading: const Icon(Icons.folder_outlined),
          title: Text(l10n.settingsDownloadDir),
          subtitle: Text(
            settings.downloadDir.isEmpty
                ? l10n.settingsDefaultDir
                : settings.downloadDir,
          ),
          trailing: const Icon(Icons.edit_outlined),
          onTap: _pickDownloadFolder,
        ),
        ListTile(
          leading: const Icon(Icons.speed_outlined),
          title: Text(l10n.settingsMaxConcurrent),
          subtitle: Slider(
            value: settings.maxConcurrentDownloads.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            label: '${settings.maxConcurrentDownloads}',
            onChanged: (v) => controller.setMaxConcurrent(v.round()),
          ),
          trailing: Text('${settings.maxConcurrentDownloads}'),
        ),
        ListTile(
          leading: const Icon(Icons.videocam_outlined),
          title: Text(l10n.settingsDefaultVideoContainer),
          trailing: DropdownButton<VideoContainer>(
            value: settings.defaultVideoContainer,
            underline: const SizedBox.shrink(),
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
        ),
        ListTile(
          leading: const Icon(Icons.audiotrack_outlined),
          title: Text(l10n.settingsDefaultAudioFormat),
          trailing: DropdownButton<AudioFormat>(
            value: settings.defaultAudioFormat,
            underline: const SizedBox.shrink(),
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
        ),
        ListTile(
          leading: const Icon(Icons.drive_file_rename_outline),
          title: Text(l10n.filenameTemplate),
          trailing: DropdownButton<FilenameTemplate>(
            value: settings.filenameTemplate,
            underline: const SizedBox.shrink(),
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
              if (v != null) controller.setFilenameTemplate(v);
            },
          ),
        ),

        const Divider(height: 32),
        _SectionHeader(title: l10n.settingsNetworkAuth),
        ListTile(
          leading: const Icon(Icons.cookie_outlined),
          title: Text(l10n.settingsCookiesFile),
          subtitle: Text(
            settings.cookiesFilePath.isEmpty
                ? l10n.settingsCookiesNotSet
                : settings.cookiesFilePath,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (settings.cookiesFilePath.isNotEmpty)
                TextButton(
                  onPressed: () => controller.setCookiesFilePath(''),
                  child: Text(l10n.settingsClear),
                ),
              IconButton(
                icon: const Icon(Icons.upload_file_outlined),
                onPressed: _pickCookiesFile,
              ),
            ],
          ),
          onTap: _pickCookiesFile,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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

        const Divider(height: 32),
        _SectionHeader(title: l10n.settingsAppearance),
        ListTile(
          leading: const Icon(Icons.palette_outlined),
          title: Text(l10n.settingsTheme),
          trailing: DropdownButton<ThemeMode>(
            value: settings.themeMode,
            underline: const SizedBox.shrink(),
            items: [
              DropdownMenuItem(value: ThemeMode.system, child: Text(l10n.themeSystem)),
              DropdownMenuItem(value: ThemeMode.light, child: Text(l10n.themeLight)),
              DropdownMenuItem(value: ThemeMode.dark, child: Text(l10n.themeDark)),
            ],
            onChanged: (v) {
              if (v != null) controller.setThemeMode(v);
            },
          ),
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: Text(l10n.settingsLanguage),
          trailing: DropdownButton<String?>(
            value: settings.localeCode,
            underline: const SizedBox.shrink(),
            items: [
              DropdownMenuItem(value: null, child: Text(l10n.langSystem)),
              const DropdownMenuItem(value: 'zh_TW', child: Text('繁體中文')),
              const DropdownMenuItem(value: 'en', child: Text('English')),
            ],
            onChanged: (v) => controller.setLocaleCode(v),
          ),
        ),

        const Divider(height: 32),
        _SectionHeader(title: l10n.settingsEngine),
        ListTile(
          leading: const Icon(Icons.memory_outlined),
          title: Text(l10n.engineVersion),
          subtitle: Text(_engineVersion),
          trailing: FilledButton.tonal(
            onPressed: _updatingEngine ? null : _updateEngine,
            child: Text(_updatingEngine ? l10n.engineUpdating : l10n.engineUpdateNow),
          ),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.autorenew),
          title: Text(l10n.engineAutoUpdate),
          value: settings.autoCheckEngineUpdate,
          onChanged: controller.setAutoCheckEngineUpdate,
        ),

        const Divider(height: 32),
        _SectionHeader(title: l10n.settingsAbout),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(l10n.appVersion),
          subtitle: Text('$_appVersion · GNU GPLv3'),
          trailing: OutlinedButton(
            onPressed: _checkingAppUpdate ? null : _checkAppUpdate,
            child: Text(l10n.checkAppUpdate),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
