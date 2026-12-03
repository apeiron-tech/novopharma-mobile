import 'package:flutter_test/flutter_test.dart';
import 'package:novopharma/utils/video_source.dart';

void main() {
  test('recognises every YouTube link shape', () {
    for (final url in [
      'https://www.youtube.com/watch?v=M7lc1UVf-VE',
      'https://www.youtube.com/watch?app=desktop&v=M7lc1UVf-VE&t=3s',
      'http://youtube.com/watch?v=M7lc1UVf-VE',
      'https://youtu.be/M7lc1UVf-VE?si=abc',
      'https://www.youtube.com/live/M7lc1UVf-VE',
      'https://m.youtube.com/shorts/M7lc1UVf-VE',
      'https://www.youtube.com/embed/M7lc1UVf-VE?autoplay=1',
      'youtu.be/M7lc1UVf-VE',
      ' M7lc1UVf-VE ',
    ]) {
      final s = VideoSource.parse(url);
      expect(s?.kind, VideoSourceKind.youtube, reason: url);
      expect(s?.videoId, 'M7lc1UVf-VE', reason: url);
    }
  });

  test('uploaded files are files despite their query string', () {
    for (final url in [
      'https://firebasestorage.googleapis.com/v0/b/x/o/blog%2Fa.mp4?alt=media&token=t',
      'https://firebasestorage.googleapis.com/v0/b/x/o/blog%2Fnoext?alt=media',
      'https://cdn.example.com/a.MOV?x=1',
    ]) {
      expect(VideoSource.parse(url)?.kind, VideoSourceKind.file, reason: url);
    }
  });

  test('builds the Vimeo embed, including unlisted videos', () {
    final open = VideoSource.parse('https://vimeo.com/76979871')!;
    expect(open.kind, VideoSourceKind.vimeo);
    expect(open.embedUri.path, '/video/76979871');
    expect(open.embedUri.queryParameters.containsKey('h'), isFalse);
    final unlisted = VideoSource.parse('https://vimeo.com/76979871/abc123')!;
    expect(unlisted.embedUri.queryParameters['h'], 'abc123');
  });

  test('other pages stay in the app; junk is refused', () {
    expect(
      VideoSource.parse('https://www.dailymotion.com/video/x1')?.kind,
      VideoSourceKind.web,
    );
    for (final junk in [null, '', '   ', 'bonjour', 'ftp://a.com/b.mp4']) {
      expect(VideoSource.parse(junk), isNull, reason: '$junk');
    }
  });
}
