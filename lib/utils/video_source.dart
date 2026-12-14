/// How a video link has to be played.
enum VideoSourceKind { youtube, vimeo, file, web }

/// Classifies the video links entered in the back office, so every screen
/// picks the same in-app player for the same link.
class VideoSource {
  const VideoSource._(this.kind, this.url, {this.videoId, this.privacyHash});

  final VideoSourceKind kind;
  final String url;

  /// YouTube or Vimeo id.
  final String? videoId;

  /// Vimeo's key for unlisted videos (vimeo.com/id/hash).
  final String? privacyHash;

  static final RegExp _youtubeId = RegExp(r'^[\w-]{11}$');
  static final RegExp _digits = RegExp(r'^\d+$');

  // video_player decodes these natively. Containers it cannot decode (.avi…)
  // are listed too: the native player then shows its error and retry state.
  static const Set<String> _extensions = {
    'mp4', 'm4v', 'mov', 'webm', 'mkv', 'avi', '3gp', 'm3u8',
  };

  /// Returns null when [raw] is empty or not an http(s) link.
  static VideoSource? parse(String? raw) {
    var url = raw?.trim() ?? '';
    if (url.isEmpty) return null;
    if (_youtubeId.hasMatch(url)) {
      return VideoSource._(VideoSourceKind.youtube, url, videoId: url);
    }
    // Links are often pasted without a scheme ("youtu.be/…").
    if (!url.contains('://')) url = 'https://$url';

    final uri = Uri.tryParse(url);
    if (uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        !uri.host.contains('.')) {
      return null;
    }

    final youtubeId = _youtubeIdOf(uri);
    if (youtubeId != null) {
      return VideoSource._(VideoSourceKind.youtube, url, videoId: youtubeId);
    }

    final host = uri.host.toLowerCase();
    if (host == 'vimeo.com' || host.endsWith('.vimeo.com')) {
      final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      final index = segments.indexWhere(_digits.hasMatch);
      // Direct vimeo files (….mp4) fall through to the native player.
      if (index >= 0 && !_isFile(uri)) {
        return VideoSource._(
          VideoSourceKind.vimeo,
          url,
          videoId: segments[index],
          privacyHash:
              uri.queryParameters['h'] ??
              (index + 1 < segments.length ? segments[index + 1] : null),
        );
      }
    }

    return VideoSource._(
      _isFile(uri) ? VideoSourceKind.file : VideoSourceKind.web,
      url,
    );
  }

  /// The page to load for links played in a web view.
  Uri get embedUri => kind == VideoSourceKind.vimeo
      ? Uri.https('player.vimeo.com', '/video/$videoId', {
          // No autoplay: in a web view it makes Vimeo's player error out.
          'h': ?privacyHash,
          'playsinline': '1',
        })
      : Uri.parse(url);

  /// Whether the link itself says the video is vertical.
  bool get isShort =>
      kind == VideoSourceKind.youtube &&
      (Uri.tryParse(url)?.pathSegments.contains('shorts') ?? false);

  /// Public description of the video, which gives its dimensions. Null for
  /// the kinds that have none.
  Uri? get oEmbedUri => switch (kind) {
    // Asked in the /shorts/ form whatever the original link: in any other
    // form YouTube describes vertical videos as 16:9. Landscape videos keep
    // their real shape either way.
    VideoSourceKind.youtube => Uri.https('www.youtube.com', '/oembed', {
      'format': 'json',
      'url': 'https://www.youtube.com/shorts/$videoId',
    }),
    VideoSourceKind.vimeo => Uri.https('vimeo.com', '/api/oembed.json', {
      'url':
          'https://vimeo.com/$videoId${privacyHash == null ? '' : '/$privacyHash'}',
    }),
    _ => null,
  };

  static String? _youtubeIdOf(Uri uri) {
    final host = uri.host.toLowerCase();
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    String? id;
    if (host == 'youtu.be' || host == 'www.youtu.be') {
      id = segments.isEmpty ? null : segments.first;
    } else if (host == 'youtube.com' ||
        host.endsWith('.youtube.com') ||
        host == 'youtube-nocookie.com' ||
        host.endsWith('.youtube-nocookie.com')) {
      id = uri.queryParameters['v'];
      if (id == null &&
          segments.length > 1 &&
          const {'embed', 'shorts', 'live', 'v'}.contains(segments.first)) {
        id = segments[1];
      }
    }
    return id != null && _youtubeId.hasMatch(id) ? id : null;
  }

  static bool _isFile(Uri uri) {
    final host = uri.host.toLowerCase();
    // Uploads from the back office; their names may carry no extension.
    if (host == 'firebasestorage.googleapis.com' ||
        host == 'storage.googleapis.com' ||
        host.endsWith('.firebasestorage.app')) {
      return true;
    }
    // Looks at the path only: the query (?alt=media&token=…) comes after it.
    final path = uri.path.toLowerCase();
    final dot = path.lastIndexOf('.');
    return dot >= 0 && _extensions.contains(path.substring(dot + 1));
  }
}
