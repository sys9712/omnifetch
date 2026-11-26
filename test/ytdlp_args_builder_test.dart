import 'package:flutter_test/flutter_test.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/engine/ytdlp_args_builder.dart';

void main() {
  group('YtDlpArgsBuilder.buildDownloadArgs', () {
    test('builds video download arguments with specific formatId and container', () {
      const request = DownloadRequest(
        url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        title: 'Test Video',
        mode: DownloadMode.video,
        outputDir: '/tmp/downloads',
        formatId: '137',
        videoContainer: VideoContainer.mkv,
      );

      final args = YtDlpArgsBuilder.buildDownloadArgs(
        request,
        ffmpegLocation: '/opt/bin',
      );

      expect(args, containsAllInOrder(['-f', '137+bestaudio/best']));
      expect(args, containsAllInOrder(['--merge-output-format', 'mkv']));
      expect(args, containsAllInOrder(['--ffmpeg-location', '/opt/bin']));
      expect(args, contains('--continue'));
      expect(args, contains('--part'));
      expect(args, contains('--add-metadata'));
      expect(args.last, 'https://www.youtube.com/watch?v=dQw4w9WgXcQ');
    });

    test('builds audio extraction arguments with thumbnail and metadata', () {
      const request = DownloadRequest(
        url: 'https://soundcloud.com/artist/track',
        title: 'Track',
        mode: DownloadMode.audio,
        outputDir: '/tmp/music',
        audioFormat: AudioFormat.flac,
        embedThumbnail: true,
        embedMetadata: true,
      );

      final args = YtDlpArgsBuilder.buildDownloadArgs(request);

      expect(args, contains('-x'));
      expect(args, containsAllInOrder(['--audio-format', 'flac']));
      expect(args, contains('--embed-thumbnail'));
      expect(args, contains('--add-metadata'));
    });

    test('includes optional v2 cookies and proxy when supplied', () {
      const request = DownloadRequest(
        url: 'https://example.com/v',
        title: 'V',
        mode: DownloadMode.video,
        outputDir: '/tmp/out',
        cookiesFile: '/tmp/cookies.txt',
        proxyUrl: 'http://127.0.0.1:7890',
      );

      final args = YtDlpArgsBuilder.buildDownloadArgs(request);
      expect(args, containsAllInOrder(['--cookies', '/tmp/cookies.txt']));
      expect(args, containsAllInOrder(['--proxy', 'http://127.0.0.1:7890']));
    });
  });

  group('YtDlpArgsBuilder.parseOutputLine', () {
    test('parses structured download progress line', () {
      const line = 'OMNI_PROG|downloading|5242880|10485760|NA|2.50MiB/s|00:02';
      final event = YtDlpArgsBuilder.parseOutputLine('task-1', line);

      expect(event, isNotNull);
      expect(event!.type, DownloadEventType.progress);
      expect(event.progress, closeTo(0.5, 0.001));
      expect(event.downloadedBytes, 5242880);
      expect(event.totalBytes, 10485760);
      expect(event.speedText, '2.50MiB/s');
      expect(event.etaText, '00:02');
    });

    test('parses finished progress status as postProcessing', () {
      const line = 'OMNI_PROG|finished|10485760|10485760|NA|NA|NA';
      final event = YtDlpArgsBuilder.parseOutputLine('task-1', line);

      expect(event, isNotNull);
      expect(event!.type, DownloadEventType.postProcessing);
      expect(event.progress, closeTo(0.99, 0.001));
    });

    test('parses final filepath print line as completed', () {
      const line = 'OMNI_FILE|/tmp/downloads/My Video [abc123].mp4';
      final event = YtDlpArgsBuilder.parseOutputLine('task-1', line);

      expect(event, isNotNull);
      expect(event!.type, DownloadEventType.completed);
      expect(event.progress, 1.0);
      expect(event.outputPath, '/tmp/downloads/My Video [abc123].mp4');
    });

    test('parses merger log line as postProcessing', () {
      final event = YtDlpArgsBuilder.parseOutputLine(
        'task-1',
        '[Merger] Merging formats into "test.mp4"',
      );
      expect(event?.type, DownloadEventType.postProcessing);
    });
  });
}
