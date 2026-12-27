import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:getx_template/app/core/theme/app_colors.dart';
import 'package:getx_template/app/core/widget/regular_text.dart';
import 'package:getx_template/app/core/widget/section_title.dart';

/// App-level, configurable AppBar shared by all screens.
///
/// Provide either [titleText] (with optional [subtitle]), [titleWidgets],
/// or [title]. Screen-specific behavior is passed in, never hardcoded here.
class CentralAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Color backgroundColor;
  final Color? foregroundColor;
  final Widget? title;
  final Widget? titleWidgets;
  final String? titleText;
  final String? subtitle;
  final bool centerTitle;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final double elevation;
  final double? toolbarHeight;
  final double? scrolledUnderElevation;

  /// Overrides the status-bar style. When null, [AppBar] derives it from
  /// [backgroundColor] so icons stay legible in light and dark themes.
  final SystemUiOverlayStyle? systemOverlayStyle;

  const CentralAppBar({
    super.key,
    this.backgroundColor = AppColors.primary,
    this.foregroundColor,
    this.title,
    this.titleWidgets,
    this.titleText,
    this.subtitle,
    this.centerTitle = true,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.actions,
    this.bottom,
    this.elevation = 0,
    this.toolbarHeight,
    this.scrolledUnderElevation,
    this.systemOverlayStyle,
  }) : assert(
          title != null || titleWidgets != null || titleText != null,
          'Either title, titleWidgets or titleText must be provided',
        );

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: elevation,
      scrolledUnderElevation: scrolledUnderElevation,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      centerTitle: centerTitle,
      title: titleWidgets ?? title ?? _buildTextTitle(context),
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
      actions: actions?.isNotEmpty == true ? actions : null,
      bottom: bottom,
      toolbarHeight: toolbarHeight,
      systemOverlayStyle: systemOverlayStyle,
    );
  }

  Widget _buildTextTitle(BuildContext context) {
    final header = SectionHeader(label: titleText ?? '', textColor: foregroundColor);
    if (subtitle == null || subtitle!.isEmpty) return header;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        header,
        RegularText(
          label: subtitle!,
          maxLine: 1,
          textColor: foregroundColor ?? Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        (toolbarHeight ?? kToolbarHeight) + (bottom?.preferredSize.height ?? 0),
      );
}
