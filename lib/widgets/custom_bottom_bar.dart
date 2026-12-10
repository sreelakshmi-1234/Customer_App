import 'package:flutter/material.dart';

import '../utils/ui_constants.dart';

class BottomItem {
  final Widget? iconWidget;
  final Widget? unselectedIconWidget;
  final String label;
  final int badgeCount;
  final double? iconSize;
  final double? iconSizeSelected;
  final double? iconSizeUnselected;
  const BottomItem({
    this.iconWidget,
    this.unselectedIconWidget,
    required this.label,
    this.badgeCount = 0,
    this.iconSize,
    this.iconSizeSelected,
    this.iconSizeUnselected,
  }) : assert(
         iconWidget != null || unselectedIconWidget != null,
         'Provide either icon, iconWidget, or unselectedIconWidget',
       );
}

class CustomBottomBar extends StatelessWidget {
  final List<BottomItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isDark;

  const CustomBottomBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.isDark = false,
  }) : assert(items.length >= 2);

  @override
  Widget build(BuildContext context) {
    final Color bgColor = isDark ? Colors.black : AppColors.surface;
    final Color selectedColor = isDark
        ? Colors.white
        : AppColors.bottombarfocused;
    final Color unselectedColor = isDark
        ? Colors.grey.shade500
        : AppColors.bottombarunfocused;

    return Container(
      height: 80,
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (int i = 0; i < items.length; i++)
            _BottomNavButton(
              item: items[i],
              selected: i == currentIndex,
              selectedColor: selectedColor,
              unselectedColor: unselectedColor,
              onTap: () => onTap(i),
              isDark: isDark,
            ),
        ],
      ),
    );
  }
}

class _BottomNavButton extends StatelessWidget {
  final BottomItem item;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;
  final Color unselectedColor;
  final bool isDark;

  const _BottomNavButton({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.selectedColor,
    required this.unselectedColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 45,
                  width: 45,
                  decoration: BoxDecoration(
                    color: selected ? selectedColor : const Color(0xFFF4F4F6),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SizedBox(
                      height: selected
                          ? (item.iconSizeSelected ?? item.iconSize ?? 25)
                          : (item.iconSizeUnselected ?? item.iconSize ?? 25),
                      width: selected
                          ? (item.iconSizeSelected ?? item.iconSize ?? 25)
                          : (item.iconSizeUnselected ?? item.iconSize ?? 25),
                      child: FittedBox(
                        child: selected
                            ? (item.iconWidget ?? item.unselectedIconWidget!)
                            : (item.unselectedIconWidget ?? item.iconWidget!),
                      ),
                    ),
                  ),
                ),
                if (item.badgeCount > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        item.badgeCount.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Text(
              item.label,
              style: AppTextStyles.roboto.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: selected
                    ? (isDark ? Colors.white : AppColors.bottombarfocused)
                    : unselectedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
