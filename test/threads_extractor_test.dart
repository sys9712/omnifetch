import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:omnifetch/engine/threads_extractor.dart';

void main() {
  group('ThreadsExtractor URL detection & parsing', () {
    test('detects threads.com and threads.net URLs and strips tracking query params', () {
      const sampleUrl =
          'https://www.threads.com/@kumamoto_kh/post/DgzYrXLnczQ?xmt=AQG0WbehjvQDei3jYUlLZypW7&slof=1';

      expect(ThreadsExtractor.isThreadsUrl(sampleUrl), isTrue);
      expect(ThreadsExtractor.isThreadsUrl('https://www.threads.net/t/ABC123'), isTrue);
      expect(ThreadsExtractor.isThreadsUrl('https://www.youtube.com/watch?v=123'), isFalse);

      final parsed = ThreadsExtractor.parseUrl(sampleUrl);
      expect(parsed.username, 'kumamoto_kh');
      expect(parsed.shortcode, 'DgzYrXLnczQ');
      expect(parsed.cleanUrl, 'https://www.threads.com/@kumamoto_kh/post/DgzYrXLnczQ');
    });
  });

  group('ThreadsExtractor.parseHtml', () {
    test('extracts video_versions matching shortcode from embedded JSON', () {
      final payload = jsonEncode({
        'require': [
          {
            'post': {
              'code': 'DgzYrXLnczQ',
              'user': {'username': 'kumamoto_kh'},
              'caption': {'text': 'Kumamoto travel reel'},
              'image_versions2': {
                'candidates': [
                  {'url': 'https://cdn.example.com/thumb.jpg'}
                ]
              },
              'video_versions': [
                {
                  'url': 'https://cdn.example.com/sd.mp4',
                  'width': 480,
                  'height': 854,
                },
                {
                  'url': 'https://cdn.example.com/hd.mp4',
                  'width': 1080,
                  'height': 1920,
                },
              ],
            }
          }
        ]
      });

      final html = '<html><body><script type="application/json">$payload</script></body></html>';
      final info = ThreadsExtractor.parseHtml(
        html,
        originalUrl: 'https://www.threads.com/@kumamoto_kh/post/DgzYrXLnczQ',
        shortcode: 'DgzYrXLnczQ',
        fallbackUsername: 'kumamoto_kh',
      );

      expect(info, isNotNull);
      expect(info!.title, 'Kumamoto travel reel');
      expect(info.uploader, '@kumamoto_kh');
      expect(info.thumbnailUrl, 'https://cdn.example.com/thumb.jpg');
      expect(info.url, 'https://cdn.example.com/hd.mp4');
      expect(info.videoFormats.length, 2);
      expect(info.videoFormats.first.height, 1920);
      expect(info.videoFormats.first.directUrl, 'https://cdn.example.com/hd.mp4');
    });

    test('extracts direct video tag from public /embed HTML', () {
      const html = '''
      <html>
        <head>
          <meta property="og:title" content="Embed Clip Title" />
          <meta property="og:image" content="https://cdn.example.com/poster.jpg" />
        </head>
        <body>
          <video src="https://scontent.cdninstagram.com/v/clip.mp4?a=1&amp;b=2"></video>
        </body>
      </html>
      ''';

      final info = ThreadsExtractor.parseHtml(
        html,
        originalUrl: 'https://www.threads.com/@kumamoto_kh/post/DgzYrXLnczQ',
        shortcode: 'DgzYrXLnczQ',
        fallbackUsername: 'kumamoto_kh',
      );

      expect(info, isNotNull);
      expect(info!.title, 'Embed Clip Title');
      expect(info.url, 'https://scontent.cdninstagram.com/v/clip.mp4?a=1&b=2');
      expect(info.videoFormats.single.directUrl, info.url);
    });
  });
}
