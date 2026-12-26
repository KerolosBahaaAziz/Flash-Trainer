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
import '../views/screens/finishing_training.dart';
import '../views/screens/start_training.dart';

class TrainingController extends GetxController {
  final FlashTrainerBluetoothServices bluetoothServices =
      Get.find<FlashTrainerBluetoothServices>();
  DatabaseRepository repository;

  TrainingController({required this.repository});

  final users = <Users>[].obs;
  final podsFirstTime = <int>[].obs;
  final podsSecondTime = <int>[].obs;
  final allPodsSelected = <int>[1, 2, 3, 4].obs;
  final name = "".obs;
  final time = "30".obs;
  final trainingTime = 0.obs;
  final trainingMsg = "".obs;

  // MARK: Training Setup Flow (4 Screens) State
  final currentStep = 1
      .obs; // 1: Grouping, 2: Training Mode, 3: Sensing & Timing, 4: Type Settings

  // Screen 1: Grouping
  final activePodsCount = 4.obs;

  // Screen 2: Training Mode ('All at once', 'Focus', 'Home base', 'Sequence')
  final selectedTrainingMode = 'Sequence'.obs;

  // Screen 3: Sensing & Timing
  final sensingMethod = 'Touch'.obs; // 'Touch', 'Distance', 'Hit'
  final trainingTimeController = TextEditingController(text: "30");
  final trainingTimeUnit = 'sec'.obs; // 'sec' or 'min'
  final onActOffController =
      TextEditingController(text: "0.5"); // Always in seconds (sec)
  final onTimeOffDuration =
      '2.0s'.obs; // '1.0s', '2.0s', '3.0s', '5.0s', 'None'
  final sequencePattern = 'Random'.obs; // 'Random', 'Sequential'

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

  // Sequence / Normal
  final selectedColorsList = <String>['Green', 'Red', 'Blue', 'Yellow'].obs;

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

  void selectPod(int i) {
    if (podsFirstTime.contains(i)) {
      podsFirstTime.remove(i);
      podsSecondTime.add(i);
      allPodsSelected.add(i);
    } else if (podsSecondTime.contains(i)) {
      podsSecondTime.remove(i);
      allPodsSelected.remove(i);
    } else {
      podsFirstTime.add(i);
      allPodsSelected.add(i);
    }
    activePodsCount.value = allPodsSelected.length;
  }

  Color podIsActive(int i) {
    if (podsFirstTime.contains(i) || allPodsSelected.contains(i)) {
      return AppColors.primaryElement;
    } else if (podsSecondTime.contains(i)) {
      return AppColors.primaryElementStatus;
    } else {
      return AppColors.primaryElementBg;
    }
  }

  void checkName(String value) {
    if (value.trim().isEmpty) {
      AppErrorMsg.toastError(msg: "You have to enter user name.");
      return;
    } else {
      name.value = value.trim();
    }
  }

  void checkTime(String value) {
    if (value.trim().isEmpty) {
      AppErrorMsg.toastError(msg: "You have to enter training time.");
      return;
    } else {
      time.value = value.trim();
      trainingTimeController.text = value.trim();
    }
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
    _startTraining();
  }

  void _startTraining() async {
    trainingTime.value = int.parse(time.value);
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
      AppErrorMsg.toastSuccess(
        msg: "User updated successfully",
      );
    } else {
      // User does not exist, create a new user
      var newUser = Users(userName: name.value, training: [newTraining]);
      users.add(newUser);
      users.refresh();
      AppErrorMsg.toastSuccess(
        msg: "User created successfully",
      );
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
