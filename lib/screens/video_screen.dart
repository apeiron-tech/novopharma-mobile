import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart'
    show YoutubeError, YoutubePlayerController, YoutubePlayerValue;

import '../design/design.dart';
import '../utils/video_source.dart';
import '../widgets/app_youtube_player.dart';
import '../widgets/video_player_dialog.dart';
import '../widgets/video_ratio.dart';

/// Plays [url] inside the app, whatever it points at: a YouTube or Vimeo
/// link, an uploaded file, or any other video page. Completes when the viewer
/// is closed; returns false if the link is not playable at all.
Future<bool> openVideo(
  BuildContext context, {
  required String? url,
  required String title,
}) async {
  final source = VideoSource.parse(url);
  if (source == null) return false;
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) {
        void close() => Navigator.of(context).pop();
        return source.kind == VideoSourceKind.file
            ? VideoPlayerDialog(
                videoUrl: source.url,
                videoTitle: title,
                onClose: close,
              )
            : _EmbedScreen(source: source, title: title, onClose: close);
      },
    ),
  );
  return true;
}

/// YouTube and web-hosted videos, on the same ink backdrop as the file player.
class _EmbedScreen extends StatelessWidget {
  const _EmbedScreen({
    required this.source,
    required this.title,
    required this.onClose,
  });

  final VideoSource source;
  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return VideoRatioBuilder(
      source: source,
      builder: (context, ratio) =>
          PortraitLock(enabled: ratio < 1, child: _buildViewer(context, ratio)),
    );
  }

  Widget _buildViewer(BuildContext context, double ratio) {
    final Widget player = switch (source.kind) {
      VideoSourceKind.youtube => _YoutubeView(url: source.url),
      VideoSourceKind.vimeo => AspectRatio(
        aspectRatio: ratio,
        child: _WebVideoView(uri: source.embedUri),
      ),
      _ => _WebVideoView(uri: source.embedUri),
    };
    // An arbitrary page needs the height; a player keeps its own ratio.
    final fills = source.kind == VideoSourceKind.web;

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Stack(
          children: [
            const Positioned.fill(
              child: AuroraBackground(animate: false, pattern: false),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Column(
                  children: [
                    Glass(
                      style: GlassStyle.smoked,
                      blur: Glass.frost,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      padding: const EdgeInsets.fromLTRB(20, 6, 6, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: AppText.display(
                                size: 17,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 12),
                          GlassIconButton(
                            icon: Icons.close_rounded,
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).closeButtonTooltip,
                            onTap: onClose,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(child: fills ? player : Center(child: player)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _YoutubeView extends StatefulWidget {
  const _YoutubeView({required this.url});

  final String url;

  @override
  State<_YoutubeView> createState() => _YoutubeViewState();
}

class _YoutubeViewState extends State<_YoutubeView> {
  late final YoutubePlayerController? _controller =
      AppYoutubePlayer.controllerFor(widget.url, autoPlay: true);
  StreamSubscription<YoutubePlayerValue>? _subscription;
  YoutubeError _error = YoutubeError.none;

  @override
  void initState() {
    super.initState();
    _subscription = _controller?.stream.listen((value) {
      if (mounted && value.error != _error) {
        setState(() => _error = value.error);
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _controller?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const _VideoError();
    if (_error == YoutubeError.none) {
      return AppYoutubePlayer(controller: controller, url: widget.url);
    }
    return _VideoError(
      message: switch (_error) {
        YoutubeError.notEmbeddable ||
        YoutubeError.sameAsNotEmbeddable ||
        YoutubeError.sameAsNotEmbeddable2 =>
          "Le propriétaire de cette vidéo n'autorise pas sa lecture dans l'application.",
        YoutubeError.videoNotFound || YoutubeError.cannotFindVideo =>
          "Cette vidéo n'existe plus ou est privée.",
        _ => null,
      },
    );
  }
}

/// A web view locked to the video: it plays inline and never hands a link
/// over to another app.
class _WebVideoView extends StatefulWidget {
  const _WebVideoView({required this.uri});

  final Uri uri;

  @override
  State<_WebVideoView> createState() => _WebVideoViewState();
}

class _WebVideoViewState extends State<_WebVideoView> {
  late final WebViewController _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller =
        WebViewController.fromPlatformCreationParams(
            WebViewPlatform.instance is WebKitWebViewPlatform
                ? WebKitWebViewControllerCreationParams(
                    allowsInlineMediaPlayback: true,
                    mediaTypesRequiringUserAction: const {},
                  )
                : const PlatformWebViewControllerCreationParams(),
          )
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(AppColors.ink)
          ..setNavigationDelegate(
            NavigationDelegate(
              // intent:, vnd.youtube:, itms-apps: … would leave the app.
              onNavigationRequest: (request) {
                final uri = Uri.tryParse(request.url);
                final inApp =
                    uri != null &&
                    const {'http', 'https', 'about', 'blob', 'data'}
                        .contains(uri.scheme);
                return inApp
                    ? NavigationDecision.navigate
                    : NavigationDecision.prevent;
              },
              onWebResourceError: (error) {
                if (error.isForMainFrame == true) _fail();
              },
              onHttpError: (error) {
                if (error.request?.uri == widget.uri) _fail();
              },
            ),
          )
          ..loadRequest(widget.uri);
    final platform = _controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setMediaPlaybackRequiresUserGesture(false);
    }
  }

  void _fail() {
    if (mounted) setState(() => _failed = true);
  }

  @override
  void dispose() {
    // Stops the sound right away instead of when the view is collected.
    _controller.loadRequest(Uri.parse('about:blank'));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return const Center(child: _VideoError());
    return PlayerFrame(child: WebViewWidget(controller: _controller));
  }
}

class _VideoError extends StatelessWidget {
  const _VideoError({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.error_outline_rounded, color: Colors.white, size: 44),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            message ??
                'Impossible de lire la vidéo. Vérifiez votre connexion et réessayez.',
            textAlign: TextAlign.center,
            style: AppText.body(
              size: 16,
              weight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
