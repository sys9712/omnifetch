import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.hasUpdate,
    this.releaseUrl,
  });

  final String currentVersion;
  final String latestVersion;
  final bool hasUpdate;
  final String? releaseUrl;
}

/// Checks GitHub Releases for newer OmniFetch app versions.
class AppUpdateService {
  AppUpdateService({
    Dio? dio,
    this.repoSlug = 'omnifetch/omnifetch',
  }) : _dio = dio ?? Dio();

  final Dio _dio;
  final String repoSlug;

  Future<String> getCurrentVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return info.version;
    } catch (_) {
      return '1.0.0';
    }
  }

  Future<AppUpdateInfo> checkForUpdates() async {
    final current = await getCurrentVersion();
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'https://api.github.com/repos/$repoSlug/releases/latest',
        options: Options(headers: {'Accept': 'application/vnd.github+json'}),
      );
      final tag = (res.data?['tag_name']?.toString() ?? '').replaceFirst(RegExp(r'^v'), '');
      final htmlUrl = res.data?['html_url']?.toString();
      final hasUpdate = tag.isNotEmpty && _isNewer(tag, current);
      return AppUpdateInfo(
        currentVersion: current,
        latestVersion: tag.isEmpty ? current : tag,
        hasUpdate: hasUpdate,
        releaseUrl: htmlUrl,
      );
    } catch (_) {
      return AppUpdateInfo(
        currentVersion: current,
        latestVersion: current,
        hasUpdate: false,
      );
    }
  }

  bool _isNewer(String latest, String current) {
    final l = latest.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final c = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final len = l.length > c.length ? l.length : c.length;
    for (var i = 0; i < len; i++) {
      final lv = i < l.length ? l[i] : 0;
      final cv = i < c.length ? c[i] : 0;
      if (lv > cv) return true;
      if (lv < cv) return false;
    }
    return false;
  }
}
