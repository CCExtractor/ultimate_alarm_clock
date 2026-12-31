import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:ultimate_alarm_clock/app/data/models/alarm_model.dart';
import 'package:ultimate_alarm_clock/app/modules/alarmChallenge/controllers/alarm_challenge_controller.dart';
import 'package:ultimate_alarm_clock/app/modules/alarmChallenge/views/alarm_challenge_view.dart';
import 'package:ultimate_alarm_clock/app/modules/alarmChallenge/views/maths_challenge_view.dart';
import 'package:ultimate_alarm_clock/app/modules/settings/controllers/theme_controller.dart';
import 'package:ultimate_alarm_clock/app/utils/constants.dart';

AlarmModel _buildAlarm({
  bool isMathsEnabled = false,
  int numMathsQuestions = 1,
  bool isShakeEnabled = false,
  int shakeTimes = 1,
  bool isQrEnabled = false,
  String qrValue = 'code-123',
  bool isPedometerEnabled = false,
  int numberOfSteps = 5,
}) {
  return AlarmModel(
    alarmTime: '08:00',
    alarmID: 'test-alarm-1',
    ownerId: 'owner-1',
    ownerName: 'Tester',
    lastEditedUserId: 'owner-1',
    mutexLock: false,
    isEnabled: true,
    days: List<bool>.filled(7, false),
    intervalToAlarm: 0,
    isActivityEnabled: false,
    minutesSinceMidnight: 480,
    isLocationEnabled: false,
    isSharedAlarmEnabled: false,
    isWeatherEnabled: false,
    location: '0.0,0.0',
    weatherTypes: const [],
    isMathsEnabled: isMathsEnabled,
    mathsDifficulty: Difficulty.Easy.index,
    numMathsQuestions: numMathsQuestions,
    isShakeEnabled: isShakeEnabled,
    shakeTimes: shakeTimes,
    isQrEnabled: isQrEnabled,
    qrValue: qrValue,
    isPedometerEnabled: isPedometerEnabled,
    numberOfSteps: numberOfSteps,
    activityInterval: 0,
    mainAlarmTime: '08:00',
    label: 'Test',
    isOneTime: false,
    snoozeDuration: 5,
    gradient: 0,
    ringtoneName: 'Default',
    note: '',
    deleteAfterGoesOff: false,
    showMotivationalQuote: false,
    volMax: 1.0,
    volMin: 0.0,
    activityMonitor: 0,
    ringOn: false,
    alarmDate: '',
    profile: 'Default',
    isGuardian: false,
    guardianTimer: 0,
    guardian: '',
    isCall: false,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const sensorsMethodChannel = MethodChannel(
    'dev.fluttercommunity.plus/sensors/method',
  );
  const accelerometerChannel = MethodChannel(
    'dev.fluttercommunity.plus/sensors/accelerometer',
  );
  const scannerMethodChannel = MethodChannel(
    'dev.steenbakker.mobile_scanner/scanner/method',
  );
  const scannerEventChannel = MethodChannel(
    'dev.steenbakker.mobile_scanner/scanner/event',
  );
  const permissionChannel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );
  const stepCountChannel = MethodChannel('step_count');
  const audioSessionChannel = MethodChannel('com.ryanheise.audio_session');
  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );
  const pathProviderChannel = MethodChannel(
    'plugins.flutter.io/path_provider',
  );

  final audioSessionCalls = <String>[];

  Future<void> pumpChallengeApp(
    WidgetTester tester,
    AlarmModel alarm, {
    Widget? challengePage,
  }) async {
    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: '/alarm-ring',
        getPages: [
          GetPage(
            name: '/alarm-ring',
            page: () => const Scaffold(body: Text('ring')),
          ),
          GetPage(
            name: '/alarm-challenge',
            page: () => challengePage ?? AlarmChallengeView(),
            binding: BindingsBuilder(() {
              Get.put(AlarmChallengeController());
            }),
          ),
          GetPage(
            name: '/bottom-navigation-bar',
            page: () => const Scaffold(body: Text('home')),
          ),
        ],
      ),
    );
    await tester.pump();
    Get.toNamed('/alarm-challenge', arguments: alarm);
    await tester.pump();
  }

  Future<void> stopControllerTimer() async {
    if (Get.isRegistered<AlarmChallengeController>()) {
      Get.find<AlarmChallengeController>().isTimerEnabled = false;
    }
  }

  setUp(() {
    audioSessionCalls.clear();

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    messenger.setMockMethodCallHandler(
      secureStorageChannel,
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(
      pathProviderChannel,
      (_) async => '/tmp',
    );
    messenger.setMockMethodCallHandler(sensorsMethodChannel, (_) async => null);
    messenger.setMockMethodCallHandler(accelerometerChannel, (_) async => null);
    messenger.setMockMethodCallHandler(scannerMethodChannel, (call) async {
      if (call.method == 'start') {
        return <String, dynamic>{
          'textureId': 1,
          'size': <String, dynamic>{'width': 100.0, 'height': 100.0},
          'numberOfCameras': 1,
        };
      }
      return null;
    });
    messenger.setMockMethodCallHandler(scannerEventChannel, (_) async => null);
    messenger.setMockMethodCallHandler(permissionChannel, (call) async {
      if (call.method == 'requestPermissions') {
        final perms = List<int>.from(call.arguments as List);
        return <int, int>{for (final perm in perms) perm: 1};
      }
      return 1;
    });
    messenger.setMockMethodCallHandler(stepCountChannel, (_) async => null);
    messenger.setMockMethodCallHandler(audioSessionChannel, (call) async {
      audioSessionCalls.add(call.method);
      return null;
    });

    Get.put(ThemeController(), permanent: true);
  });

  tearDown(() async {
    await stopControllerTimer();
    Get.reset();
  });

  testWidgets('completing maths challenge preserves isMathsEnabled', (
    tester,
  ) async {
    final alarm = _buildAlarm(isMathsEnabled: true, numMathsQuestions: 1);
    await pumpChallengeApp(tester, alarm);

    final controller = Get.find<AlarmChallengeController>();
    controller.isTimerEnabled = false;

    controller.numMathsQuestions.value = 0;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(alarm.isMathsEnabled, isTrue);
    expect(controller.isMathsOngoing.value, Status.completed);
    expect(Get.currentRoute, '/bottom-navigation-bar');
    expect(audioSessionCalls, isEmpty);
  });

  testWidgets('completing shake challenge preserves isShakeEnabled', (
    tester,
  ) async {
    final alarm = _buildAlarm(isShakeEnabled: true, shakeTimes: 2);
    await pumpChallengeApp(tester, alarm);

    final controller = Get.find<AlarmChallengeController>();
    controller.isTimerEnabled = false;
    controller.shakedCount.value = 2;
    controller.isShakeOngoing.value = Status.ongoing;
    await tester.pump();

    controller.shakedCount.value = 0;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(alarm.isShakeEnabled, isTrue);
    expect(controller.isShakeOngoing.value, Status.completed);
    expect(Get.currentRoute, '/bottom-navigation-bar');
    expect(audioSessionCalls, isEmpty);
  });

  testWidgets('completing QR challenge preserves isQrEnabled', (tester) async {
    final alarm = _buildAlarm(isQrEnabled: true, qrValue: 'alarm-qr-42');
    await pumpChallengeApp(tester, alarm);

    final controller = Get.find<AlarmChallengeController>();
    controller.isTimerEnabled = false;

    controller.qrValue.value = 'alarm-qr-42';
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(alarm.isQrEnabled, isTrue);
    expect(controller.isQrOngoing.value, Status.completed);
    expect(Get.currentRoute, '/bottom-navigation-bar');
    expect(audioSessionCalls, isEmpty);
  });

  testWidgets('completing pedometer challenge preserves isPedometerEnabled', (
    tester,
  ) async {
    final alarm = _buildAlarm(isPedometerEnabled: true, numberOfSteps: 5);
    await pumpChallengeApp(tester, alarm);

    final controller = Get.find<AlarmChallengeController>();
    controller.isTimerEnabled = false;
    await tester.pump();

    controller.stepsCount.value = 5;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(alarm.isPedometerEnabled, isTrue);
    expect(controller.isPedometerOngoing.value, Status.completed);
    expect(Get.currentRoute, '/bottom-navigation-bar');
    expect(audioSessionCalls, isEmpty);
  });

  testWidgets('pedometer unavailable fallback preserves isPedometerEnabled', (
    tester,
  ) async {
    final alarm = _buildAlarm(isPedometerEnabled: true, numberOfSteps: 5);
    await pumpChallengeApp(tester, alarm);

    final controller = Get.find<AlarmChallengeController>();
    controller.isTimerEnabled = false;
    await tester.pump();

    controller.stepsCount.value = -1;
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));

    expect(alarm.isPedometerEnabled, isTrue);
    expect(controller.isPedometerOngoing.value, Status.completed);
    expect(Get.currentRoute, '/bottom-navigation-bar');
    expect(audioSessionCalls, isEmpty);
  });

  testWidgets(
    'completing multi-challenge alarm keeps both flags enabled',
    (tester) async {
      final alarm = _buildAlarm(
        isMathsEnabled: true,
        numMathsQuestions: 1,
        isShakeEnabled: true,
        shakeTimes: 1,
      );
      await pumpChallengeApp(tester, alarm);

      final controller = Get.find<AlarmChallengeController>();
      controller.isTimerEnabled = false;

      // Finish maths first; alarm should stay on challenge selection.
      Get.to(() => const Scaffold(body: Text('maths')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      controller.numMathsQuestions.value = 0;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(alarm.isMathsEnabled, isTrue);
      expect(alarm.isShakeEnabled, isTrue);
      expect(controller.isMathsOngoing.value, Status.completed);
      expect(Get.currentRoute, '/alarm-challenge');

      // Now finish shake; all challenges are complete.
      Get.to(() => const Scaffold(body: Text('shake')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      controller.shakedCount.value = 1;
      controller.isShakeOngoing.value = Status.ongoing;
      await tester.pump();
      controller.shakedCount.value = 0;
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(alarm.isMathsEnabled, isTrue);
      expect(alarm.isShakeEnabled, isTrue);
      expect(controller.isShakeOngoing.value, Status.completed);
      expect(Get.currentRoute, '/bottom-navigation-bar');
      expect(audioSessionCalls, isEmpty);
    },
  );

  testWidgets(
    'answering final maths question via UI keeps completed status',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final alarm = _buildAlarm(isMathsEnabled: true, numMathsQuestions: 1);
      await pumpChallengeApp(tester, alarm);

      final controller = Get.find<AlarmChallengeController>();
      controller.isTimerEnabled = false;
      controller.isMathsOngoing.value = Status.ongoing;
      Get.to(() => MathsChallengeView());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      for (final digit in controller.mathsAnswer.toString().split('')) {
        controller.onButtonPressed(digit);
      }
      await tester.pump();

      await tester.tap(find.byIcon(Icons.done));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(alarm.isMathsEnabled, isTrue);
      expect(controller.isMathsOngoing.value, Status.completed);
      expect(Get.currentRoute, '/bottom-navigation-bar');
      expect(audioSessionCalls, isEmpty);
    },
  );

  testWidgets(
    'wrong answer delay does not overwrite completed maths status',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final alarm = _buildAlarm(isMathsEnabled: true, numMathsQuestions: 1);
      await pumpChallengeApp(tester, alarm);

      final controller = Get.find<AlarmChallengeController>();
      controller.isTimerEnabled = false;
      controller.isMathsOngoing.value = Status.ongoing;
      Get.to(() => MathsChallengeView());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Trigger a wrong answer to schedule the 1s Status.ongoing callback.
      controller.displayValue.value = (controller.mathsAnswer + 1).toString();
      await tester.tap(find.byIcon(Icons.done));
      await tester.pump();

      // Complete the challenge before the delayed callback fires.
      controller.displayValue.value = controller.mathsAnswer.toString();
      await tester.tap(find.byIcon(Icons.done));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(alarm.isMathsEnabled, isTrue);
      expect(controller.isMathsOngoing.value, Status.completed);
      expect(Get.currentRoute, '/bottom-navigation-bar');
      expect(audioSessionCalls, isEmpty);
    },
  );

  testWidgets('closing before completion preserves flags and resumes alarm', (
    tester,
  ) async {
    final alarm = _buildAlarm(isMathsEnabled: true, numMathsQuestions: 1);
    await pumpChallengeApp(tester, alarm);

    final controller = Get.find<AlarmChallengeController>();
    controller.isTimerEnabled = false;

    Get.offAllNamed('/bottom-navigation-bar');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(alarm.isMathsEnabled, isTrue);
    expect(controller.isMathsOngoing.value, isNot(Status.completed));
    expect(controller.isClosed, isTrue);
    expect(audioSessionCalls, isNotEmpty);
  });
}
