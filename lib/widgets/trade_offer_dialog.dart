import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:novopharma/design/design.dart';
import 'package:novopharma/models/gift.dart';

/// What the user chose in the "Rappel Offre Trade" pop-up. A dismissed
/// pop-up returns null.
enum TradeOfferChoice { addProducts, adjust, continueWithoutGift }

/// The "Rappel Offre Trade" pop-up for the basket: reminds that the basket
/// holds products of [gift]'s offer without reaching its threshold yet.
///
/// [remainingLabel] says what is missing ("Plus que 2 produit(s)…").
/// [adjustLabel] shows the "Ajuster" action when the basket can be brought
/// to the threshold in one tap; leave it null to hide the action.
Future<TradeOfferChoice?> showTradeOfferDialog(
  BuildContext context, {
  required Gift gift,
  required String remainingLabel,
  String? adjustLabel,
}) {
  return showDialog<TradeOfferChoice>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      final screenWidth = MediaQuery.sizeOf(context).width;
      final hasImage = gift.imageUrl.isNotEmpty;

      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: Glass(
          blur: Glass.frost,
          shadow: false,
          borderRadius: BorderRadius.circular(AppRadii.xl),
          child: ColoredBox(
            color: Colors.white.withValues(alpha: 0.6),
            child: SizedBox(
              width: screenWidth > 450 ? 420 : screenWidth * 0.92,
              child: Stack(
                children: [
                  SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hasImage)
                          _GiftImage(url: gift.imageUrl)
                        else
                          const Padding(
                            padding: EdgeInsets.only(top: 28),
                            child: BlisterIcon(
                              icon: Icons.card_giftcard_rounded,
                              tone: Tone.amber,
                              size: 76,
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "Rappel Offre Trade",
                                textAlign: TextAlign.center,
                                style: AppText.display(size: 22),
                              ),
                              const SizedBox(height: 10),
                              Text.rich(
                                TextSpan(
                                  text:
                                      "Ce panier contient des produits de l'offre : ",
                                  style: AppText.body(
                                    size: 14.5,
                                    color: AppColors.textMuted,
                                    height: 1.35,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: gift.title,
                                      style: AppText.body(
                                        size: 14.5,
                                        weight: FontWeight.w700,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 14),
                              _AmberNote(
                                icon: Icons.lock_open_rounded,
                                text: remainingLabel,
                              ),
                              if (gift.description.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                _AmberNote(
                                  icon: Icons.card_giftcard_rounded,
                                  text: gift.description,
                                ),
                              ],
                              const SizedBox(height: 20),
                              _PillAction(
                                label: "Ajouter d'autres produits éligibles",
                                icon: Icons.add_shopping_cart_rounded,
                                onTap: () => Navigator.pop(
                                  context,
                                  TradeOfferChoice.addProducts,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: _PillAction.quiet(
                                      label: "Continuer sans cadeau",
                                      onTap: () => Navigator.pop(
                                        context,
                                        TradeOfferChoice.continueWithoutGift,
                                      ),
                                    ),
                                  ),
                                  if (adjustLabel != null) ...[
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _PillAction(
                                        label: adjustLabel,
                                        icon: Icons.add_rounded,
                                        gradient: AppGradients.amber,
                                        glowColor: AppColors.amber,
                                        foreground: AppColors.ink,
                                        onTap: () => Navigator.pop(
                                          context,
                                          TradeOfferChoice.adjust,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _CloseButton(
                      onDark: hasImage,
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _GiftImage extends StatelessWidget {
  final String url;
  const _GiftImage({required this.url});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CachedNetworkImage(
          imageUrl: url,
          height: 175,
          width: double.infinity,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            height: 175,
            color: AppColors.amberTint,
            child: const Center(
              child: CapsuleLoader(
                size: 36,
                left: AppColors.amber,
                right: AppColors.peach,
              ),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            height: 175,
            color: AppColors.amberTint,
            child: const Icon(
              Icons.card_giftcard_rounded,
              size: 54,
              color: AppColors.amberDeep,
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.ink.withValues(alpha: 0.38),
                  AppColors.ink.withValues(alpha: 0),
                  AppColors.ink.withValues(alpha: 0.16),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AmberNote extends StatelessWidget {
  final IconData icon;
  final String text;
  const _AmberNote({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.amberTint,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.amberDeep),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppText.body(
                size: 13.5,
                weight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Round close button with a 44pt target.
class _CloseButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool onDark;
  const _CloseButton({required this.onTap, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final label = MaterialLocalizations.of(context).closeButtonTooltip;
    return Tooltip(
      message: label,
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.9,
        semanticLabel: label,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: onDark
                    ? AppColors.ink.withValues(alpha: 0.5)
                    : AppColors.ink.withValues(alpha: 0.07),
                border: onDark
                    ? Border.all(color: Colors.white.withValues(alpha: 0.3))
                    : null,
              ),
              child: Icon(
                Icons.close_rounded,
                size: 20,
                color: onDark ? Colors.white : AppColors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A compact pill action whose French label may wrap onto a second line.
class _PillAction extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Gradient gradient;
  final Color glowColor;
  final Color foreground;
  final bool quiet;

  const _PillAction({
    required this.label,
    this.icon,
    this.onTap,
    this.gradient = AppGradients.indigo,
    this.glowColor = AppColors.indigo,
    this.foreground = Colors.white,
  }) : quiet = false;

  const _PillAction.quiet({required this.label, this.onTap})
      : icon = null,
        gradient = AppGradients.indigo,
        glowColor = AppColors.indigo,
        foreground = AppColors.indigoDeep,
        quiet = true;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: quiet ? null : gradient,
          color: quiet ? Colors.white.withValues(alpha: 0.8) : null,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(
            color: quiet
                ? AppColors.lineStrong
                : Colors.white.withValues(alpha: 0.28),
          ),
          boxShadow:
              quiet ? null : AppShadows.glow(glowColor, strength: 0.28),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppText.body(
                  size: 14,
                  weight: FontWeight.w700,
                  color: foreground,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
