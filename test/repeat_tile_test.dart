import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:ultimate_alarm_clock/app/modules/addOrUpdateAlarm/controllers/add_or_update_alarm_controller.dart';
import 'package:ultimate_alarm_clock/app/modules/addOrUpdateAlarm/views/repeat_tile.dart';
import 'package:ultimate_alarm_clock/app/modules/settings/controllers/theme_controller.dart';
import 'package:ultimate_alarm_clock/app/utils/constants.dart';

class _FakeThemeController extends GetxController implements ThemeController {
  @override
  final Rx<ThemeMode> currentTheme = ThemeMode.dark.obs;

  @override
  final Rx<Color> primaryBackgroundColor = kprimaryBackgroundColor.obs;

  @override
  final Rx<Color> secondaryBackgroundColor = ksecondaryBackgroundColor.obs;

  @override
  final Rx<Color> primaryTextColor = kprimaryTextColor.obs;

  @override
  final Rx<Color> secondaryTextColor = ksecondaryTextColor.obs;

  @override
  final Rx<Color> primaryDisabledTextColor = kprimaryDisabledTextColor.obs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAddOrUpdateAlarmController extends GetxController
    implements AddOrUpdateAlarmController {
  _FakeAddOrUpdateAlarmController({
    required this.themeController,
    required DateTime initialDate,
    required bool initialIsFutureDate,
  })  : selectedDate = initialDate.obs,
        isFutureDate = initialIsFutureDate.obs;

  @override
  final ThemeController themeController;

  @override
  final RxList<bool> repeatDays = List<bool>.filled(7, false).obs;

  @override
  final RxString daysRepeating = 'Never'.obs;

  @override
  final RxBool isDailySelected = false.obs;

  @override
  final RxBool isWeekdaysSelected = false.obs;

  @override
  final RxBool isCustomSelected = false.obs;

  @override
  final Rx<DateTime> selectedDate;

  @override
  final RxBool isFutureDate;

  @override
  void setIsDailySelected(bool value) {
    isDailySelected.value = value;
  }

  @override
  void setIsWeekdaysSelected(bool value) {
    isWeekdaysSelected.value = value;
  }

  @override
  void setIsCustomSelected(bool value) {
    isCustomSelected.value = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _buildTestApp({
  required AddOrUpdateAlarmController controller,
  required ThemeController themeController,
}) {
  return GetMaterialApp(
    home: Scaffold(
      body: RepeatTile(
        controller: controller,
        themeController: themeController,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Get.reset);

  testWidgets('preserves Ring On date when Done is tapped with no repeat days',
      (tester) async {
    final futureDate = DateTime.now().add(const Duration(days: 4));
    final themeController = _FakeThemeController();
    final alarmController = _FakeAddOrUpdateAlarmController(
      themeController: themeController,
      initialDate: futureDate,
      initialIsFutureDate: true,
    );

    await tester.pumpWidget(
      _buildTestApp(
        controller: alarmController,
        themeController: themeController,
      ),
    );

    await tester.tap(find.text('Repeat'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(alarmController.isFutureDate.value, isTrue);
    expect(alarmController.selectedDate.value, futureDate);
  });

  testWidgets('clears Ring On date when Done is tapped with Daily selected',
      (tester) async {
    final futureDate = DateTime.now().add(const Duration(days: 4));
    final themeController = _FakeThemeController();
    final alarmController = _FakeAddOrUpdateAlarmController(
      themeController: themeController,
      initialDate: futureDate,
      initialIsFutureDate: true,
    );

    await tester.pumpWidget(
      _buildTestApp(
        controller: alarmController,
        themeController: themeController,
      ),
    );

    await tester.tap(find.text('Repeat'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    expect(alarmController.isFutureDate.value, isFalse);
    expect(alarmController.selectedDate.value.year, now.year);
    expect(alarmController.selectedDate.value.month, now.month);
    expect(alarmController.selectedDate.value.day, now.day);
  });

  testWidgets('clears Ring On date when Done is tapped with Weekdays selected',
      (tester) async {
    final futureDate = DateTime.now().add(const Duration(days: 4));
    final themeController = _FakeThemeController();
    final alarmController = _FakeAddOrUpdateAlarmController(
      themeController: themeController,
      initialDate: futureDate,
      initialIsFutureDate: true,
    );

    await tester.pumpWidget(
      _buildTestApp(
        controller: alarmController,
        themeController: themeController,
      ),
    );

    await tester.tap(find.text('Repeat'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Weekdays'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(alarmController.isFutureDate.value, isFalse);
    expect(alarmController.repeatDays.any((day) => day), isTrue);
  });

  testWidgets(
      'preserves Ring On date when Daily is toggled on then off before Done',
      (tester) async {
    final futureDate = DateTime.now().add(const Duration(days: 4));
    final themeController = _FakeThemeController();
    final alarmController = _FakeAddOrUpdateAlarmController(
      themeController: themeController,
      initialDate: futureDate,
      initialIsFutureDate: true,
    );

    await tester.pumpWidget(
      _buildTestApp(
        controller: alarmController,
        themeController: themeController,
      ),
    );

    await tester.tap(find.text('Repeat'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(alarmController.isFutureDate.value, isTrue);
    expect(alarmController.selectedDate.value, futureDate);
  });
}
