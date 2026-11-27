import 'dart:io';

import 'package:dio/dio.dart';
import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manages bundled and user-updatable yt-dlp & FFmpeg binaries on Desktop
/// (Windows / macOS / Linux).
class DesktopBinaryManager {
  DesktopBinaryManager({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;
  static const String _ytDlpReleasesApi =
      'https://api.github.com/repos/yt-dlp/yt-dlp/releases/latest';

  Future<Directory> getBinDirectory() async {
    final supportDir = await getApplicationSupportDirectory();
    final binDir = Directory(p.join(supportDir.path, 'bin'));
    if (!await binDir.exists()) {
      await binDir.create(recursive: true);
    }
    return binDir;
  }

  String get ytDlpFileName => Platform.isWindows ? 'yt-dlp.exe' : 'yt-dlp';
  String get ffmpegFileName => Platform.isWindows ? 'ffmpeg.exe' : 'ffmpeg';
  String get ffprobeFileName => Platform.isWindows ? 'ffprobe.exe' : 'ffprobe';

  /// Copies bundled binaries next to the app executable into the writable
  /// support directory if not yet present (and refreshes ffmpeg/ffprobe if updated).
  Future<void> ensureBinariesReady() async {
    final binDir = await getBinDirectory();
    final bundledBinDir = _locateBundledBinDir();
    if (bundledBinDir == null) return;

    // Copy yt-dlp only if not yet present so in-app yt-dlp updates are preserved.
    final ytDlpTarget = File(p.join(binDir.path, ytDlpFileName));
    final ytDlpBundled = File(p.join(bundledBinDir.path, ytDlpFileName));
    if (!await ytDlpTarget.exists() && await ytDlpBundled.exists()) {
      await ytDlpBundled.copy(ytDlpTarget.path);
      await _makeExecutableIfUnix(ytDlpTarget.path);
    }

    // Sync both ffmpeg and ffprobe (refresh if missing or bundled size changed).
    for (final name in [ffmpegFileName, ffprobeFileName]) {
      final target = File(p.join(binDir.path, name));
      final bundled = File(p.join(bundledBinDir.path, name));
      if (!await bundled.exists()) continue;
      final needsCopy = !await target.exists() ||
          await target.length() != await bundled.length();
      if (needsCopy) {
        await bundled.copy(target.path);
        await _makeExecutableIfUnix(target.path);
      }
    }
  }

  /// Resolves the best available yt-dlp path:
  /// 1) Writable user bin dir (supports in-app updates)
  /// 2) Bundled app resources dir
  /// 3) System PATH fallback
  Future<String> resolveYtDlpPath() async {
    final binDir = await getBinDirectory();
    final local = File(p.join(binDir.path, ytDlpFileName));
    if (await local.exists()) return local.path;

    final bundled = _locateBundledBinDir();
    if (bundled != null) {
      final bundledFile = File(p.join(bundled.path, ytDlpFileName));
      if (await bundledFile.exists()) return bundledFile.path;
    }

    final systemPath = await _which(ytDlpFileName);
    if (systemPath != null) return systemPath;

    throw const EngineException(
      AppErrorCode.binaryMissing,
      'yt-dlp binary not found',
    );
  }

  /// Resolves FFmpeg directory for `--ffmpeg-location`, or null if on PATH.
  Future<String?> resolveFfmpegLocation() async {
    final binDir = await getBinDirectory();
    final local = File(p.join(binDir.path, ffmpegFileName));
    if (await local.exists()) return binDir.path;

    final bundled = _locateBundledBinDir();
    if (bundled != null) {
      final bundledFile = File(p.join(bundled.path, ffmpegFileName));
      if (await bundledFile.exists()) return bundled.path;
    }

    return null;
  }

  /// Downloads the latest official yt-dlp release binary for the current OS
  /// and atomically replaces the user-local binary.
  Future<EngineUpdateResult> updateYtDlp({String? currentVersion}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _ytDlpReleasesApi,
      options: Options(headers: {'Accept': 'application/vnd.github+json'}),
    );
    final data = response.data;
    if (data == null) {
      throw const EngineException(
        AppErrorCode.network,
        'Failed to fetch yt-dlp release info',
      );
    }

    final latestTag = data['tag_name']?.toString() ?? '';
    if (currentVersion != null &&
        latestTag.isNotEmpty &&
        currentVersion.trim() == latestTag.trim()) {
      return EngineUpdateResult(
        updated: false,
        version: latestTag,
        message: 'Already up to date',
      );
    }

    final assetName = _releaseAssetNameForCurrentPlatform();
    final assets = (data['assets'] as List?) ?? const [];
    String? downloadUrl;
    for (final item in assets) {
      if (item is Map && item['name'] == assetName) {
        downloadUrl = item['browser_download_url']?.toString();
        break;
      }
    }
    if (downloadUrl == null) {
      throw EngineException(
        AppErrorCode.network,
        'No matching yt-dlp release asset ($assetName) found',
      );
    }

    final binDir = await getBinDirectory();
    final targetPath = p.join(binDir.path, ytDlpFileName);
    final tempPath = '$targetPath.download';

    await _dio.download(downloadUrl, tempPath);
    await _makeExecutableIfUnix(tempPath);

    final targetFile = File(targetPath);
    if (await targetFile.exists()) {
      await targetFile.delete();
    }
    await File(tempPath).rename(targetPath);

    return EngineUpdateResult(
      updated: true,
      version: latestTag.isNotEmpty ? latestTag : 'latest',
      message: 'Updated yt-dlp to $latestTag',
    );
  }

  String _releaseAssetNameForCurrentPlatform() {
    if (Platform.isWindows) return 'yt-dlp.exe';
    if (Platform.isMacOS) return 'yt-dlp_macos';
    return 'yt-dlp_linux';
  }

  Directory? _locateBundledBinDir() {
    final exeDir = File(Platform.resolvedExecutable).parent;
    final candidates = <Directory>[
      Directory(p.join(exeDir.path, 'bin')),
      Directory(p.join(exeDir.path, 'data', 'flutter_assets', 'bin')),
      // macOS .app/Contents/MacOS -> ../Resources/bin
      Directory(p.join(exeDir.parent.path, 'Resources', 'bin')),
    ];
    for (final dir in candidates) {
      if (dir.existsSync()) return dir;
    }
    return null;
  }

  Future<void> _makeExecutableIfUnix(String filePath) async {
    if (Platform.isWindows) return;
    await Process.run('chmod', ['+x', filePath]);
  }

  Future<String?> _which(String executable) async {
    final cmd = Platform.isWindows ? 'where' : 'which';
    try {
      final result = await Process.run(cmd, [executable]);
      if (result.exitCode == 0) {
        final lines = result.stdout.toString().trim().split(RegExp(r'\r?\n'));
        if (lines.isNotEmpty && lines.first.trim().isNotEmpty) {
          return lines.first.trim();
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
