import 'package:flutter/material.dart';
import 'package:getx_template/app/core/extension/app_extension.dart';
import 'package:getx_template/app/data/model/local/menu_item_model.dart';

/// App-level bottom navigation bar. Stateless: the selected index and the
/// tap handler are owned by the caller (e.g. a GetX controller).
class AppBottomNavBar extends StatelessWidget {
  final List<MenuItemModel> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary.withValues(alpha: 0.12),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => context.textTheme.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          if (index != currentIndex) onTap(index);
        },
        destinations: items
            .map((item) => NavigationDestination(icon: Icon(item.icon), label: item.title))
            .toList(),
      ),
    );
  }
}
