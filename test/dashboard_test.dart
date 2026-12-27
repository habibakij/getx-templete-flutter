import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:getx_template/app/core/constants/app_constants.dart';
import 'package:getx_template/app/core/service/secure_store_service.dart';
import 'package:getx_template/app/core/theme/app_theme.dart';
import 'package:getx_template/app/core/widget/central_app_bar.dart';
import 'package:getx_template/app/core/widget/empty_state_view.dart';
import 'package:getx_template/app/data/model/remote/response_model/post_model.dart';
import 'package:getx_template/app/data/repository/task_repository.dart';
import 'package:getx_template/app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:getx_template/app/modules/home/controllers/home_controller.dart';
import 'package:getx_template/app/modules/settings/controllers/settings_controller.dart';
import 'package:getx_template/app/modules/task/controllers/task_controller.dart';
import 'package:getx_template/app/modules/task/views/widgets/load_more_footer.dart';
import 'package:getx_template/app/modules/task/views/widgets/post_tile.dart';
import 'package:getx_template/app/routes/app_pages.dart';
import 'package:getx_template/app/routes/app_routes.dart';
import 'package:getx_template/l10n/app_localizations.dart';

/// Mirrors [MyApp] from main.dart, but starts at [initialRoute] to skip the splash delay.
Widget buildApp(String initialRoute) {
  return GetBuilder<SettingsController>(builder: (settings) {
    return GetMaterialApp(
      theme: AppTheme.light(settings.primaryColor),
      darkTheme: AppTheme.dark(settings.primaryColor),
      themeMode: settings.flutterThemeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: initialRoute,
      getPages: AppPages.routes,
    );
  });
}

Finder navTab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Finder appBarTitle(String title) =>
    find.descendant(of: find.byType(CentralAppBar), matching: find.text(title));

Future<void> pumpApp(WidgetTester tester, String route) async {
  // Phone-sized surface (~393x873 logical pixels).
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(buildApp(route));
  await tester.pumpAndSettle();
}

/// Stands in for the network so tab tests stay offline and deterministic.
class FakeTaskRepository implements TaskRepository {
  /// Full dataset, served in pages like the real `_page`/`_limit` API.
  List<PostModel> posts = [];
  Object? error;

  /// [error] is only thrown for this page and later ones.
  int errorFromPage = 1;
  final requestedPages = <int>[];

  int get calls => requestedPages.length;

  @override
  Future<List<PostModel>?> getPosts({int page = 1, int limit = AppConstants.postPageSize}) async {
    requestedPages.add(page);
    if (error != null && page >= errorFromPage) throw error!;
    return posts.skip((page - 1) * limit).take(limit).toList();
  }
}

List<PostModel> generatePosts(int count) => List.generate(
      count,
      (i) => PostModel(userId: 1, id: i + 1, title: 'Post ${i + 1}', body: 'Body ${i + 1}'),
    );

late FakeTaskRepository fakeTaskRepository;

Future<void> initServices(Map<String, String> storedValues) async {
  Get.testMode = true;
  fakeTaskRepository = Get.put<TaskRepository>(FakeTaskRepository()) as FakeTaskRepository;
  FlutterSecureStorage.setMockInitialValues(storedValues);
  Get.put<SecureStorageService>(SecureStorageService(), permanent: true);
  await Get.put<SettingsController>(SettingsController(), permanent: true).initSettings();
}

