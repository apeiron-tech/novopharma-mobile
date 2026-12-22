import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:novopharma/design/design.dart';
import 'package:novopharma/widgets/app_network_image.dart';

/// What a card of [AssociatedProductsSection] shows, whichever model the
/// screen loads its products from.
class AssociatedProduct {
  final String id;
  final String name;
  final String marque;
  final String imageUrl;
  final double price;
  final double points;

  const AssociatedProduct({
    required this.id,
    required this.name,
    this.marque = '',
    this.imageUrl = '',
    this.price = 0,
    this.points = 0,
  });
}

/// The "Produits associés" card: products two by two in a window that
/// scrolls vertically, with an arrow at each end while there is more to see.
///
/// Meant to sit inside a vertically scrolling page: once the grid reaches an
/// end, the same gesture carries on scrolling the page.
class AssociatedProductsSection extends StatefulWidget {
  final List<AssociatedProduct> products;
  final ValueChanged<AssociatedProduct> onProductTap;
  final String title;
  final IconData icon;
  final Tone tone;

  const AssociatedProductsSection({
    super.key,
    required this.products,
    required this.onProductTap,
    this.title = "Produits associés",
    this.icon = Icons.inventory_2_rounded,
    this.tone = Tone.indigo,
  });

  @override
  State<AssociatedProductsSection> createState() =>
      _AssociatedProductsSectionState();
}

class _AssociatedProductsSectionState extends State<AssociatedProductsSection> {
  static const int _columns = 2;
  static const double _gap = 10;

  /// Half a row peeks out at the bottom to show that the grid scrolls.
  static const double _visibleRows = 2.5;

  final ScrollController _controller = ScrollController();
  bool _hasMoreAbove = false;
  bool _hasMoreBelow = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateArrows(ScrollMetrics metrics) {
    final above = metrics.pixels > metrics.minScrollExtent + 1;
    final below = metrics.pixels < metrics.maxScrollExtent - 1;
    if (above == _hasMoreAbove && below == _hasMoreBelow) return;
    setState(() {
      _hasMoreAbove = above;
      _hasMoreBelow = below;
    });
  }

  /// Moves by the number of full rows on screen, landing on a row's top.
  void _step(int direction, double rowStride) {
    final position = _controller.position;
    final rows = math.max(1, position.viewportDimension ~/ rowStride);
    final currentRow = (position.pixels / rowStride).round();
    final target = ((currentRow + direction * rows) * rowStride).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (AppMotion.reduced(context)) {
      _controller.jumpTo(target);
    } else {
      _controller.animateTo(
        target,
        duration: AppMotion.medium,
        curve: Curves.easeInOut,
      );
    }
  }

  /// Hands the page what the grid could not scroll, so that a finger on the
  /// grid never gets stuck at its first or last row.
  bool _onScroll(ScrollNotification notification) {
    _updateArrows(notification.metrics);

    final page = Scrollable.maybeOf(context)?.position;
    if (page == null) return true;

    if (notification is OverscrollNotification) {
      if (notification.dragDetails != null) {
        page.jumpTo(
          (page.pixels + notification.overscroll).clamp(
            page.minScrollExtent,
            page.maxScrollExtent,
          ),
        );
      } else {
        _fling(page, notification.velocity);
      }
    } else if (notification is ScrollEndNotification) {
      final velocity = -(notification.dragDetails?.primaryVelocity ?? 0);
      final metrics = notification.metrics;
      if ((velocity > 0 && metrics.extentAfter == 0) ||
          (velocity < 0 && metrics.extentBefore == 0)) {
        _fling(page, velocity);
      }
    }
    return true;
  }

