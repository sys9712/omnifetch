import 'dart:io';

import 'package:dio/dio.dart';
import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manages self-downloading and self-updating yt-dlp, FFmpeg, and FFprobe
/// binaries on Desktop (Windows / macOS / Linux) so app installers stay ultra-lightweight.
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

  /// Copies any optionally bundled binaries next to the app executable into
  /// the writable support directory if present.
  Future<void> ensureBinariesReady() async {
    final binDir = await getBinDirectory();
    final bundledBinDir = _locateBundledBinDir();
    if (bundledBinDir == null) return;

    for (final name in [ytDlpFileName, ffmpegFileName, ffprobeFileName]) {
      final target = File(p.join(binDir.path, name));
      final bundled = File(p.join(bundledBinDir.path, name));
      if (!await target.exists() && await bundled.exists()) {
        await bundled.copy(target.path);
        await _makeExecutableIfUnix(target.path);
      }
    }
  }

  /// Resolves yt-dlp path from user bin dir, bundled dir, or system PATH.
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

  /// Resolves FFmpeg/FFprobe directory for `--ffmpeg-location`, or null if on PATH.
  Future<String?> resolveFfmpegLocation() async {
    final binDir = await getBinDirectory();
    final localFfmpeg = File(p.join(binDir.path, ffmpegFileName));
    final localFfprobe = File(p.join(binDir.path, ffprobeFileName));
    if (await localFfmpeg.exists() && await localFfprobe.exists()) {
      return binDir.path;
    }

    final bundled = _locateBundledBinDir();
    if (bundled != null) {
      final bundledFfmpeg = File(p.join(bundled.path, ffmpegFileName));
      final bundledFfprobe = File(p.join(bundled.path, ffprobeFileName));
      if (await bundledFfmpeg.exists() && await bundledFfprobe.exists()) {
        return bundled.path;
      }
    }

    return null;
  }

  /// Checks whether both FFmpeg and FFprobe are available locally or on PATH.
  Future<bool> hasFfmpegAndFfprobe() async {
    if (await resolveFfmpegLocation() != null) return true;
    final sysFfmpeg = await _which(ffmpegFileName);
    final sysFfprobe = await _which(ffprobeFileName);
    return sysFfmpeg != null && sysFfprobe != null;
  }

  /// Automatically downloads static FFmpeg & FFprobe for the current desktop OS
  /// if not already installed.
  Future<void> ensureFfmpegInstalled() async {
    if (await hasFfmpegAndFfprobe()) return;

    final binDir = await getBinDirectory();
    final tempDir = await Directory.systemTemp.createTemp('omnifetch_ffmpeg_');
    try {
      if (Platform.isWindows) {
        final zipPath = p.join(tempDir.path, 'ffmpeg.zip');
        final extractDir = p.join(tempDir.path, 'out');
        await _dio.download(
          'https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip',
          zipPath,
        );
        final res = await Process.run('powershell', [
          '-NoProfile',
          '-Command',
          'Expand-Archive -Path "$zipPath" -DestinationPath "$extractDir" -Force',
        ]);
        if (res.exitCode != 0) {
          throw EngineException(
            AppErrorCode.binaryMissing,
            'Failed to extract FFmpeg on Windows: ${res.stderr}',
          );
        }
        await _copyBinaryFromTree(extractDir, ffmpegFileName, binDir.path);
        await _copyBinaryFromTree(extractDir, ffprobeFileName, binDir.path);
      } else if (Platform.isMacOS) {
        final archRes = await Process.run('uname', ['-m']);
        final arch = archRes.stdout.toString().trim() == 'arm64' ? 'arm64' : 'amd64';
        for (final tool in ['ffmpeg', 'ffprobe']) {
          final zipPath = p.join(tempDir.path, '$tool.zip');
          final extractDir = p.join(tempDir.path, tool);
          await Directory(extractDir).create(recursive: true);
          await _dio.download(
            'https://ffmpeg.martin-riedl.de/redirect/latest/macos/$arch/release/$tool.zip',
            zipPath,
          );
          final res = await Process.run('unzip', ['-o', zipPath, '-d', extractDir]);
          if (res.exitCode != 0) {
            throw EngineException(
              AppErrorCode.binaryMissing,
              'Failed to extract $tool on macOS: ${res.stderr}',
            );
          }
          await _copyBinaryFromTree(extractDir, tool, binDir.path);
        }
      } else {
        // Linux x64 static build
        final tarPath = p.join(tempDir.path, 'ffmpeg.tar.xz');
        final extractDir = p.join(tempDir.path, 'out');
        await Directory(extractDir).create(recursive: true);
        await _dio.download(
          'https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-linux64-gpl.tar.xz',
          tarPath,
        );
        final res = await Process.run('tar', ['-xf', tarPath, '-C', extractDir]);
        if (res.exitCode != 0) {
          throw EngineException(
            AppErrorCode.binaryMissing,
            'Failed to extract FFmpeg on Linux: ${res.stderr}',
          );
        }
        await _copyBinaryFromTree(extractDir, ffmpegFileName, binDir.path);
        await _copyBinaryFromTree(extractDir, ffprobeFileName, binDir.path);
      }
    } finally {
      try {
        await tempDir.delete(recursive: true);
      } catch (_) {}
    }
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

  Future<void> _copyBinaryFromTree(
    String rootDir,
    String fileName,
    String destDir,
  ) async {
    final root = Directory(rootDir);
    await for (final entity in root.list(recursive: true, followLinks: false)) {
      if (entity is File && p.basename(entity.path) == fileName) {
        final targetPath = p.join(destDir, fileName);
        await entity.copy(targetPath);
        await _makeExecutableIfUnix(targetPath);
        return;
      }
    }
    throw EngineException(
      AppErrorCode.binaryMissing,
      'Could not find $fileName in downloaded FFmpeg archive',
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
