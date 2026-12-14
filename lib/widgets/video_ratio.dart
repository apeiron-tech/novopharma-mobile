import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../utils/video_source.dart';

/// Shape assumed for an embedded video until it is known to be vertical.
const double kDefaultVideoRatio = 16 / 9;

final Map<String, double> _knownRatios = {};
final Map<String, Future<double>> _pendingRatios = {};

/// Width / height of a YouTube or Vimeo video when it is vertical,
/// [kDefaultVideoRatio] otherwise (or when it cannot be determined).
///
/// The embedded players never report the size of the picture: they letterbox
/// it in whatever box they are given. The box has to have the right shape up
/// front, so the shape is read from the host's public oEmbed description.
Future<double> resolveVideoRatio(VideoSource source) {
  final known = _knownRatio(source);
  if (known != null) return Future.value(known);
  return _pendingRatios[source.url] ??= _fetchRatio(source);
}

double? _knownRatio(VideoSource source) {
  if (source.isShort) return 9 / 16;
  if (source.oEmbedUri == null) return kDefaultVideoRatio;
  return _knownRatios[source.url];
}

Future<double> _fetchRatio(VideoSource source) async {
  try {
    final response = await http
        .get(source.oEmbedUri!)
        .timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) return kDefaultVideoRatio;
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final width = (data['width'] as num).toDouble();
    final height = (data['height'] as num).toDouble();
    final vertical = width > 0 && width < height;
    return _knownRatios[source.url] = vertical
        ? width / height
        : kDefaultVideoRatio;
  } catch (e) {
    // Not remembered, so the next opening asks again.
    debugPrint('Video ratio unavailable: $e');
    return kDefaultVideoRatio;
  } finally {
    _pendingRatios.remove(source.url);
  }
}

/// Builds with the ratio of [source], and again if it turns out vertical.
class VideoRatioBuilder extends StatefulWidget {
  const VideoRatioBuilder({
    super.key,
    required this.source,
    required this.builder,
  });

  final VideoSource source;
  final Widget Function(BuildContext context, double ratio) builder;

  @override
  State<VideoRatioBuilder> createState() => _VideoRatioBuilderState();
}

class _VideoRatioBuilderState extends State<VideoRatioBuilder> {
  late double _ratio;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(VideoRatioBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source.url != widget.source.url) _resolve();
  }

  void _resolve() {
    final source = widget.source;
    final known = _knownRatio(source);
    _ratio = known ?? kDefaultVideoRatio;
    if (known != null) return;
    resolveVideoRatio(source).then((ratio) {
      if (mounted && widget.source.url == source.url && ratio != _ratio) {
        setState(() => _ratio = ratio);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _ratio);
}

/// Keeps the app upright while [enabled]: held sideways, a vertical video can
/// only ever be a narrow strip between two black bars.
class PortraitLock extends StatefulWidget {
  const PortraitLock({super.key, required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<PortraitLock> createState() => _PortraitLockState();
}

class _PortraitLockState extends State<PortraitLock> {
  // Locks can nest (a player inside a viewer): only the last one to go
  // gives the orientation back.
  static int _active = 0;
  bool _held = false;

  @override
  void initState() {
    super.initState();
    _hold(widget.enabled);
  }

  @override
  void didUpdateWidget(PortraitLock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _hold(widget.enabled);
  }

  @override
  void dispose() {
    _hold(false);
    super.dispose();
  }

  void _hold(bool hold) {
    if (hold == _held) return;
    _held = hold;
    _active += hold ? 1 : -1;
    if (hold && _active == 1) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    } else if (!hold && _active == 0) {
      // Empty: back to what the platform manifests allow.
      SystemChrome.setPreferredOrientations([]);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
