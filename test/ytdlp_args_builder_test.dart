import 'package:flutter_test/flutter_test.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/engine/ytdlp_args_builder.dart';

void main() {
  group('YtDlpArgsBuilder.buildDownloadArgs', () {
    test('builds video download arguments with paired audio, container, and clean filename', () {
      const request = DownloadRequest(
        url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        title: 'Test Video',
        mode: DownloadMode.video,
        outputDir: '/tmp/downloads',
        formatId: '137',
        audioFormatId: '251',
        videoContainer: VideoContainer.mkv,
        filenameTemplate: FilenameTemplate.title,
      );

      final args = YtDlpArgsBuilder.buildDownloadArgs(
        request,
        ffmpegLocation: '/opt/bin',
      );

      expect(args, containsAllInOrder(['-f', '137+251/best']));
      expect(args, containsAllInOrder(['--merge-output-format', 'mkv']));
      expect(args, containsAllInOrder(['--ffmpeg-location', '/opt/bin']));
      expect(args, containsAllInOrder(['-o', '/tmp/downloads/%(title).120B.%(ext)s']));
      expect(args, contains('--continue'));
      expect(args, contains('--part'));
      expect(args.last, 'https://www.youtube.com/watch?v=dQw4w9WgXcQ');
    });

    test('builds transcode audio arguments with target bitrate', () {
      const request = DownloadRequest(
        url: 'https://soundcloud.com/artist/track',
        title: 'Track',
        mode: DownloadMode.audio,
        outputDir: '/tmp/music',
        audioStrategy: AudioDownloadStrategy.transcode,
        audioFormat: AudioFormat.mp3,
        audioBitrateKbps: 320,
        embedThumbnail: true,
        embedMetadata: true,
      );

      final args = YtDlpArgsBuilder.buildDownloadArgs(request);

      expect(args, contains('-x'));
      expect(args, containsAllInOrder(['--audio-format', 'mp3']));
      expect(args, containsAllInOrder(['--audio-quality', '320K']));
      expect(args, contains('--embed-thumbnail'));
      expect(args, contains('--add-metadata'));
    });

    test('builds original audio stream arguments without transcoding', () {
      const request = DownloadRequest(
        url: 'https://www.youtube.com/watch?v=abc',
        title: 'Direct Audio',
        mode: DownloadMode.audio,
        outputDir: '/tmp/music',
        audioStrategy: AudioDownloadStrategy.originalStream,
        audioFormatId: '251',
      );

      final args = YtDlpArgsBuilder.buildDownloadArgs(request);

      expect(args, containsAllInOrder(['-f', '251']));
      expect(args, isNot(contains('-x')));
      expect(args, isNot(contains('--audio-format')));
    });

    test('includes subtitles, clip sections, cookies, and proxy when supplied', () {
      const request = DownloadRequest(
        url: 'https://example.com/v',
        title: 'V',
        mode: DownloadMode.video,
        outputDir: '/tmp/out',
        subtitleLangs: ['zh-Hant', 'en'],
        embedSubtitles: true,
        clipStart: '01:20',
        clipEnd: '03:45',
        cookiesFile: '/tmp/cookies.txt',
        proxyUrl: 'http://127.0.0.1:7890',
      );

      final args = YtDlpArgsBuilder.buildDownloadArgs(request);
      expect(args, contains('--write-subs'));
      expect(args, containsAllInOrder(['--sub-langs', 'zh-Hant,en']));
      expect(args, contains('--embed-subs'));
      expect(args, containsAllInOrder(['--download-sections', '*01:20-03:45']));
      expect(args, contains('--force-keyframes-at-cuts'));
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
      const line = 'OMNI_FILE|/tmp/downloads/My Video.mp4';
      final event = YtDlpArgsBuilder.parseOutputLine('task-1', line);

      expect(event, isNotNull);
      expect(event!.type, DownloadEventType.completed);
      expect(event.progress, 1.0);
      expect(event.outputPath, '/tmp/downloads/My Video.mp4');
    });

    test('parses merger log line as postProcessing with rawLogLine', () {
      final event = YtDlpArgsBuilder.parseOutputLine(
        'task-1',
        '[Merger] Merging formats into "test.mp4"',
      );
      expect(event?.type, DownloadEventType.postProcessing);
      expect(event?.rawLogLine, contains('[Merger]'));
    });

    test('parses regular info lines as log events', () {
      final event = YtDlpArgsBuilder.parseOutputLine(
        'task-1',
        '[youtube] Extracting URL: https://youtube.com/watch?v=123',
      );
      expect(event?.type, DownloadEventType.log);
      expect(event?.rawLogLine, contains('[youtube]'));
    });
  });
}
