import 'dart:ui';

import 'package:flutter/material.dart';

class LiquidGlassNavItem {
  final IconData icon;
  final String label;

  const LiquidGlassNavItem({required this.icon, required this.label});
}

class LiquidGlassNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<LiquidGlassNavItem> items;
  final VoidCallback? onCenterTap;

  const LiquidGlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.onCenterTap,
  });

  @override
  State<LiquidGlassNavBar> createState() => _LiquidGlassNavBarState();
}

class _LiquidGlassNavBarState extends State<LiquidGlassNavBar>
    with SingleTickerProviderStateMixin {
  late AnimationController bounceController;
  late Animation<double> bounceAnimation;

  @override
  void initState() {
    super.initState();

    bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      lowerBound: 0.92,
      upperBound: 1.0,
    );

    bounceAnimation = CurvedAnimation(
      parent: bounceController,
      curve: Curves.easeOutBack,
    );

    bounceController.value = 1.0;
  }

  @override
  void dispose() {
    bounceController.dispose();
    super.dispose();
  }

  void handleTap(int index) {
    bounceController.reverse().then((_) {
      bounceController.forward();
    });

    widget.onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final glassColor = isDark
        ? Colors.white.withOpacity(0.08)
        : Colors.white.withOpacity(0.68);

    final borderColor = isDark
        ? Colors.white.withOpacity(0.13)
        : Colors.white.withOpacity(0.85);

    final shadowColor = isDark
        ? Colors.black.withOpacity(0.50)
        : Colors.black.withOpacity(0.16);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: SizedBox(
          height: 88,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(34),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: Container(
                    height: 72,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: glassColor,
                      borderRadius: BorderRadius.circular(34),
                      border: Border.all(color: borderColor, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: shadowColor,
                          blurRadius: 28,
                          offset: const Offset(0, 14),
                        ),
                        BoxShadow(
                          color: const Color(0xFF22C55E).withOpacity(0.10),
                          blurRadius: 30,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(child: _buildItem(0, isDark)),
                        Expanded(child: _buildItem(1, isDark)),
                        Expanded(child: _buildItem(2, isDark)),
                        const SizedBox(width: 70),
                        Expanded(child: _buildItem(3, isDark)),
                        Expanded(child: _buildItem(4, isDark)),
                        Expanded(child: _buildItem(5, isDark)),
                      ],
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 26,
                child: GestureDetector(
                  onTap: widget.onCenterTap,
                  child: ScaleTransition(
                    scale: bounceAnimation,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF86EFAC),
                            Color(0xFF22C55E),
                            Color(0xFF16A34A),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF22C55E).withOpacity(0.42),
                            blurRadius: 28,
                            offset: const Offset(0, 10),
                          ),
                          BoxShadow(
                            color: Colors.white.withOpacity(
                              isDark ? 0.08 : 0.55,
                            ),
                            blurRadius: 16,
                            offset: const Offset(-4, -4),
                          ),
                        ],
                        border: Border.all(
                          color: Colors.white.withOpacity(0.72),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(int index, bool isDark) {
    if (index >= widget.items.length) {
      return const SizedBox.shrink();
    }

    final item = widget.items[index];
    final selected = widget.currentIndex == index;

    final selectedGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
    );

    final iconColor = selected
        ? Colors.white
        : (isDark ? Colors.white70 : const Color(0xFF475569));

    final textColor = selected
        ? Colors.white
        : (isDark ? Colors.white60 : const Color(0xFF64748B));

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => handleTap(index),
      child: AnimatedScale(
        scale: selected ? 1.06 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 9),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
          decoration: BoxDecoration(
            gradient: selected ? selectedGradient : null,
            color: selected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: const Color(0xFF22C55E).withOpacity(0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 7),
                    ),
                  ]
                : [],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.35),
                            blurRadius: 12,
                          ),
                        ]
                      : [],
                ),
                child: Icon(
                  item.icon,
                  color: iconColor,
                  size: selected ? 21 : 20,
                ),
              ),
              const SizedBox(height: 1),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                style: TextStyle(
                  color: textColor,
                  fontSize: selected ? 9.5 : 9,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
