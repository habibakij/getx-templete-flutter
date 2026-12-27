import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_template/app/core/widget/app_bottom_nav_bar.dart';
import 'package:getx_template/app/data/model/local/menu_item_model.dart';
import 'package:getx_template/app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:getx_template/app/modules/home/views/home_view.dart';
import 'package:getx_template/app/modules/profile/views/profile_view.dart';
import 'package:getx_template/app/modules/settings/views/settings_view.dart';
import 'package:getx_template/app/modules/task/views/task_view.dart';
import 'package:getx_template/l10n/app_localizations.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      MenuItemModel(title: l10n?.home ?? '', icon: Icons.home_rounded),
      MenuItemModel(title: l10n?.task ?? '', icon: Icons.task_alt_rounded),
      MenuItemModel(title: l10n?.profile ?? '', icon: Icons.person_rounded),
      MenuItemModel(title: l10n?.settings ?? '', icon: Icons.settings_rounded),
    ];

    return Obx(
      () => PopScope(
        canPop: controller.canPop,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.onBackPressed();
        },
        child: Scaffold(
          body: IndexedStack(
            index: controller.currentIndex.value,
            children: const [
              HomeView(),
              TaskView(),
              ProfileView(),
              SettingsView(),
            ],
          ),
          bottomNavigationBar: AppBottomNavBar(
            items: items,
            currentIndex: controller.currentIndex.value,
            onTap: controller.changeTab,
          ),
        ),
      ),
    );
  }
}