void main() {
  setUp(() => initServices({}));

  tearDown(Get.reset);

  testWidgets('shows four tabs with Home selected and its empty state', (tester) async {
    await pumpApp(tester, AppRoutes.dashboard);

    expect(find.byType(NavigationDestination), findsNWidgets(4));
    for (final label in ['Home', 'Task', 'Profile', 'Settings']) {
      expect(navTab(label), findsOneWidget);
    }
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 0);
    expect(appBarTitle('Home'), findsOneWidget);
    expect(find.text('Nothing to Show Yet'), findsOneWidget);
  });

  testWidgets('switching tabs shows each screen with its own AppBar and empty state',
      (tester) async {
    await pumpApp(tester, AppRoutes.dashboard);

    await tester.tap(navTab('Task'));
    await tester.pumpAndSettle();
    expect(appBarTitle('My Tasks'), findsOneWidget);
    expect(find.text('No Tasks Yet'), findsOneWidget);

    await tester.tap(navTab('Profile'));
    await tester.pumpAndSettle();
    expect(appBarTitle('My Profile'), findsOneWidget);
    expect(find.text('Your Profile Is Empty'), findsOneWidget);

    await tester.tap(navTab('Settings'));
    await tester.pumpAndSettle();
    expect(appBarTitle('Settings'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);

    expect(find.byType(EmptyStateView, skipOffstage: false), findsNWidgets(3));
    expect(Get.currentRoute, AppRoutes.dashboard);
  });

  testWidgets('tab state and controllers are preserved across switches', (tester) async {
    await pumpApp(tester, AppRoutes.dashboard);
    final homeController = Get.find<HomeController>();

    await tester.tap(navTab('Settings'));
    await tester.pumpAndSettle();
    final settingsList = find.byType(Scrollable).hitTestable().first;
    await tester.drag(settingsList, const Offset(0, -300));
    await tester.pumpAndSettle();
    final offset = tester.state<ScrollableState>(settingsList).position.pixels;
    expect(offset, greaterThan(0));

    await tester.tap(navTab('Home'));
    await tester.pumpAndSettle();
    await tester.tap(navTab('Settings'));
    await tester.pumpAndSettle();

    expect(
        tester.state<ScrollableState>(find.byType(Scrollable).hitTestable().first).position.pixels,
        offset);
    expect(identical(Get.find<HomeController>(), homeController), isTrue);
  });

  testWidgets('back button returns to Home before leaving the dashboard', (tester) async {
    await pumpApp(tester, AppRoutes.dashboard);
    final controller = Get.find<DashboardController>();

    await tester.tap(navTab('Profile'));
    await tester.pumpAndSettle();
    expect(controller.currentIndex.value, 2);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(controller.currentIndex.value, 0);
    expect(appBarTitle('Home'), findsOneWidget);
    expect(Get.currentRoute, AppRoutes.dashboard);
    expect(controller.canPop, isTrue);
  });

  testWidgets('task tab loads posts from the repository', (tester) async {
    fakeTaskRepository.posts = [
      PostModel(userId: 1, id: 1, title: 'First post', body: 'First body'),
      PostModel(userId: 1, id: 2, title: 'Second post', body: 'Second body'),
    ];
    await pumpApp(tester, AppRoutes.dashboard);
    await tester.tap(navTab('Task'));
    await tester.pumpAndSettle();

    expect(find.byType(PostTile), findsNWidgets(2));
    expect(find.text('First post'), findsOneWidget);
    expect(find.text('Second body'), findsOneWidget);
    expect(fakeTaskRepository.calls, 1);

    // Switching away and back must not refetch.
    await tester.tap(navTab('Home'));
    await tester.pumpAndSettle();
    await tester.tap(navTab('Task'));
    await tester.pumpAndSettle();
    expect(fakeTaskRepository.calls, 1);
  });

  testWidgets('task tab shows an error state and recovers on retry', (tester) async {
    fakeTaskRepository.error = Exception('offline');
    await pumpApp(tester, AppRoutes.dashboard);
    await tester.tap(navTab('Task'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't Load Tasks"), findsOneWidget);

    fakeTaskRepository
      ..error = null
      ..posts = [PostModel(userId: 1, id: 7, title: 'Recovered post', body: 'Body')];
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't Load Tasks"), findsNothing);
    expect(find.text('Recovered post'), findsOneWidget);
    expect(fakeTaskRepository.calls, 2);
  });

  testWidgets('task list loads the next page on scroll and stops at the last page', (tester) async {
    fakeTaskRepository.posts = generatePosts(25);
    await pumpApp(tester, AppRoutes.dashboard);
    await tester.tap(navTab('Task'));
    await tester.pumpAndSettle();
    expect(fakeTaskRepository.requestedPages.first, 1);

    final list = find.byType(Scrollable).hitTestable().first;
    await tester.scrollUntilVisible(find.text('Post 25'), 500, scrollable: list);
    await tester.pumpAndSettle();

    expect(fakeTaskRepository.requestedPages, [1, 2, 3]);
    expect(Get.find<TaskController>().posts.length, 25);
    expect(Get.find<TaskController>().hasMore.value, isFalse);
    expect(find.byType(LoadMoreFooter), findsNothing);
  });

  testWidgets('failed next page shows a footer retry that resumes paging', (tester) async {
    fakeTaskRepository
      ..posts = generatePosts(30)
      ..error = Exception('offline')
      ..errorFromPage = 2;
    await pumpApp(tester, AppRoutes.dashboard);
    await tester.tap(navTab('Task'));
    await tester.pumpAndSettle();

    final list = find.byType(Scrollable).hitTestable().first;
    await tester.scrollUntilVisible(find.byType(LoadMoreFooter), 500, scrollable: list);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextButton, 'Retry'), findsOneWidget);
    final callsAfterFailure = fakeTaskRepository.calls;

    // No automatic re-requests while the footer shows the error.
    await tester.pump(const Duration(seconds: 1));
    expect(fakeTaskRepository.calls, callsAfterFailure);

    fakeTaskRepository.error = null;
    await tester.tap(find.widgetWithText(TextButton, 'Retry'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Post 30'), 500, scrollable: list);
    await tester.pumpAndSettle();
    expect(Get.find<TaskController>().posts.length, 30);
    expect(find.byType(LoadMoreFooter), findsNothing);
  });

  testWidgets('tapping a task opens its details and back returns to the list', (tester) async {
    fakeTaskRepository.posts = [
      PostModel(userId: 3, id: 42, title: 'Detail title', body: 'Full detail body'),
    ];
    await pumpApp(tester, AppRoutes.dashboard);
    await tester.tap(navTab('Task'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Detail title'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.taskDetails);
    expect(appBarTitle('Task Details'), findsOneWidget);
    expect(find.text('Full detail body'), findsOneWidget);
    expect(find.text('User 3'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.dashboard);
    expect(appBarTitle('My Tasks'), findsOneWidget);
    expect(Get.find<DashboardController>().currentIndex.value, 1);
    expect(fakeTaskRepository.calls, 1);
  });

  testWidgets('task details without a task shows the not-found state', (tester) async {
    await pumpApp(tester, AppRoutes.taskDetails);
    expect(find.text('Task Not Found'), findsOneWidget);
  });

  for (final route in [AppRoutes.settings, AppRoutes.dashboard]) {
    testWidgets('settings toggles and theme work on $route', (tester) async {
      await pumpApp(tester, route);
      if (route == AppRoutes.dashboard) {
        await tester.tap(navTab('Settings'));
        await tester.pumpAndSettle();
      }
      final settings = Get.find<SettingsController>();
      final notificationSwitch = find.widgetWithText(SwitchListTile, 'Notifications');

      final before = settings.notifications;
      await tester.ensureVisible(notificationSwitch);
      await tester.pumpAndSettle();
      await tester.tap(notificationSwitch);
      await tester.pumpAndSettle();
      expect(settings.notifications, !before);
      expect(tester.widget<SwitchListTile>(notificationSwitch).value, !before);

      await tester.tap(find.byTooltip('Toggle Theme'));
      await tester.pumpAndSettle();
      expect(settings.themeMode, AppThemeMode.dark);
      expect(Theme.of(tester.element(notificationSwitch)).brightness, Brightness.dark);
    });
  }

  testWidgets('saved Bangla locale localizes tabs and AppBar titles', (tester) async {
    Get.reset();
    await initServices({'locale': 'bn'});
    await pumpApp(tester, AppRoutes.dashboard);

    for (final label in ['হোম', 'টাস্ক', 'প্রোফাইল', 'সেটিংস']) {
      expect(navTab(label), findsOneWidget);
    }
    await tester.tap(navTab('টাস্ক'));
    await tester.pumpAndSettle();
    expect(appBarTitle('আমার টাস্ক'), findsOneWidget);
  });
}
