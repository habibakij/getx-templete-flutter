import 'package:flutter/material.dart';
import 'package:getx_template/app/core/extension/app_extension.dart';
import 'package:getx_template/app/core/widget/regular_text.dart';
import 'package:getx_template/app/core/widget/section_sub_title.dart';

/// Reusable placeholder shown when a screen has no content yet.
class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final iconBoxSize = (constraints.maxWidth * 0.32).clamp(96.0, 140.0);
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: iconBoxSize,
                      height: iconBoxSize,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: iconBoxSize * 0.45, color: scheme.primary),
                    ),
                    const SizedBox(height: 24),
                    SectionSubTitle(label: title, textColor: scheme.onSurface),
                    const SizedBox(height: 8),
                    RegularText(
                      label: message,
                      centerAlign: true,
                      textColor: scheme.onSurfaceVariant,
                    ),
                    if (action != null) ...[
                      const SizedBox(height: 24),
                      action!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
