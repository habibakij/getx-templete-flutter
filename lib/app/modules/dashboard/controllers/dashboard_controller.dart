import 'package:get/get.dart';

class DashboardController extends GetxController {
  static const int homeIndex = 0;

  final currentIndex = homeIndex.obs;

  void changeTab(int index) {
    if (index == currentIndex.value) return;
    currentIndex.value = index;
  }

  /// Android back: return to Home first, then let the system pop (exit).
  bool get canPop => currentIndex.value == homeIndex;

  void onBackPressed() => changeTab(homeIndex);
}
