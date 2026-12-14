import 'package:flutter_test/flutter_test.dart';
import 'package:omnifetch/data/error_mapper.dart';

void main() {
  group('ErrorMapper.classify', () {
    test('detects DRM protected errors', () {
      expect(
        ErrorMapper.classify('ERROR: This video is DRM protected'),
        AppErrorCode.drmProtected,
      );
    });

    test('detects login / age-restricted / bot verification errors', () {
      expect(
        ErrorMapper.classify('ERROR: Sign in to confirm you’re not a bot'),
        AppErrorCode.loginRequired,
      );
      expect(
        ErrorMapper.classify('ERROR: Sign in to confirm your age'),
        AppErrorCode.loginRequired,
      );
    });

    test('detects geo-blocked videos', () {
      expect(
        ErrorMapper.classify('ERROR: The uploader has not made this video available in your country'),
        AppErrorCode.geoBlocked,
      );
    });

    test('detects unavailable or private videos', () {
      expect(
        ErrorMapper.classify('ERROR: Private video. Sign in if you have been granted access'),
        AppErrorCode.unavailable,
      );
      expect(
        ErrorMapper.classify('ERROR: Unsupported URL: https://example.com'),
        AppErrorCode.unavailable,
      );
    });

    test('detects outdated extractor errors', () {
      expect(
        ErrorMapper.classify('ERROR: Unable to extract uploader id'),
        AppErrorCode.extractorOutdated,
      );
      expect(
        ErrorMapper.classify('HTTP Error 403: Forbidden'),
        AppErrorCode.extractorOutdated,
      );
    });

    test('detects network failures', () {
      expect(
        ErrorMapper.classify('ERROR: Unable to download webpage: timed out'),
        AppErrorCode.network,
      );
    });

    test('detects HTTP 429 rate-limit errors before generic network fallback', () {
      expect(
        ErrorMapper.classify(
          'ERROR: [generic] Unable to download webpage: HTTP Error 429: Too Many Requests',
        ),
        AppErrorCode.rateLimited,
      );
    });

    test('detects missing binary errors', () {
      expect(
        ErrorMapper.classify('yt-dlp binary not found'),
        AppErrorCode.binaryMissing,
      );
    });
  });
}
