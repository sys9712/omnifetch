import 'package:omnifetch/l10n/app_localizations.dart';

/// Structured error categories mapped from raw yt-dlp / FFmpeg stderr output.
enum AppErrorCode {
  invalidUrl,
  loginRequired,
  geoBlocked,
  unavailable,
  drmProtected,
  extractorOutdated,
  network,
  rateLimited,
  binaryMissing,
  unknown,
}

/// Maps raw engine error text into a user-friendly [AppErrorCode].
class ErrorMapper {
  const ErrorMapper._();

  static AppErrorCode classify(String rawError) {
    final lower = rawError.toLowerCase();

    if (lower.contains('drm') ||
        lower.contains('widevine') ||
        lower.contains('fairplay') ||
        lower.contains('playready') ||
        lower.contains('this video is drm protected')) {
      return AppErrorCode.drmProtected;
    }

    if (lower.contains('http error 429') ||
        lower.contains('status=429') ||
        lower.contains('too many requests') ||
        lower.contains('rate limit') ||
        lower.contains('rate-limit')) {
      return AppErrorCode.rateLimited;
    }

    if (lower.contains('sign in to confirm') ||
        lower.contains('confirm your age') ||
        lower.contains('login required') ||
        lower.contains('cookies-from-browser') ||
        lower.contains('members-only') ||
        lower.contains('requires authentication') ||
        lower.contains('not a bot')) {
      return AppErrorCode.loginRequired;
    }

    if (lower.contains('not available in your country') ||
        lower.contains('not made this video available in your country') ||
        lower.contains('geo-restricted') ||
        lower.contains('geo restricted') ||
        lower.contains('blocked it in your country')) {
      return AppErrorCode.geoBlocked;
    }

    if (lower.contains('private video') ||
        lower.contains('video unavailable') ||
        lower.contains('has been removed') ||
        lower.contains('account associated with this video has been terminated') ||
        lower.contains('http error 404') ||
        lower.contains('unsupported url')) {
      return AppErrorCode.unavailable;
    }

    if (lower.contains('unable to extract') ||
        lower.contains('signature extraction failed') ||
        lower.contains('nsig extraction failed') ||
        lower.contains('http error 403')) {
      return AppErrorCode.extractorOutdated;
    }

    if (lower.contains('no such file or directory') ||
        lower.contains('binary not found') ||
        lower.contains('ffmpeg not found') ||
        lower.contains('yt-dlp not found')) {
      return AppErrorCode.binaryMissing;
    }

    if (lower.contains('timed out') ||
        lower.contains('connection reset') ||
        lower.contains('connection refused') ||
        lower.contains('failed to resolve') ||
        lower.contains('unable to download webpage') ||
        lower.contains('network is unreachable') ||
        lower.contains('temporary failure in name resolution')) {
      return AppErrorCode.network;
    }

    return AppErrorCode.unknown;
  }

  static String localizedMessage(
    AppLocalizations l10n,
    AppErrorCode code, {
    String? detail,
  }) {
    switch (code) {
      case AppErrorCode.invalidUrl:
        return l10n.errorInvalidUrl;
      case AppErrorCode.loginRequired:
        return l10n.errorLoginRequired;
      case AppErrorCode.geoBlocked:
        return l10n.errorGeoBlocked;
      case AppErrorCode.unavailable:
        return l10n.errorUnavailable;
      case AppErrorCode.drmProtected:
        return l10n.errorDrmProtected;
      case AppErrorCode.extractorOutdated:
        return l10n.errorExtractorOutdated;
      case AppErrorCode.network:
        return l10n.errorNetwork;
      case AppErrorCode.rateLimited:
        return l10n.errorRateLimited;
      case AppErrorCode.binaryMissing:
        return l10n.errorBinaryMissing;
      case AppErrorCode.unknown:
        return l10n.errorUnknown(detail?.trim().isNotEmpty == true ? detail!.trim() : 'Unknown error');
    }
  }
}
