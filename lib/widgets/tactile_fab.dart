import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/wishy_theme.dart';

/// Truly floating 14px tactile peach FAB with overhead catchlight, solid 3D lip,
/// and satisfying physical press depression.
class TactileFab extends StatefulWidget {
  const TactileFab({
    super.key,
    required this.onPressed,
    this.visible = true,
    this.tooltip = 'Add a new wish',
  });

  final VoidCallback onPressed;
  final bool visible;
  final String tooltip;

  @override
  State<TactileFab> createState() => _TactileFabState();
}

class _TactileFabState extends State<TactileFab> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;

    return AnimatedScale(
      scale: widget.visible ? 1.0 : 0.72,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: widget.visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 180),
        child: IgnorePointer(
          ignoring: !widget.visible,
          child: Tooltip(
            message: widget.tooltip,
            child: Semantics(
              button: true,
              label: widget.tooltip,
              child: GestureDetector(
                onTapDown: (_) => setState(() => _pressed = true),
                onTapCancel: () => setState(() => _pressed = false),
                onTapUp: (_) {
                  setState(() => _pressed = false);
                  widget.onPressed();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  curve: Curves.easeOut,
                  width: 56,
                  height: 56,
                  transform: Matrix4.translationValues(0, _pressed ? 2.5 : 0, 0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(WishyShapes.hero),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [t.fabTop, t.fabBottom],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: t.fabLip,
                        offset: Offset(0, _pressed ? 1.0 : 3.5),
                        blurRadius: 0,
                      ),
                      BoxShadow(
                        color: t.fabGlow,
                        offset: Offset(0, _pressed ? 4 : 11),
                        blurRadius: _pressed ? 10 : 22,
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 10,
                        right: 10,
                        top: 1.5,
                        height: 1.5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: Colors.white.withValues(alpha: 0.52),
                          ),
                        ),
                      ),
                      Center(
                        child: Icon(
                          Symbols.add_rounded,
                          size: 28,
                          weight: 600,
                          color: t.fabInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
