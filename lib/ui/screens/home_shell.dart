import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnifetch/l10n/app_localizations.dart';
import 'package:omnifetch/state/providers.dart';
import 'package:omnifetch/state/share_intent_service.dart';
import 'package:omnifetch/ui/screens/discover_screen.dart';
import 'package:omnifetch/ui/screens/history_screen.dart';
import 'package:omnifetch/ui/screens/queue_screen.dart';
import 'package:omnifetch/ui/screens/settings_screen.dart';
import 'package:omnifetch/ui/theme/app_tokens.dart';
import 'package:omnifetch/ui/widgets/ambient_backdrop.dart';

enum _EngineGateState { checking, ready, failed }

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  String? _clipboardUrl;
  String? _lastDismissedClipboardUrl;
  bool _isAutoUpdatingEngine = false;
  _EngineGateState _gateState = _EngineGateState.checking;
  String? _gateErrorDetail;
  StreamSubscription<String>? _shareSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bootstrapServices();
  }

  static bool _isValidVersion(String? version) {
    if (version == null) return false;
    final trimmed = version.trim();
    return trimmed.isNotEmpty &&
        trimmed != 'Not installed' &&
        trimmed != 'Unknown';
  }

  Future<void> _bootstrapServices() async {
    await _ensureEngineReady();

    final shareService = ref.read(shareIntentServiceProvider);
    _shareSub = shareService.sharedUrls.listen((url) {
      if (!mounted) return;
      setState(() => _selectedIndex = 0);
      ref.read(pendingAnalyzeUrlProvider.notifier).state = url;
    });
    await shareService.initialize();

    await _checkClipboard();
  }

  /// Ensures yt-dlp is downloaded & verified before unlocking the main UI.
  /// - First run: automatically downloads yt-dlp and verifies its version.
  /// - If download or verification fails: stays on the warning gate screen.
  /// - Subsequent runs: verifies engine exists, unlocks immediately, and
  ///   silently checks for updates every 24h in background.
  Future<void> _ensureEngineReady({bool forceDownload = false}) async {
    if (mounted) {
      setState(() {
        _gateState = _EngineGateState.checking;
        _gateErrorDetail = null;
      });
    }

    final db = ref.read(appDatabaseProvider);
    final engine = ref.read(downloaderEngineProvider);

    try {
      await engine.initialize();
      final setupDone = (await db.getSetting('engineInitialSetupDone')) == 'true';

      if (!setupDone || forceDownload) {
        final updateResult = await engine.updateEngine();
        final verifiedVersion = await engine.getEngineVersion();
        final finalVersion = _isValidVersion(verifiedVersion)
            ? verifiedVersion
            : updateResult.version;

        if (!_isValidVersion(finalVersion)) {
          throw Exception('yt-dlp verification failed after download');
        }

        await db.setSetting('engineInitialSetupDone', 'true');
        await db.setSetting(
          'lastEngineUpdateCheckAt',
          DateTime.now().toIso8601String(),
        );

        if (!mounted) return;
        ref.read(engineVersionProvider.notifier).state = finalVersion;
        setState(() => _gateState = _EngineGateState.ready);
        return;
      }

      // Subsequent run: verify engine binary is still intact.
      final existingVersion = await engine.getEngineVersion();
      if (_isValidVersion(existingVersion)) {
        if (!mounted) return;
        ref.read(engineVersionProvider.notifier).state = existingVersion;
        setState(() => _gateState = _EngineGateState.ready);
        unawaited(_backgroundPeriodicUpdateCheck());
        return;
      }

      // Binary missing on subsequent run: attempt automatic re-download.
      final updateResult = await engine.updateEngine();
      final verifiedVersion = await engine.getEngineVersion();
      final finalVersion = _isValidVersion(verifiedVersion)
          ? verifiedVersion
          : updateResult.version;
      if (!_isValidVersion(finalVersion)) {
        throw Exception('yt-dlp binary missing and re-download failed');
      }

      await db.setSetting(
        'lastEngineUpdateCheckAt',
        DateTime.now().toIso8601String(),
      );
      if (!mounted) return;
      ref.read(engineVersionProvider.notifier).state = finalVersion;
      setState(() => _gateState = _EngineGateState.ready);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _gateState = _EngineGateState.failed;
        _gateErrorDetail = e.toString();
      });
    }
  }

  Future<void> _backgroundPeriodicUpdateCheck() async {
    final db = ref.read(appDatabaseProvider);
    final engine = ref.read(downloaderEngineProvider);

    try {
      final autoCheckSetting = await db.getSetting('autoCheckEngineUpdate');
      if (autoCheckSetting == 'false') return;

      final lastCheckRaw = await db.getSetting('lastEngineUpdateCheckAt');
      if (lastCheckRaw != null && lastCheckRaw.isNotEmpty) {
        final lastCheck = DateTime.tryParse(lastCheckRaw);
        if (lastCheck != null &&
            DateTime.now().difference(lastCheck) < const Duration(hours: 24)) {
          return;
        }
      }

      if (!mounted) return;
      setState(() => _isAutoUpdatingEngine = true);
      final result = await engine.updateEngine();
      await db.setSetting(
        'lastEngineUpdateCheckAt',
        DateTime.now().toIso8601String(),
      );

      if (!mounted) return;
      ref.read(engineVersionProvider.notifier).state = result.version;
      if (result.updated) {
        final l10n = AppLocalizations.of(context);
        if (l10n != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${l10n.engineVersion}: ${result.version}'),
            ),
          );
        }
      }
    } catch (_) {
      // Periodic background check is non-fatal when engine is already installed.
    } finally {
      if (mounted) {
        setState(() => _isAutoUpdatingEngine = false);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _gateState == _EngineGateState.ready) {
      _checkClipboard();
    }
  }

  Future<void> _checkClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text?.trim() ?? '';
      final url = ShareIntentService.extractFirstUrl(text);
      if (url != null && url != _lastDismissedClipboardUrl && mounted) {
        setState(() => _clipboardUrl = url);
      }
    } catch (_) {
      // Ignore clipboard permission errors on headless/restricted environments.
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _shareSub?.cancel();
    super.dispose();
  }

  Widget _buildEngineGateScreen(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final isChecking = _gateState == _EngineGateState.checking;

    return OmniAmbientBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppMaxWidths.gateCard),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    OmniSemanticColors.of(context).cardRadius,
                  ),
                  side: BorderSide(
                    color: isChecking
                        ? theme.colorScheme.outlineVariant
                        : theme.colorScheme.error,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isChecking)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/app_icon.png',
                            width: 64,
                            height: 64,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.downloading_rounded,
                              size: 56,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        )
                      else
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 56,
                          color: theme.colorScheme.error,
                        ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.appTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isChecking
                            ? l10n.engineSetupTitle
                            : l10n.engineRequiredTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isChecking
                            ? l10n.engineSetupDesc
                            : l10n.engineRequiredDesc,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      if (isChecking) ...[
                        const LinearProgressIndicator(),
                      ] else ...[
                        if (_gateErrorDetail != null &&
                            _gateErrorDetail!.isNotEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _gateErrorDetail!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onErrorContainer,
                                fontFamily: 'monospace',
                              ),
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () =>
                                _ensureEngineReady(forceDownload: true),
                            icon: const Icon(Icons.download_rounded),
                            label: Text(l10n.engineDownloadRetry),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_gateState != _EngineGateState.ready) {
      return _buildEngineGateScreen(context, l10n);
    }

    final tasks = ref.watch(downloadQueueProvider);
    final activeCount = tasks.where((t) => t.isActive).length;
    final isWide =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.navigationRail;

    final screens = [
      DiscoverScreen(
        onNavigateToQueue: () => setState(() => _selectedIndex = 1),
      ),
      const QueueScreen(),
      const HistoryScreen(),
      const SettingsScreen(),
    ];

    final body = Column(
      children: [
        if (_isAutoUpdatingEngine)
          Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.secondaryContainer,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.engineUpdating,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                        ),
                  ),
                ),
              ],
            ),
          ),
        if (_clipboardUrl != null)
          MaterialBanner(
            leading: const Icon(Icons.content_paste_go),
            content: Text(
              '${l10n.clipboardDetected}\n$_clipboardUrl',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _lastDismissedClipboardUrl = _clipboardUrl;
                    _clipboardUrl = null;
                  });
                },
                child: Text(l10n.dismiss),
              ),
              FilledButton.tonal(
                onPressed: () {
                  final url = _clipboardUrl!;
                  setState(() {
                    _lastDismissedClipboardUrl = url;
                    _clipboardUrl = null;
                    _selectedIndex = 0;
                  });
                  ref.read(pendingAnalyzeUrlProvider.notifier).state = url;
                },
                child: Text(l10n.clipboardUse),
              ),
            ],
          ),
        Expanded(
          child: IndexedStack(
            index: _selectedIndex,
            children: screens,
          ),
        ),
      ],
    );

    if (isWide) {
      return OmniAmbientBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Row(
            children: [
              NavigationRail(
                minWidth: 88,
                selectedIndex: _selectedIndex,
                onDestinationSelected: (i) => setState(() => _selectedIndex = i),
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/app_icon.png',
                          width: 38,
                          height: 38,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.downloading_rounded,
                            size: 32,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          l10n.appTitle,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                destinations: [
                  NavigationRailDestination(
                    icon: const Icon(Icons.download_outlined),
                    selectedIcon: const Icon(Icons.download),
                    label: Text(l10n.navDiscover),
                  ),
                  NavigationRailDestination(
                    icon: Badge(
                      isLabelVisible: activeCount > 0,
                      label: Text('$activeCount'),
                      child: const Icon(Icons.queue_outlined),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: activeCount > 0,
                      label: Text('$activeCount'),
                      child: const Icon(Icons.queue),
                    ),
                    label: Text(l10n.navQueue),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.history_outlined),
                    selectedIcon: const Icon(Icons.history),
                    label: Text(l10n.navHistory),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.settings_outlined),
                    selectedIcon: const Icon(Icons.settings),
                    label: Text(l10n.navSettings),
                  ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }

    return OmniAmbientBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.appTitle),
        ),
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.download_outlined),
              selectedIcon: const Icon(Icons.download),
              label: l10n.navDiscover,
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: activeCount > 0,
                label: Text('$activeCount'),
                child: const Icon(Icons.queue_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: activeCount > 0,
                label: Text('$activeCount'),
                child: const Icon(Icons.queue),
              ),
              label: l10n.navQueue,
            ),
            NavigationDestination(
              icon: const Icon(Icons.history_outlined),
              selectedIcon: const Icon(Icons.history),
              label: l10n.navHistory,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
