import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../data/errors/errors.dart';
import '../../../data/models/users.dart';
import '../../../data/repository/database_repository.dart';
import '../../../data/services/bluetooth_services.dart';
import '../../../data/values/colors.dart';
import '../../../data/values/keys.dart';
import '../../../routes/app_pages.dart';
import '../../home/controllers/home_controller.dart';
import '../../training/views/screens/finishing_training.dart';
import '../../training/views/screens/start_training.dart';

class StartTrainingController extends GetxController {
  final FlashTrainerBluetoothServices bluetoothServices =
      Get.find<FlashTrainerBluetoothServices>();
  final DatabaseRepository repository;

  StartTrainingController({required this.repository});

  final users = <Users>[].obs;
  final allPodsSelected = <int>[1, 2, 3, 4].obs;
  final name = "".obs;
  final time = "30".obs;
  final trainingTime = 0.obs;
  final trainingMsg = "".obs;

  // Setup Flow Steps (1 to 4)
  final currentStep = 1.obs;

  // Screen 1: Grouping
  final activePodsCount = 4.obs;

  // Screen 2: Training Mode ('All at once', 'Focus', 'Home base', 'Sequence')
  final selectedTrainingMode = 'Sequence'.obs;

  // Screen 3: Sensing & Timing
  final sensingMethod = 'Touch'.obs; // 'Touch', 'Motion'
  final trainingTimeController = TextEditingController(text: "30");
  final trainingTimeUnit = 'sec'.obs; // 'sec' or 'min'
  final onActOffController =
      TextEditingController(text: "0.5"); // Always in seconds (sec)

  // Screen 4: Mode Specific Settings
  // Home base
  final homePodIndex = 1.obs;
  final homePodColor = 'Blue'.obs;
  final targetPodColor = 'Green'.obs;

  // Focus
  final focusTargetColor = 'Green'.obs;
  final focusDistractionColor = 'Red'.obs;

  // All at once
  final generalPodColor = 'Blue'.obs;
  final differentPodColor = 'Red'.obs;

  @override
  void onInit() {
    users.assignAll(repository.readUsers());
    ever(users, (_) => repository.writeUsers(users));
    super.onInit();
  }

  @override
  void onClose() {
    trainingTimeController.dispose();
    onActOffController.dispose();
    super.onClose();
  }

  void nextStep() {
    if (currentStep.value < 4) {
      currentStep.value++;
    }
  }

  void previousStep() {
    if (currentStep.value > 1) {
      currentStep.value--;
    }
  }

  void resetSetup() {
    currentStep.value = 1;
  }

  int get calculatedTrainingSeconds {
    final parsed = int.tryParse(trainingTimeController.text.trim()) ?? 30;
    return trainingTimeUnit.value == 'min' ? parsed * 60 : parsed;
  }

