import 'package:flutter/material.dart';
import '../theme/wishy_theme.dart';

class WishyNavTab {
  const WishyNavTab({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Precision-flush detached floating pill bottom bar:
/// - Detached from screen edges with rounded pill shell and physical underside lip
/// - Recessed zero-padding inner track carved into the shell
/// - Exact 1/N-width 3D raised violet switch whose outer semicircular arc hugs
///   the leftmost and rightmost track corners flush (zero gap)
/// - Choreographed sink -> glowing trail -> mid-flight stretch -> spring pop animation
class SculptedFloatingDock extends StatefulWidget {
  const SculptedFloatingDock({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<WishyNavTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  State<SculptedFloatingDock> createState() => _SculptedFloatingDockState();
}

class _SculptedFloatingDockState extends State<SculptedFloatingDock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _travelCtrl;
  int _fromIndex = 0;
  int _toIndex = 0;

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.currentIndex;
    _toIndex = widget.currentIndex;
    _travelCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..value = 1.0;
  }

  @override
  void didUpdateWidget(covariant SculptedFloatingDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _fromIndex = oldWidget.currentIndex;
      _toIndex = widget.currentIndex;
      _travelCtrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _travelCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final dir = Directionality.of(context);
    final count = widget.tabs.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Container(
        padding: const EdgeInsets.all(5.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(WishyShapes.pill),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [t.dockShellTop, t.dockShellBottom],
          ),
          border: Border.all(color: t.dockBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: t.dockShellLip,
              offset: const Offset(0, 3.5),
              blurRadius: 0,
            ),
            BoxShadow(
              color: t.isDark
                  ? Colors.black.withValues(alpha: 0.52)
                  : const Color(0x2826233A),
              offset: const Offset(0, 13),
              blurRadius: 26,
              spreadRadius: -2,
            ),
          ],
        ),
        child: SizedBox(
          height: 58,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final trackWidth = constraints.maxWidth;
              final slotWidth = trackWidth / count;

              return AnimatedBuilder(
                animation: _travelCtrl,
                builder: (context, _) {
                  final raw = _travelCtrl.value;
                  final slideT = Curves.easeOutBack.transform(raw.clamp(0.0, 1.0));
                  final currentPos =
                      _fromIndex + (_toIndex - _fromIndex) * slideT;
                  final clampedPos = currentPos.clamp(0.0, (count - 1).toDouble());
                  final switchLeft = clampedPos * slotWidth;

                  // Mid-flight tactile dip + horizontal liquid stretch
                  final flightWave = raw < 1.0 ? (4 * raw * (1 - raw)) : 0.0;
                  final popOffsetY = -3.5 + (2.0 * flightWave);
                  final stretchX = 1.0 + (0.06 * flightWave);
                  final squishY = 1.0 - (0.05 * flightWave);

                  // Luminous sliding trail spanning fromIndex -> toIndex
                  final trailMin =
                      (_fromIndex < _toIndex ? _fromIndex : _toIndex) * slotWidth;
                  final trailSpan =
                      ((_toIndex - _fromIndex).abs() + 1) * slotWidth;
                  final trailOpacity =
                      (_fromIndex != _toIndex) ? (flightWave * 0.95) : 0.0;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Recessed carved pill groove (zero padding so switch kisses ends flush)
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(WishyShapes.pill),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: t.trackBg,
                              borderRadius: BorderRadius.circular(WishyShapes.pill),
                            ),
                            child: Stack(
                              children: [
                                // Recessed top inner shadow simulating carved track depth
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: 0,
                                  height: 10,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          t.trackInnerShadow,
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                // Subtle bottom inner lip catchlight
                                Positioned(
                                  left: 14,
                                  right: 14,
                                  bottom: 0,
                                  height: 1.2,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: t.isDark
                                          ? Colors.white.withValues(alpha: 0.08)
                                          : Colors.white.withValues(alpha: 0.85),
                                    ),
                                  ),
                                ),
                                // Luminous sliding trail flowing from previous to next button
                                if (trailOpacity > 0.01)
                                  Positioned.directional(
                                    textDirection: dir,
                                    start: trailMin,
                                    width: trailSpan,
                                    top: 2,
                                    bottom: 2,
                                    child: Opacity(
                                      opacity: trailOpacity,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            WishyShapes.pill,
                                          ),
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0x2E7B6BF0),
                                              Color(0x707B6BF0),
                                              Color(0x57FFB276),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Subtle engraved dividers between inactive slots
                      for (var i = 1; i < count; i++)
                        if (i != widget.currentIndex &&
                            i - 1 != widget.currentIndex)
                          Positioned.directional(
                            textDirection: dir,
                            start: i * slotWidth - 0.5,
                            top: 15,
                            bottom: 15,
                            width: 1,
                            child: ColoredBox(color: t.trackDivider),
                          ),

                      // Popping 3D Violet Switch Cap — exact slotWidth & full height (RTL-aware)
                      Positioned.directional(
                        textDirection: dir,
                        start: switchLeft,
                        width: slotWidth,
                        top: 0,
                        bottom: 0,
                        child: Transform.translate(
                          offset: Offset(0, popOffsetY),
                          child: Transform.scale(
                            scaleX: stretchX,
                            scaleY: squishY,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(WishyShapes.pill),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    t.switchTop,
                                    t.switchMid,
                                    t.switchBottom,
                                  ],
                                  stops: const [0.0, 0.6, 1.0],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: t.switchLip,
                                    offset: Offset(0, 3.5 - (1.5 * flightWave)),
                                    blurRadius: 0,
                                  ),
                                  BoxShadow(
                                    color: t.switchGlow,
                                    offset: const Offset(0, 8),
                                    blurRadius: 16,
                                    spreadRadius: -2,
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  // Top specular highlight rim
                                  Positioned(
                                    left: 12,
                                    right: 12,
                                    top: 1,
                                    height: 1.5,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(99),
                                        color: Colors.white.withValues(alpha: 0.42),
                                      ),
                                    ),
                                  ),
                                  // Glowing warm peach hardware indicator ridge
                                  Positioned(
                                    top: 4.5,
                                    left: 0,
                                    right: 0,
                                    child: Center(
                                      child: Container(
                                        width: 16,
                                        height: 2.6,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(99),
                                          color: const Color(0xFFFFD4A8),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0xD9FFB276),
                                              blurRadius: 6,
                                            ),
                                          ],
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

                      // Interactive tab buttons riding cleanly on top of the track/switch
                      Row(
                        children: List.generate(count, (i) {
                          final tab = widget.tabs[i];
                          final selected = i == widget.currentIndex;
                          return Expanded(
                            child: Semantics(
                              selected: selected,
                              button: true,
                              label: tab.label,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => widget.onSelect(i),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOutBack,
                                  transform: Matrix4.translationValues(
                                    0,
                                    selected ? -3.5 : 0,
                                    0,
                                  ),
                                  padding: const EdgeInsets.only(top: 6, bottom: 2),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AnimatedScale(
                                        duration: const Duration(milliseconds: 240),
                                        curve: Curves.easeOutBack,
                                        scale: selected ? 1.08 : 1.0,
                                        child: Icon(
                                          selected ? tab.activeIcon : tab.icon,
                                          size: 22,
                                          color: selected
                                              ? Colors.white
                                              : context.colors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 1.5),
                                      AnimatedDefaultTextStyle(
                                        duration: const Duration(milliseconds: 200),
                                        style: context.textStyles.labelSmall!.copyWith(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.1,
                                          color: selected
                                              ? Colors.white
                                              : context.colors.onSurfaceVariant,
                                        ),
                                        child: Text(
                                          tab.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
