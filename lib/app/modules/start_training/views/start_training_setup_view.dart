import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../data/providers/storage_provider.dart';
import '../../../data/repository/database_repository.dart';
import '../controllers/start_training_controller.dart';
import 'steps/step1_grouping_view.dart';
import 'steps/step2_training_mode_view.dart';
import 'steps/step3_sensing_timing_view.dart';
import 'steps/step4_type_settings_view.dart';
import 'widgets/flow_stepper_header.dart';
import 'widgets/step_navigation_footer.dart';

class StartTrainingSetupView extends StatefulWidget {
  const StartTrainingSetupView({super.key});

  @override
  State<StartTrainingSetupView> createState() => _StartTrainingSetupViewState();
}

class _StartTrainingSetupViewState extends State<StartTrainingSetupView> {
  StartTrainingController get controller {
    if (!Get.isRegistered<StartTrainingController>()) {
      Get.put(
        StartTrainingController(
          repository: DatabaseRepository(storage: StorageProvider()),
        ),
      );
    }
    return Get.find<StartTrainingController>();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 10.h),
          // Flow Progress Header
          FlowStepperHeader(currentStep: controller.currentStep.value),

          SizedBox(height: 15.h),

          // Active Step View
          _buildActiveStepView(controller.currentStep.value),

          SizedBox(height: 25.h),

          // Footer Navigation (Back / Next / Start)
          StepNavigationFooter(
            currentStep: controller.currentStep.value,
            onBack: controller.previousStep,
            onNext: () {
              if (controller.currentStep.value < 4) {
                controller.nextStep();
              } else {
                //controller.startTraining();
                debugPrint(controller.buildBluetoothPayloadForSelectedMode());
              }
            },
          ),

          SizedBox(height: 15.h),
        ],
      ),
    );
  }

  Widget _buildActiveStepView(int step) {
    switch (step) {
      case 1:
        return const Step1GroupingView();
      case 2:
        return const Step2TrainingModeView();
      case 3:
        return const Step3SensingTimingView();
      case 4:
        return const Step4TypeSettingsView();
      default:
        return const Step1GroupingView();
    }
  }
}
