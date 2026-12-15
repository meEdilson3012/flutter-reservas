import 'package:flutter/material.dart';

class FloatingPillNavItem {
  final String label;
  final IconData icon;

  const FloatingPillNavItem({
    required this.label,
    required this.icon,
  });
}

class FloatingPillBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<FloatingPillNavItem> items;

  const FloatingPillBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items = const [
      FloatingPillNavItem(label: 'Início', icon: Icons.home_outlined),
      FloatingPillNavItem(label: 'Serviços', icon: Icons.content_cut),
      FloatingPillNavItem(label: 'Reservas', icon: Icons.event_note_outlined),
     
    ],
  });

  @override
  Widget build(BuildContext context) {
    const double barHeight = 72;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Container(
          height: barHeight,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(barHeight / 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final bool isSelected = index == currentIndex;

              return _PillNavSlot(
                item: item,
                isSelected: isSelected,
                onTap: () => onTap(index),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _PillNavSlot extends StatelessWidget {
  final FloatingPillNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _PillNavSlot({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const double itemSize = 60;
    const Color activeGreen = Color(0xFF47F500);
    const Color inactiveCircleGrey = Color(0xFFECECEE);
    const Color darkIconColor = Color(0xFF141812);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: itemSize,
        width: isSelected ? null : itemSize,
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 22 : 0),
        decoration: BoxDecoration(
          color: isSelected ? activeGreen : inactiveCircleGrey,
          borderRadius: BorderRadius.circular(itemSize / 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              item.icon,
              color: darkIconColor,
              size: 24,
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: isSelected
                  ? Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Text(
                        item.label,
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          color: darkIconColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}