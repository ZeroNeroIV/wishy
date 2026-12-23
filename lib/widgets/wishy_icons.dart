import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/wish_item.dart';
import '../theme/wishy_theme.dart';
import 'tactile_surface.dart';

/// Custom cohesive Wishy Duotone Vector Icon Pack.
/// Every emblem shares one 40x40 geometric grid, 2px rounded stroke, and the
/// Wishy violet / peach / mint tonal palette — zero emojis anywhere.
abstract final class WishySvgs {
  static const String wishCoin = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 36 36">
  <defs>
    <linearGradient id="cg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#FFE09E"/>
      <stop offset="52%" stop-color="#FFB073"/>
      <stop offset="100%" stop-color="#F5864B"/>
    </linearGradient>
    <linearGradient id="cr" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#FFF5D6"/>
      <stop offset="100%" stop-color="#D96B33"/>
    </linearGradient>
  </defs>
  <circle cx="18" cy="18" r="16" fill="url(#cg)" stroke="url(#cr)" stroke-width="2"/>
  <circle cx="18" cy="18" r="11.5" fill="none" stroke="#FFF6DF" stroke-opacity="0.74" stroke-width="1.4" stroke-dasharray="3 2.5"/>
  <path d="M18 9.8 L20.1 15.9 L26.2 18 L20.1 20.1 L18 26.2 L15.9 20.1 L9.8 18 L15.9 15.9 Z" fill="#FFFBF0" stroke="#7A3414" stroke-width="1.25" stroke-linejoin="round"/>
</svg>
''';

  static const String brandMark = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <path d="M16 4.5 L18.9 13.1 L27.5 16 L18.9 18.9 L16 27.5 L13.1 18.9 L4.5 16 L13.1 13.1 Z" fill="#FFFFFF" stroke="#FFFFFF" stroke-width="1.6" stroke-linejoin="round"/>
  <circle cx="24.5" cy="7.5" r="2.1" fill="#FFD39B"/>
  <circle cx="7.5" cy="24.5" r="1.6" fill="#CDEEDC"/>
</svg>
''';

  static const String avatar = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 36 36">
  <circle cx="18" cy="13.5" r="5.2" fill="#FF9B62" stroke="#6E3314" stroke-width="1.8"/>
  <path d="M8.5 28.5 C10 22.8 13.8 20.5 18 20.5 C22.2 20.5 26 22.8 27.5 28.5" fill="#B6AAFF" stroke="#4536AE" stroke-width="1.8" stroke-linecap="round"/>
</svg>
''';

  static const String audio = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40">
  <path d="M9 22 V19 C9 12.9 13.9 8 20 8 C26.1 8 31 12.9 31 19 V22" fill="none" stroke="#6555D8" stroke-width="2.4" stroke-linecap="round"/>
  <rect x="6.5" y="20.5" width="7" height="11.5" rx="3.5" fill="#B6AAFF" stroke="#4536AE" stroke-width="2"/>
  <rect x="26.5" y="20.5" width="7" height="11.5" rx="3.5" fill="#B6AAFF" stroke="#4536AE" stroke-width="2"/>
  <path d="M16.5 26 C18 24.5 22 24.5 23.5 26" fill="none" stroke="#FF9B62" stroke-width="2" stroke-linecap="round"/>
</svg>
''';