  void _fling(ScrollPosition page, double velocity) {
    if (velocity != 0 && page is ScrollPositionWithSingleContext) {
      page.goBallistic(velocity);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.products.length;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintIcon(icon: widget.icon, tone: widget.tone, size: 36),
              const SizedBox(width: 12),
              Expanded(
                // Scales down a touch on narrow phones instead of wrapping.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.title,
                    style: AppText.display(size: 19),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TonePill(label: "$count produit${count > 1 ? 's' : ''}"),
            ],
          ),
          const SizedBox(height: 16),
          _buildGrid(context),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    final rows = (widget.products.length / _columns).ceil();
    final cardHeight = _ProductCard.heightFor(context);
    final rowStride = cardHeight + _gap;
    final contentHeight = rows * rowStride - _gap;

    // Leaves room around the window to grab the page itself.
    final maxHeight = math.max(
      cardHeight * 1.3,
      math.min(
        rowStride * _visibleRows,
        MediaQuery.sizeOf(context).height * 0.62,
      ),
    );
    final scrolls = contentHeight > maxHeight;

    final grid = GridView.builder(
      controller: _controller,
      padding: EdgeInsets.zero,
      physics: scrolls
          ? const ClampingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _columns,
        mainAxisSpacing: _gap,
        crossAxisSpacing: _gap,
        mainAxisExtent: cardHeight,
      ),
      itemCount: widget.products.length,
      itemBuilder: (context, index) {
        final product = widget.products[index];
        return _ProductCard(
          product: product,
          onTap: () => widget.onProductTap(product),
        );
      },
    );

    if (!scrolls) return SizedBox(height: contentHeight, child: grid);

    return SizedBox(
      height: maxHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _hasMoreAbove ? Colors.transparent : Colors.black,
                  Colors.black,
                  Colors.black,
                  _hasMoreBelow ? Colors.transparent : Colors.black,
                ],
                stops: const [0, 0.12, 0.88, 1],
              ).createShader(bounds),
              // Fires on layout, before any scroll: sets the first arrows.
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: (notification) {
                  _updateArrows(notification.metrics);
                  return true;
                },
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(overscroll: false, scrollbars: false),
                    child: grid,
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: _ArrowButton(
              icon: Icons.keyboard_arrow_up_rounded,
              label: "Produits précédents",
              visible: _hasMoreAbove,
              onTap: () => _step(-1, rowStride),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _ArrowButton(
              icon: Icons.keyboard_arrow_down_rounded,
              label: "Produits suivants",
              visible: _hasMoreBelow,
              onTap: () => _step(1, rowStride),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool visible;
  final VoidCallback onTap;

  const _ArrowButton({
    required this.icon,
    required this.label,
    required this.visible,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: AppMotion.fast,
        child: Pressable(
          onTap: onTap,
          pressedScale: 0.9,
          semanticLabel: label,
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.inkSoft,
              shape: BoxShape.circle,
              boxShadow: AppShadows.card,
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final AssociatedProduct product;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.onTap});

  static const double _padding = 10;
  static const double _imageHeight = 105;

  /// Every card has the same height, whatever the length of its name. The
  /// text part follows the reader's font size.
  static double heightFor(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final brand = scaler.scale(11) * 1.2;
    final name = scaler.scale(13) * 1.25 * 2;
    final footer = math.max(scaler.scale(14), scaler.scale(11) + 6) * 1.1;
    return (_padding * 2 + _imageHeight + 8 + brand + 2 + name + 6 + footer)
            .ceilToDouble() +
        4;
  }

  @override
  Widget build(BuildContext context) {
    final points = product.points;
    return SoftCard(
      radius: AppRadii.md,
      shadow: false,
      padding: const EdgeInsets.all(_padding),
      semanticLabel: product.name,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.sm),
            child: Container(
              height: _imageHeight,
              width: double.infinity,
              color: AppColors.surface,
              child: AppNetworkImage(
                imageUrl: product.imageUrl,
                fit: BoxFit.contain,
                memCacheWidth: 400,
                errorIcon: Icons.inventory_2_outlined,
                errorIconSize: 30,
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (product.marque.isNotEmpty) ...[
            Text(
              product.marque,
              style: AppText.label(
                size: 11,
                weight: FontWeight.w700,
                color: AppColors.indigo,
                letterSpacing: 0,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
          ],
          Expanded(
            child: Text(
              product.name,
              style: AppText.body(
                size: 13,
                weight: FontWeight.w700,
                height: 1.25,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: product.price > 0
                    ? FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "${product.price.toStringAsFixed(2)} DT",
                          style: AppText.display(
                            size: 14,
                            color: AppColors.indigoDeep,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              if (points > 0)
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amberTint,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    "+${points % 1 == 0 ? points.toInt() : points} pts",
                    style: AppText.display(
                      size: 11,
                      color: AppColors.amberDeep,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
