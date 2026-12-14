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

    test('extracts video from nested quoted_post in embedded JSON', () {
      final payload = jsonEncode({
        'data': {
          'post': {
            'code': 'QuoteCode1',
            'user': {'username': 'reposter'},
            'caption': {'text': 'Check out this clip'},
            'text_post_app_info': {
              'share_info': {
                'quoted_post': {
                  'video_versions': [
                    {
                      'url': 'https://scontent.cdninstagram.com/quoted.mp4',
                      'width': 720,
                      'height': 1280,
                    },
                  ],
                },
              },
            },
          },
        },
      });

      final html =
          '<html><body><script type="application/json" data-sjs>$payload</script></body></html>';
      final info = ThreadsExtractor.parseHtml(
        html,
        originalUrl: 'https://www.threads.com/@reposter/post/QuoteCode1',
        shortcode: 'QuoteCode1',
        fallbackUsername: 'reposter',
      );

      expect(info, isNotNull);
      expect(info!.title, 'Check out this clip');
      expect(info.url, 'https://scontent.cdninstagram.com/quoted.mp4');
      expect(info.videoFormats.single.height, 1280);
    });

    test('falls back to escaped CDN MP4 regex when JSON is malformed', () {
      const html = r'''
      <html><body>
        <script type="application/json">{"broken": [ {"url":"https:\/\/scontent-tpe1-1.cdninstagram.com\/o1\/v\/clip.mp4?a=1\u0026b=2"}</script>
      </body></html>
      ''';

      final info = ThreadsExtractor.parseHtml(
        html,
        originalUrl: 'https://www.threads.com/@kumamoto_kh/post/DgzYrXLnczQ',
        shortcode: 'DgzYrXLnczQ',
        fallbackUsername: 'kumamoto_kh',
      );

      expect(info, isNotNull);
      expect(
        info!.url,
        'https://scontent-tpe1-1.cdninstagram.com/o1/v/clip.mp4?a=1&b=2',
      );
    });
  });

  group('ThreadsExtractor.parseNetscapeCookies', () {
    test('extracts Threads and Instagram cookies including HttpOnly entries', () {
      const cookiesTxt = '''
# Netscape HTTP Cookie File
.youtube.com\tTRUE\t/\tTRUE\t0\tVISITOR_INFO\tabc
#HttpOnly_.threads.com\tTRUE\t/\tTRUE\t0\tsessionid\tsecret123
.threads.net\tTRUE\t/\tTRUE\t0\tcsrftoken\ttok456
.instagram.com\tTRUE\t/\tTRUE\t0\tds_user_id\t999
''';

      final header = ThreadsExtractor.parseNetscapeCookies(cookiesTxt);
      expect(header, isNotNull);
      expect(header, contains('sessionid=secret123'));
      expect(header, contains('csrftoken=tok456'));
      expect(header, contains('ds_user_id=999'));
      expect(header, isNot(contains('VISITOR_INFO')));
    });
  });
}
