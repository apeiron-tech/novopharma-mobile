import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:novopharma/utils/video_source.dart';
import 'package:novopharma/widgets/app_youtube_player.dart';
import 'package:novopharma/widgets/video_ratio.dart';

VideoSource _source(String url) => VideoSource.parse(url)!;

Future<double> _resolve(String url, http.Response response) =>
    http.runWithClient(
      () => resolveVideoRatio(_source(url)),
      () => MockClient((_) async => response),
    );

void main() {
  test('a /shorts/ link is vertical without asking', () async {
    final ratio = await http.runWithClient(
      () => resolveVideoRatio(_source('https://youtube.com/shorts/aaaaaaaaaa1')),
      () => MockClient((_) async => fail('no request expected')),
    );
    expect(ratio, 9 / 16);
  });

  test('a short shared as a plain link is asked about as a short', () async {
    late Uri asked;
    final ratio = await http.runWithClient(
      () => resolveVideoRatio(_source('https://youtu.be/aaaaaaaaaa2')),
      () => MockClient((request) async {
        asked = request.url;
        return http.Response('{"width":113,"height":200}', 200);
      }),
    );
    expect(ratio, closeTo(9 / 16, 0.01));
    expect(asked.host, 'www.youtube.com');
    expect(
      asked.queryParameters['url'],
      'https://www.youtube.com/shorts/aaaaaaaaaa2',
    );
  });

  test('landscape videos keep 16:9, and so does anything unknown', () async {
    expect(
      await _resolve(
        'https://youtu.be/aaaaaaaaaa3',
        http.Response('{"width":200,"height":150}', 200),
      ),
      kDefaultVideoRatio,
    );
    for (final bad in [
      http.Response('Unauthorized', 401),
      http.Response('not json', 200),
      http.Response('{}', 200),
    ]) {
      expect(
        await _resolve('https://youtu.be/aaaaaaaaaa4', bad),
        kDefaultVideoRatio,
      );
    }
    // A failure is not remembered.
    expect(
      await _resolve(
        'https://youtu.be/aaaaaaaaaa4',
        http.Response('{"width":113,"height":200}', 200),
      ),
      lessThan(1),
    );
  });

  test('vertical Vimeo videos are recognised, unlisted ones included', () async {
    expect(
      await _resolve(
        'https://vimeo.com/123/abc',
        http.Response('{"width":240,"height":426}', 200),
      ),
      lessThan(1),
    );
    expect(
      _source('https://vimeo.com/123/abc').oEmbedUri!.queryParameters['url'],
      'https://vimeo.com/123/abc',
    );
  });

  group('PlayerFrame', () {
    const video = Key('video');

    Future<Size> sizeOf(
      WidgetTester tester,
      double ratio, {
      required Size screen,
      required bool inPage,
    }) async {
      tester.view
        ..physicalSize = screen
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const child = SizedBox.expand(key: video);
      final frame = PlayerFrame(aspectRatio: ratio, child: child);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery.fromView(
            view: tester.view,
            child: inPage
                ? SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [frame],
                    ),
                  )
                : Center(child: frame),
          ),
        ),
      );
      return tester.getSize(find.byKey(video));
    }

    testWidgets('fills the width with a vertical video in a viewer', (t) async {
      final size = await sizeOf(
        t,
        9 / 16,
        screen: const Size(390, 844),
        inPage: false,
      );
      expect(size.width, 374);
      expect(size.height, closeTo(374 * 16 / 9, 0.5));
    });

    testWidgets('leaves room to scroll past it in a page', (t) async {
      final size = await sizeOf(
        t,
        9 / 16,
        screen: const Size(390, 844),
        inPage: true,
      );
      expect(size.height, lessThanOrEqualTo(844 * 0.7));
      expect(size.width / size.height, closeTo(9 / 16, 0.001));
    });

    testWidgets('does not change landscape videos', (t) async {
      for (final screen in const [Size(390, 844), Size(844, 390)]) {
        final size = await sizeOf(t, 16 / 9, screen: screen, inPage: true);
        expect(size.width, screen.width - 16);
        expect(size.height, closeTo(size.width * 9 / 16, 0.5));
      }
    });
  });

  testWidgets('PortraitLock releases only with the last holder', (t) async {
    final calls = <List<dynamic>>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setPreferredOrientations') {
          calls.add(call.arguments as List<dynamic>);
        }
        return null;
      },
    );
    Widget nested({required bool outer, required bool inner}) => PortraitLock(
      enabled: outer,
      child: PortraitLock(enabled: inner, child: const SizedBox()),
    );
    await t.pumpWidget(nested(outer: true, inner: false));
    await t.pumpWidget(nested(outer: true, inner: true));
    await t.pumpWidget(nested(outer: true, inner: false));
    expect(calls, [
      ['DeviceOrientation.portraitUp'],
    ]);
    await t.pumpWidget(const SizedBox());
    expect(calls.last, isEmpty);
    expect(calls, hasLength(2));
  });
}
