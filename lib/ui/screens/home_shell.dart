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
  StreamSubscription<String>? _shareSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bootstrapServices();
  }

  Future<void> _bootstrapServices() async {
    final engine = ref.read(downloaderEngineProvider);
    try {
      await engine.initialize();
    } catch (_) {
      // Non-fatal; user can update engine from Settings.
    }

    unawaited(_autoUpdateEngineIfNeeded());

    final shareService = ref.read(shareIntentServiceProvider);
    _shareSub = shareService.sharedUrls.listen((url) {
      if (!mounted) return;
      setState(() => _selectedIndex = 0);
      ref.read(pendingAnalyzeUrlProvider.notifier).state = url;
    });
    await shareService.initialize();

    await _checkClipboard();
  }

  Future<void> _autoUpdateEngineIfNeeded() async {
    final db = ref.read(appDatabaseProvider);
    final engine = ref.read(downloaderEngineProvider);

    try {
      final lastCheckRaw = await db.getSetting('lastEngineUpdateCheckAt');
      final autoCheckSetting = await db.getSetting('autoCheckEngineUpdate');
      final autoCheckEnabled = autoCheckSetting != 'false';
      final isFirstLaunch = lastCheckRaw == null || lastCheckRaw.isEmpty;

      var shouldUpdate = isFirstLaunch;
      if (!shouldUpdate && autoCheckEnabled) {
        final lastCheck = DateTime.tryParse(lastCheckRaw);
        if (lastCheck == null ||
            DateTime.now().difference(lastCheck) >= const Duration(hours: 24)) {
          shouldUpdate = true;
        }
      }

      if (!shouldUpdate || !mounted) return;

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
      // Non-fatal on offline first launch; user can still retry manually in Settings.
    } finally {
      if (mounted) {
        setState(() => _isAutoUpdatingEngine = false);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tasks = ref.watch(downloadQueueProvider);
    final activeCount = tasks.where((t) => t.isActive).length;
    final isWide = MediaQuery.sizeOf(context).width >= 720;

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
      return Scaffold(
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
                    Icon(
                      Icons.downloading_rounded,
                      size: 32,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 4),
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
      );
    }

    return Scaffold(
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
    );
  }
}