  int _colorToCode(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'red':
        return 1;
      case 'green':
        return 2;
      case 'yellow':
        return 3;
      case 'blue':
        return 4;
      case 'magenta':
        return 5;
      case 'cyan':
        return 6;
      default:
        return 1;
    }
  }

  int _sensingMethodToCode(String method) {
    switch (method.toLowerCase()) {
      case 'touch':
        return 1;
      case 'motion':
        return 2;
      default:
        return 1;
    }
  }

  /// Builds the formatted configuration payload array string for Home Base training:
  /// "3,<sensing_type>,<training_time_in_ms>,<on_act_of_ms>,<home_pod>,<home_color>,<other_color>,<pod_seq>"
  String buildHomeBasePayload() {
    final int sensingType = _sensingMethodToCode(sensingMethod.value);
    final int trainingTimeMs = calculatedTrainingSeconds * 1000;
    final double onActOffSec =
        double.tryParse(onActOffController.text.trim()) ?? 0.5;
    final int onActOffMs = (onActOffSec * 1000).toInt();
    final int homePod = homePodIndex.value;
    final int homeColor = _colorToCode(homePodColor.value);
    final int otherColor = _colorToCode(targetPodColor.value);
    final String podSeq = allPodsSelected.join(',');

    return "3,$sensingType,$trainingTimeMs,$onActOffMs,$homePod,$homeColor,$otherColor,$podSeq";
  }

  /// Constructs the formatted payload string according to the selected training mode
  String buildBluetoothPayloadForSelectedMode() {
    final mode = selectedTrainingMode.value;
    final int sensingType = _sensingMethodToCode(sensingMethod.value);

    if (mode == 'Home base' || mode == 'Home Base') {
      return buildHomeBasePayload();
    } else if (mode == 'All at once') {
      final int trainingTimeMs = calculatedTrainingSeconds * 1000;
      final double onActOffSec =
          double.tryParse(onActOffController.text.trim()) ?? 0.5;
      final int onActOffMs = (onActOffSec * 1000).toInt();
      final int genColor = _colorToCode(generalPodColor.value);
      final int diffColor = _colorToCode(differentPodColor.value);
      final String podSeq = allPodsSelected.join(',');
      return "1,$sensingType,$trainingTimeMs,$onActOffMs,$genColor,$diffColor,$podSeq";
    } else if (mode == 'Focus') {
      final int trainingTimeMs = calculatedTrainingSeconds * 1000;
      final double onActOffSec =
          double.tryParse(onActOffController.text.trim()) ?? 0.5;
      final int onActOffMs = (onActOffSec * 1000).toInt();
      final int targetCol = _colorToCode(focusTargetColor.value);
      final int distractCol = _colorToCode(focusDistractionColor.value);
      final String podSeq = allPodsSelected.join(',');
      return "2,$sensingType,$trainingTimeMs,$onActOffMs,$targetCol,$distractCol,$podSeq";
    } else {
      // Sequence / Normal
      final int trainingTimeMs = calculatedTrainingSeconds * 1000;
      final double onActOffSec =
          double.tryParse(onActOffController.text.trim()) ?? 0.5;
      final int onActOffMs = (onActOffSec * 1000).toInt();
      final int targetCol = _colorToCode(targetPodColor.value);
      final String podSeq = allPodsSelected.join(',');
      return "4,$sensingType,$trainingTimeMs,$onActOffMs,$targetCol,$podSeq";
    }
  }

  static const int totalPods = 6;

  bool get areAllPodsSelected => allPodsSelected.length == totalPods;

  void selectAllPods() {
    allPodsSelected.assignAll(List.generate(totalPods, (i) => i + 1));
    activePodsCount.value = allPodsSelected.length;
  }

  void togglePodSelection(int podId) {
    if (allPodsSelected.contains(podId)) {
      if (allPodsSelected.length > 1) {
        allPodsSelected.remove(podId);
      } else {
        AppErrorMsg.toastError(msg: "At least 1 pod must remain selected.");
      }
    } else {
      allPodsSelected.add(podId);
    }
    activePodsCount.value = allPodsSelected.length;
  }

  Color podIsActiveColor(int podId) {
    if (allPodsSelected.contains(podId)) {
      return AppColors.primaryElement;
    } else {
      return AppColors.primaryElementBg;
    }
  }

  String getDeviceName() {
    if (Get.isRegistered<HomeController>()) {
      return Get.find<HomeController>()
          .getDeviceName(bluetoothServices.connectedDevice.value)
          .value;
    }
    final device = bluetoothServices.connectedDevice.value;
    if (device != null) {
      return device.platformName.isNotEmpty
          ? device.platformName
          : device.advName.isNotEmpty
              ? device.advName
              : 'Connected Pod';
    }
    return 'No Device';
  }

  void startTraining() {
    if (allPodsSelected.isEmpty) {
      AppErrorMsg.toastError(msg: "Please select at least 1 active pod.");
      return;
    }
    if (name.value.trim().isEmpty) {
      name.value = "Athlete";
    }

    final durationSec = calculatedTrainingSeconds;
    time.value = durationSec.toString();

    Get.to(const StartTraining());
    _startTrainingSession();
  }

  void _startTrainingSession() async {
    trainingTime.value = int.parse(time.value);

    // Send formatted configuration payload to BLE_char_placeholder
    final String configPayload = buildBluetoothPayloadForSelectedMode();
    bluetoothServices.sendMessage(
      configPayload,
      AppKeys.setupTraining,
    );

    await Future.delayed(const Duration(milliseconds: 500));

    var activePodsToMessage = allPodsSelected.map((e) => e.toString()).toList();
    bluetoothServices.sendMessage(
        activePodsToMessage.join(','), AppKeys.activePods);
    await Future.delayed(const Duration(milliseconds: 500));
    bluetoothServices.sendMessage(time.value, AppKeys.trainingTime);

    Timer.periodic(const Duration(seconds: 1), (timer) {
      trainingMsg.value = "Ready";
      timer.cancel();
    });

    Timer.periodic(const Duration(seconds: 2), (timer) {
      trainingMsg.value = "Steady";
      timer.cancel();
    });

    Timer.periodic(const Duration(seconds: 3), (timer) {
      trainingMsg.value = "Go";
      timer.cancel();
    });

    Timer.periodic(const Duration(seconds: 4), (timer) {
      _startTimer();
      timer.cancel();
    });
  }

  void _startTimer() {
    Timer.periodic(const Duration(seconds: 1), (timer) {
      trainingTime.value--;
      if (trainingTime.value == 0) {
        finishingTraining();
        timer.cancel();
      }
    });
  }

  void finishingTraining() async {
    await bluetoothServices.listenToCharacteristics();
    await Future.delayed(const Duration(milliseconds: 500));
    Get.to(const FinishingTraining());
  }

  void saveTrainingData() {
    var newTraining = TrainingModel(
      trainingTime: DateFormat("hh:mm a").format(DateTime.now()),
      trainingDay: DateFormat("dd/MM/yyyy").format(DateTime.now()),
      podsUsedCount: bluetoothServices.podsActiveNumbers.isNotEmpty
          ? bluetoothServices.podsActiveNumbers.length
          : 1,
      pods: List.generate(
        bluetoothServices.podsActiveNumbers.isNotEmpty
            ? bluetoothServices.podsActiveNumbers.length
            : 1,
        (index) => Pods(
          wrongTouch: bluetoothServices.wrongTouchNumbers.isNotEmpty
              ? bluetoothServices.wrongTouchNumbers[index].toString()
              : '0',
          rightTouch: bluetoothServices.rightTouchNumbers.isNotEmpty
              ? bluetoothServices.rightTouchNumbers[index].toString()
              : '0',
          averageTime: bluetoothServices.averageTimeNumbers.isNotEmpty
              ? bluetoothServices.averageTimeNumbers[index].toString()
              : '0',
          podName: 'Pod ${index + 1}',
          activePods: bluetoothServices.podsActiveNumbers.isNotEmpty
              ? bluetoothServices.podsActiveNumbers[index].toString()
              : '0',
        ),
      ),
    );

    var existingUserIndex =
        users.indexWhere((user) => user.userName == name.value);

    if (existingUserIndex != -1) {
      users[existingUserIndex].training.add(newTraining);
      users.refresh();
      AppErrorMsg.toastSuccess(msg: "User updated successfully");
    } else {
      var newUser = Users(userName: name.value, training: [newTraining]);
      users.add(newUser);
      users.refresh();
      AppErrorMsg.toastSuccess(msg: "User created successfully");
    }

    _resetAllVars();
    update();
    Get.offAllNamed(Routes.HOME);
  }

  void _resetAllVars() {
    name.value = '';
    allPodsSelected.clear();
    time.value = '';
    trainingTime.value = 0;
    currentStep.value = 1;
    bluetoothServices.podsActiveNumbers.clear();
    bluetoothServices.wrongTouchNumbers.clear();
    bluetoothServices.rightTouchNumbers.clear();
    bluetoothServices.averageTimeNumbers.clear();
  }
}