  static const String home = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40">
  <path d="M20 22 C20 14 25.5 9.5 31 10.5 C31 16.5 26.5 21.5 20 22 Z" fill="#9AE0BD" stroke="#236E4E" stroke-width="2" stroke-linejoin="round"/>
  <path d="M20 22 C20 15.5 15 11.5 10 12.5 C10.2 18 14.5 21.8 20 22 Z" fill="#CDEEDC" stroke="#236E4E" stroke-width="2" stroke-linejoin="round"/>
  <path d="M12.5 22.5 H27.5 L25.6 32 C25.3 33.4 24.1 34.3 22.7 34.3 H17.3 C15.9 34.3 14.7 33.4 14.4 32 L12.5 22.5 Z" fill="#FFBE94" stroke="#8C421C" stroke-width="2" stroke-linejoin="round"/>
  <line x1="11" y1="22.5" x2="29" y2="22.5" stroke="#8C421C" stroke-width="2.2" stroke-linecap="round"/>
</svg>
''';

  static const String outdoors = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40">
  <circle cx="11.5" cy="26.5" r="6" fill="#EEEAFF" stroke="#5344BE" stroke-width="2.1"/>
  <circle cx="28.5" cy="26.5" r="6" fill="#EEEAFF" stroke="#5344BE" stroke-width="2.1"/>
  <path d="M11.5 26.5 L18 16.5 H25 L28.5 26.5 M18 16.5 L21.5 26.5 H11.5" fill="none" stroke="#5344BE" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M15.5 13.5 H19.5 M24 13.5 H27.5 L26 16.5" fill="none" stroke="#FF9B62" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const String travel = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40">
  <circle cx="20" cy="21" r="11.5" fill="#CDEEDC" stroke="#236E4E" stroke-width="2"/>
  <path d="M10.5 21 H29.5 M20 9.5 C16.5 14 16.5 28 20 32.5 C23.5 28 23.5 14 20 9.5 Z" fill="none" stroke="#236E4E" stroke-width="1.6"/>
  <path d="M24 9 L33.5 7.5 L28.5 15.5 L27 12.2 Z" fill="#FF9B62" stroke="#8C421C" stroke-width="1.8" stroke-linejoin="round"/>
</svg>
''';

  static const String creative = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40">
  <rect x="6.5" y="13" width="27" height="19" rx="5.5" fill="#D8D1FF" stroke="#4536AE" stroke-width="2"/>
  <path d="M14 13 L16 9.5 H24 L26 13" fill="#EEEAFF" stroke="#4536AE" stroke-width="2" stroke-linejoin="round"/>
  <circle cx="20" cy="22.5" r="5.2" fill="#FFBE94" stroke="#4536AE" stroke-width="2"/>
  <circle cx="28.5" cy="17.5" r="1.4" fill="#4536AE"/>
</svg>
''';

  static const String smallJoys = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40">
  <path d="M9.5 16 H25.5 V25 C25.5 29.4 21.9 33 17.5 33 C13.1 33 9.5 29.4 9.5 25 V16 Z" fill="#FFBE94" stroke="#8C421C" stroke-width="2" stroke-linejoin="round"/>
  <path d="M25.5 18.5 H28.5 C30.4 18.5 32 20.1 32 22 C32 23.9 30.4 25.5 28.5 25.5 H25.5" fill="none" stroke="#8C421C" stroke-width="2" stroke-linecap="round"/>
  <path d="M14.5 12 C14.5 10.5 15.8 10.5 15.8 9 M20 12 C20 10.5 21.3 10.5 21.3 9" fill="none" stroke="#6555D8" stroke-width="2" stroke-linecap="round"/>
</svg>
''';

  static const String tech = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40">
  <rect x="6" y="12.5" width="28" height="17" rx="4.5" fill="#D8D1FF" stroke="#4536AE" stroke-width="2"/>
  <rect x="10.5" y="16.5" width="3.5" height="3.5" rx="1" fill="#FFFFFF" stroke="#4536AE" stroke-width="1.3"/>
  <rect x="16" y="16.5" width="3.5" height="3.5" rx="1" fill="#FFFFFF" stroke="#4536AE" stroke-width="1.3"/>
  <rect x="21.5" y="16.5" width="3.5" height="3.5" rx="1" fill="#FFFFFF" stroke="#4536AE" stroke-width="1.3"/>
  <rect x="26.5" y="16.5" width="3.5" height="3.5" rx="1" fill="#FFBE94" stroke="#8C421C" stroke-width="1.3"/>
  <rect x="12" y="23" width="16" height="3" rx="1.5" fill="#FF9B62"/>
</svg>
''';

  static const String general = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40">
  <rect x="8.5" y="16.5" width="23" height="15.5" rx="3.5" fill="#FFBE94" stroke="#8C421C" stroke-width="2"/>
  <rect x="6.5" y="12" width="27" height="5.5" rx="2.2" fill="#D8D1FF" stroke="#4536AE" stroke-width="2"/>
  <line x1="20" y1="12" x2="20" y2="32" stroke="#4536AE" stroke-width="2"/>
  <path d="M20 12 C16.5 7.5 12 8.5 13 12 M20 12 C23.5 7.5 28 8.5 27 12" fill="none" stroke="#4536AE" stroke-width="2" stroke-linecap="round"/>
</svg>
''';

