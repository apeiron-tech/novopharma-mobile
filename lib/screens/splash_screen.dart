import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:novopharma/design/design.dart';
import 'package:novopharma/screens/auth_wrapper.dart';

/// Launch sequence: picks up the monogram tile exactly where the native
/// launch screen left it, runs the ribbon out of the tile and draws a new N
/// through it, lands with a mint halo, then raises the name while a capsule
/// fills.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2500),
  );

  late final Animation<double> _veil = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.16, curve: Curves.easeOut),
  );
  // The ribbon leaves the tile, then a new one is drawn through it.
  static const double _redraw = 0.24;
  static const double _landed = 0.46;
  late final Animation<double> _out = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.08, _redraw, curve: Curves.easeInCubic),
  );
  late final Animation<double> _draw = CurvedAnimation(
    parent: _controller,
    curve: const Interval(_redraw, 0.5, curve: AppMotion.emphasized),
  );
  late final Animation<double> _land = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.4, 0.6, curve: AppMotion.spring),
  );
  late final Animation<double> _nameIn = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.4, 0.64, curve: AppMotion.emphasized),
  );
  late final Animation<double> _fill = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.42, 0.97, curve: Curves.easeInOutCubic),
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _leave();
    });
    _controller.forward();
  }

  void _leave() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const AuthWrapper(),
        transitionDuration: const Duration(milliseconds: 520),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: AppMotion.emphasized,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween(begin: 1.04, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const AuroraBackground(),
            // Matches the native launch colour, then lifts. The tile sits
            // above it, so it never leaves the screen.
            IgnorePointer(
              child: FadeTransition(
                opacity: ReverseAnimation(_veil),
                child: const ColoredBox(color: AppColors.ink),
              ),
            ),
            // Centred exactly where the native launch screen draws the tile.
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final drawing = _controller.value >= _redraw;
                  return PulseRings(
                    color: AppColors.mint,
                    active: _controller.value >= _landed,
                    maxScale: 2.3,
                    rings: 3,
                    strength: 0.2,
                    period: const Duration(milliseconds: 3000),
                    child: Transform.scale(
                      scale: 1 - 0.07 * _out.value + 0.07 * _land.value,
                      child: BrandTile(
                        size: BrandTile.launchSize,
                        from: drawing ? 0 : _out.value,
                        to: drawing ? _draw.value : 1,
                      ),
                    ),
                  );
                },
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.34),
              child: FadeTransition(
                opacity: _nameIn,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.5),
                    end: Offset.zero,
                  ).animate(_nameIn),
                  child: const BrandWordmark(size: 38),
                ),
              ),
            ),
            // The capsule that fills while the app gets ready.
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.paddingOf(context).bottom + 56,
              child: Center(
                child: FadeTransition(
                  opacity: _nameIn,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 132,
                      height: 10,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: ColoredBox(
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                          ),
                          AnimatedBuilder(
                            animation: _fill,
                            builder: (context, _) => FractionallySizedBox(
                              widthFactor: _fill.value,
                              heightFactor: 1,
                              alignment: Alignment.centerLeft,
                              child: const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: AppGradients.mint,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(10)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
