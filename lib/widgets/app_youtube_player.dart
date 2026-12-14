import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../design/glass.dart';
import '../design/tokens.dart';
import '../utils/video_source.dart';
import 'video_ratio.dart';

/// The ink glass frame every in-page video sits in: a smoked pane with the
/// video set into it like a screen in its bezel, so a player reads as one
/// object on the pastel canvas instead of a black hole in the page.
///
/// No blur: the frame rests on the page and scrolls with it.
///
/// On phones the YouTube surface is drawn in the app overlay, above this
/// widget, so it cannot be clipped from here. The bezel is therefore wide
/// enough for a square-cornered video to sit wholly inside the frame's
/// rounded corners; anything drawn in place (the native player, loading and
/// error states) also gets its own corners rounded.
class PlayerFrame extends StatelessWidget {
  const PlayerFrame({super.key, required this.child, this.aspectRatio});

  final Widget child;

  /// Width / height of the video. When given, the frame wraps the largest
  /// video of that shape that fits; otherwise it takes the size of [child].
  final double? aspectRatio;

  static const double _bezel = 8;

  /// In a scrolling page a vertical video stops short of the full screen
  /// height, so there is always some page left to scroll by.
  static const double _maxScreenHeight = 0.7;

  @override
  Widget build(BuildContext context) {
    final ratio = aspectRatio;
    if (ratio == null) return _frame(child);
    final screenHeight = MediaQuery.sizeOf(context).height;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : ratio < 1
            ? screenHeight * _maxScreenHeight
            : double.infinity;
        final width = math.max(
          0.0,
          math.min(
            constraints.maxWidth - 2 * _bezel,
            (maxHeight - 2 * _bezel) * ratio,
          ),
        );
        return Center(
          heightFactor: 1,
          child: _frame(
            SizedBox(width: width, height: width / ratio, child: child),
          ),
        );
      },
    );
  }

  Widget _frame(Widget child) {
    return Glass(
      style: GlassStyle.smoked,
      borderRadius: BorderRadius.circular(AppRadii.md),
      padding: const EdgeInsets.all(_bezel),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.md - _bezel),
        child: ColoredBox(color: AppColors.ink, child: child),
      ),
    );
  }
}

/// YouTube player used across the app.
///
/// youtube_player_flutter 10 builds its controls with `package:material_ui`,
/// while the rest of the app still uses `package:flutter/material.dart`.
/// The two libraries have separate Theme/Material types, so this wrapper gives
/// the player a material_ui Theme (with the brand colours) and a Material
/// ancestor for its buttons.
class AppYoutubePlayer extends StatelessWidget {
  const AppYoutubePlayer({
    super.key,
    required this.controller,
    required this.url,
  });

  final YoutubePlayerController controller;

  /// The link [controller] was built from; tells the shape of the video.
  final String url;

  /// Builds a controller for a YouTube URL (or bare video id), or returns null
  /// if the URL is not a recognised YouTube link.
  static YoutubePlayerController? controllerFor(
    String url, {
    bool autoPlay = false,
  }) {
    final source = VideoSource.parse(url);
    final videoId = source?.videoId;
    if (source?.kind != VideoSourceKind.youtube || videoId == null) return null;
    return YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: autoPlay,
      params: const YoutubePlayerParams(
        mute: false,
        showFullscreenButton: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final source = VideoSource.parse(url);
    if (source == null) return _buildPlayer(context, kDefaultVideoRatio);
    return VideoRatioBuilder(source: source, builder: _buildPlayer);
  }

  Widget _buildPlayer(BuildContext context, double ratio) {
    const white = Color(0xFFFFFFFF);
    final vertical = ratio < 1;
    final screen = MediaQuery.sizeOf(context);
    // Only drives the full-screen size, the frame sets the inline one. Full
    // screen in portrait, the player always takes the whole width, so on a
    // screen wider than the video (tablet, foldable) a vertical one would
    // overflow: there it gets the screen's own shape and fits itself inside.
    final fullScreenRatio = screen.width < screen.height
        ? math.max(ratio, screen.width / screen.height)
        : ratio;

    final player = PlayerFrame(
      aspectRatio: ratio,
      child: mui.Theme(
        // Dark scheme: the controls sit on video, so they are white with a
        // mint seek bar, the same accent the scanner uses.
        data: mui.ThemeData(
          brightness: Brightness.dark,
          colorSchemeSeed: AppColors.indigo,
          extensions: [
            YoutubePlayerTheme(
              progressBarActiveColor: AppColors.mintBright,
              progressBarBufferedColor: white.withValues(alpha: 0.38),
              progressBarBackgroundColor: white.withValues(alpha: 0.18),
              controlsColor: white,
              titleStyle: AppText.body(
                size: 14,
                weight: FontWeight.w600,
                color: white,
              ),
              timerStyle: AppText.label(size: 12, color: white),
            ),
          ],
        ),
        child: mui.Material(
          type: mui.MaterialType.transparency,
          child: YoutubePlayer(
            controller: controller,
            aspectRatio: fullScreenRatio,
            // Turning the phone helps a landscape video only.
            autoFullScreen: !vertical,
            backgroundColor: AppColors.ink,
          ),
        ),
      ),
    );
    return YoutubeValueBuilder(
      controller: controller,
      buildWhen: (o, n) => o.fullScreenOption != n.fullScreenOption,
      builder: (context, value) => PortraitLock(
        enabled: vertical && value.fullScreenOption.enabled,
        child: player,
      ),
    );
  }
}