  static String forCategory(WishCategory category) {
    return switch (category) {
      WishCategory.audio => audio,
      WishCategory.home => home,
      WishCategory.outdoors => outdoors,
      WishCategory.travel => travel,
      WishCategory.creative => creative,
      WishCategory.smallJoys => smallJoys,
      WishCategory.tech => tech,
      WishCategory.general => general,
    };
  }
}

/// Custom Wish Coin SVG emblem with optional gentle floating animation.
class WishCoinIcon extends StatefulWidget {
  const WishCoinIcon({
    super.key,
    this.size = 18,
    this.animate = false,
  });

  final double size;
  final bool animate;

  @override
  State<WishCoinIcon> createState() => _WishCoinIconState();
}

class _WishCoinIconState extends State<WishCoinIcon>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2800),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final svg = SvgPicture.string(
      WishySvgs.wishCoin,
      width: widget.size,
      height: widget.size,
    );
    final disableMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (!widget.animate || disableMotion || _controller == null) {
      return svg;
    }
    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller!.value);
        return Transform.translate(
          offset: Offset(0, -2.5 * t),
          child: Transform.rotate(
            angle: 0.08 * (t - 0.5),
            child: child,
          ),
        );
      },
      child: svg,
    );
  }
}

/// Concentric 8px nested tile holding a Wishy Duotone category SVG with top-lit depth.
class WishCategoryTile extends StatelessWidget {
  const WishCategoryTile({
    super.key,
    required this.category,
    this.size = 44,
    this.iconSize = 30,
  });

  final WishCategory category;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final bg = switch (category.tone) {
      'mint' => t.mintContainer,
      'peach' => t.peachContainer,
      _ => t.violetContainer,
    };
    final lip = switch (category.tone) {
      'mint' => t.mintLip,
      'peach' => t.isDark ? const Color(0xFF3A2015) : const Color(0xFFEBCBB7),
      _ => t.isDark ? const Color(0xFF251D54) : const Color(0xFFD5CEFA),
    };

    return TactileSurface(
      borderRadius: WishyShapes.tile,
      backgroundColor: bg,
      lipColor: lip,
      lipHeight: 2,
      shadowBlur: 6,
      shadowOffsetY: 3,
      shadowColor: t.cardDropShadow,
      padding: EdgeInsets.zero,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: SvgPicture.string(
            WishySvgs.forCategory(category),
            width: iconSize,
            height: iconSize,
          ),
        ),
      ),
    );
  }
}

class WishyAvatarBadge extends StatelessWidget {
  const WishyAvatarBadge({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    return TactileSurface(
      borderRadius: WishyShapes.pill,
      backgroundColor: t.peachContainer,
      borderColor: const Color(0x59FF9B62),
      lipColor: t.isDark ? const Color(0xFF3A2015) : const Color(0xFFE7C5B0),
      lipHeight: 2,
      shadowBlur: 7,
      shadowOffsetY: 3,
      shadowColor: t.cardDropShadow,
      padding: EdgeInsets.zero,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: SvgPicture.string(
            WishySvgs.avatar,
            width: size * 0.76,
            height: size * 0.76,
          ),
        ),
      ),
    );
  }
}

/// Full-pill coin badge displaying numeric value + Wish Coin SVG with crisp bottom depth.
class CoinPillBadge extends StatelessWidget {
  const CoinPillBadge({
    super.key,
    required this.amountText,
    this.highlighted = false,
  });

  final String amountText;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    return TactileSurface(
      borderRadius: WishyShapes.pill,
      backgroundColor: highlighted ? t.violetContainer : t.chipBg,
      lipColor: highlighted ? t.cardHighlightLip : t.chipLip,
      lipHeight: 2,
      shadowBlur: 7,
      shadowOffsetY: 3,
      shadowColor: t.cardDropShadow,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            amountText,
            style: context.textStyles.labelLarge?.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: highlighted ? t.onVioletContainer : context.colors.onSurface,
            ),
          ),
          const SizedBox(width: 4),
          const WishCoinIcon(size: 15),
        ],
      ),
    );
  }
}
